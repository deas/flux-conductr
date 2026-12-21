KUBECTL=kubectl
SSH_PUB_KEY=keys/id_rsa-flux-conductr.pub
# The Git Server Flux syncs from: gitea (in-cluster, the default), github, or a repo URL
GIT_SERVER ?= gitea
FLUX_INSTANCE=clusters/local/flux-system/flux-instance.yaml

.DEFAULT_GOAL := help

##@ General

.PHONY: help
help:  ## Display this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

.PHONY: install-tools
install-tools: ## Install all the tools
	mise install

target:
	mkdir target

##@ Clusters (kind + Flux, provisioned by OpenTofu in tf/)

# These are the entrypoints for humans: they wrap the OpenTofu module in tf/
# (which does the actual kind + cilium + Flux bring-up). See tf/Makefile for
# the underlying `apply`/`quick-destroy` engine.

.PHONY: cluster-up
cluster-up: ## Bring up the local kind cluster, reading GIT_SERVER (gitea by default, github or a repo URL)
	cd tf && tofu workspace select default && TF_VAR_git_server="$(GIT_SERVER)" $(MAKE) apply
	$(MAKE) cloud-provider-kind
	if [ "$(GIT_SERVER)" = gitea ] ; then tools/gitea hook ; fi

.PHONY: cloud-provider-kind
cloud-provider-kind: ## Ensure the host-side LoadBalancer helper runs (shared by every kind cluster here)
	./tools/cloud-provider-kind flux-conductr

.PHONY: cluster-down
cluster-down: ## Tear down the current-workspace cluster (kind node + tofu state)
	$(MAKE) -C tf quick-destroy

.PHONY: cluster-urls
cluster-urls: ## Show the host URLs: the UIs behind the Gateway, then any published NodePorts
	@tools/gateway-urls
	@$(MAKE) -s -C tf urls

##@ Git Server

.PHONY: gitea-push
gitea-push: ## Push the current branch to the in-cluster Gitea, URLs rewritten to read it (the fast loop)
	tools/gitea push

.PHONY: gitops-push
gitops-push: ## Push the current branch to PUSH_URL, URLs rewritten to read REPO_URL (another Git Server)
	tools/gitops-push "$(PUSH_URL)" "$(REPO_URL)"

##@ Flux operations

.PHONY: image-summary
image-summary: ## Show deployed images
	$(KUBECTL) get pods --all-namespaces -o jsonpath="{.items[*].spec.containers[*].image}" | tr -s '[[:space:]]' '\n' | grep -v quay.io/openshift/okd-content | sort | uniq -c | sort -n | tac

# .PHONY: all-loadbalancer-services
# all-loadbalancer-services: ## Show all loadbalancer services
# 	$(KUBECTL) get svc -A -o jsonpath='{range .items[?(@.spec.type=="LoadBalancer")]}{.status.loadBalancer.ingress[].ip}:{.spec.ports[].port}{"\n"}{end}'

.PHONY: show-kiali-token
show-kiali-token: ## Show kiali token
	@$(KUBECTL) -n istio-system get $$($(KUBECTL) -n istio-system get secret -o name | grep secret/kiali) --template={{.data.token}} | base64 --decode; echo

##@ Test & lint (CI entrypoints)

.PHONY: test
test: ## The Baseline check against the live cluster (BASELINE_SETTLE_TIMEOUT, default 20m)
	go test ./... -count=1 -timeout 1h -coverprofile cover.out

.PHONY: test-unit
test-unit: ## The Baseline check's unit tests only (no cluster)
	go test ./... -count=1 --ginkgo.label-filter=unit

.PHONY: validate
validate: ## Validate YAML (yq, kustomize build, kubeconform)
	./tools/validate.sh

.PHONY: fmt
fmt: ## Format
	tofu fmt --check --recursive

.PHONY: lint
lint: ## Lint opentofu
	tflint --recursive

##@ GitOps repo settings

.PHONY: set-gitops-rev
set-gitops-rev: ## Set the Tracked Branch flux syncs (flux-instance.yaml) to REV - defaults to current
	if [ -n "$(REV)" ] ; then rev=$(REV); else rev=$$(git rev-parse --abbrev-ref HEAD); fi ; \
	yq -i ".spec.sync.ref = \"refs/heads/$${rev}\"" $(FLUX_INSTANCE) ; \
	sed -i "s/^\( *branch:\) .*/\1 $${rev}/" apps/local/flux-system/automation-podinfo.yaml

.PHONY: set-gitops-repo
set-gitops-repo: ## Set gitops repo to NEW_URL (every file naming the current one)
	if [ -z "$(NEW_URL)" ] ; then echo "NEW_URL must not be empty"; exit 1; fi
	old_url=$$(yq '.spec.sync.url' $(FLUX_INSTANCE)); grep -rlF --include='*.yaml' "$${old_url}" clusters infrastructure apps | while read f ; do sed -i "s,$${old_url},$(NEW_URL),g" "$${f}"; done

##@ Keys & secrets

.PHONY: gen-keys
gen-keys: ## Generate ssh and gpg keys (keys/)
	./tools/gen-keys.sh

.PHONY: import-keys
import-keys: ## Import the gpg keys from keys/
	./tools/import-keys.sh

.PHONY: gh-add-deploy-key
gh-add-deploy-key: ## Add Deployment key (read-write) to github
	gh repo deploy-key add $(SSH_PUB_KEY) -t flux-conductr -w

.PHONY: gh-disable-workflows
gh-disable-workflows: ## Disable the e2e and test github workflows
	./tools/gh-disable-workflows.sh
