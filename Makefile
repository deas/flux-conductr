# The kind cluster the cluster-facing targets, tools/ and `make test` act on,
# whatever the current kubeconfig context is
export KIND_CLUSTER ?= flux-conductr
KUBECTL=kubectl --context kind-$(KIND_CLUSTER)
SSH_PUB_KEY=keys/id_rsa-flux-conductr.pub
# The Git Server Flux syncs from: gitea (in-cluster, the default), github, or a repo URL
GIT_SERVER ?= gitea
FLUX_INSTANCE=envs/local/flux-system/flux-instance.yaml

.DEFAULT_GOAL := help

##@ General

.PHONY: help
help:  ## Display this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

.PHONY: install-tools
install-tools: ## Install all the tools
	mise install

##@ Clusters (kind + Flux, provisioned by OpenTofu in tf/)

# These are the entrypoints for humans: they wrap the OpenTofu module in tf/
# (which does the actual kind + cilium + Flux bring-up). See tf/Makefile for
# the underlying `apply`/`quick-destroy` engine.

.PHONY: cluster-up
cluster-up: ## Bring up the local kind cluster, reading GIT_SERVER (gitea by default, once HEAD's Sync Rehearsal passes; github or a repo URL)
	if [ "$(GIT_SERVER)" = gitea ] ; then tools/rehearse-commit ; fi
	cd tf && $(MAKE) .terraform && tofu workspace select default && TF_VAR_git_server="$(GIT_SERVER)" $(MAKE) apply
	$(MAKE) cloud-provider-kind
	if [ "$(GIT_SERVER)" = gitea ] ; then tools/gitea hook ; fi

.PHONY: cloud-provider-kind
cloud-provider-kind: ## Ensure the host-side LoadBalancer helper runs (shared by every kind cluster here)
	./tools/cloud-provider-kind flux-conductr

.PHONY: cluster-down
cluster-down: ## Tear down the current-workspace cluster (kind node, tofu state, kube context)
	$(MAKE) -C tf quick-destroy
	@tools/forget-kube-context "kind-$(KIND_CLUSTER)"

.PHONY: cluster-urls
cluster-urls: ## Show the host URLs: the UIs behind the Gateway, then any published NodePorts
	@tools/gateway-urls
	@$(MAKE) -s -C tf urls

##@ Git Server

.PHONY: gitea-push
gitea-push: ## Push the current branch to the in-cluster Gitea, URLs rewritten to read it, once its Sync Rehearsal passes (REHEARSAL=skip overrides)
	tools/rehearse-commit
	tools/gitea push

.PHONY: gitops-push
gitops-push: ## Push the current branch to PUSH_URL, URLs rewritten to read REPO_URL (another Git Server)
	tools/gitops-push "$(PUSH_URL)" "$(REPO_URL)"

##@ Flux operations

.PHONY: image-summary
image-summary: ## Show deployed images
	$(KUBECTL) get pods --all-namespaces -o jsonpath="{.items[*].spec.containers[*].image}" | tr -s '[[:space:]]' '\n' | sort | uniq -c | sort -n | tac

.PHONY: all-loadbalancer-services
all-loadbalancer-services: ## Show the LoadBalancer services and their IP:port (from cloud-provider-kind)
	@$(KUBECTL) get svc -A -o jsonpath='{range .items[?(@.spec.type=="LoadBalancer")]}{.metadata.namespace}/{.metadata.name} {.status.loadBalancer.ingress[0].ip}:{.spec.ports[0].port}{"\n"}{end}'

##@ Test & lint (CI entrypoints)

.PHONY: test
test: ## The Baseline check against kind-$(KIND_CLUSTER) (BASELINE_SETTLE_TIMEOUT, default 20m)
	go test ./... -count=1 -timeout 1h -coverprofile cover.out -ginkgo.label-filter='!rehearsal'

.PHONY: test-unit
test-unit: ## The Baseline check's unit tests only (no cluster)
	go test ./... -count=1 --ginkgo.label-filter=unit

.PHONY: rehearsal
rehearsal: ## Sync Rehearsal: apply everything Flux would deploy to a throwaway API server (no cluster)
	go test ./test -v -count=1 -timeout 20m -ginkgo.label-filter=rehearsal

.PHONY: validate
validate: ## Validate YAML (yq, kustomize build, image automation off, the Kyverno Deny policies)
	./tools/validate.sh

.PHONY: fmt
fmt: ## Format
	tofu fmt --check --recursive

.PHONY: lint
lint: ## Lint go/opentofu
	go vet ./...
	tflint --recursive

.PHONY: check-tickets
check-tickets: ## Refuse a Ticket that could run a shell command, or one in the old place
	tools/check-tickets

##@ Recordings (assets/*.cast, the README's GIFs)

.PHONY: record-bring-up
record-bring-up: ## Record a cold bring-up into assets/bring-up.cast; refuses while the cluster exists, even stopped
	@nodes=$$(docker ps -aq --filter "label=io.x-k8s.kind.cluster=$(KIND_CLUSTER)") || exit 1 ; \
	if [ -n "$$nodes" ] ; then \
		echo "The cluster $(KIND_CLUSTER) exists; recording needs a cold start. Run 'make cluster-down' first (it discards the cluster's Gitea and its promotion tags)."; exit 1; fi
	tools/record-session bring-up

.PHONY: record-change-loop
record-change-loop: ## Record the Change loop on the running cluster into assets/change-loop.cast; pushes a demo commit to its Gitea, then HEAD again
	tools/record-from-clone change-loop

.PHONY: record-refused-push
record-refused-push: ## Record a push the Sync Rehearsal refuses into assets/refused-push.cast (needs the running cluster, pushes HEAD to its Gitea)
	tools/record-from-clone refused-push

.PHONY: record-promotion
record-promotion: ## Record a promotion of podinfo and its rollback into assets/promotion.cast; leaves two promotion tags in the cluster's Gitea
	tools/record-from-clone promotion

.PHONY: render-recordings
render-recordings: ## Render every assets/*.cast to its GIF and print the speed for its caption (needs no cluster, but render-recordings from the maintainer's dotfiles)
	@command -v render-recordings >/dev/null || { echo "render-recordings is not installed; it comes from https://github.com/deas/dotfiles"; exit 1; }
	render-recordings

##@ GitOps repo settings

.PHONY: set-gitops-repo
set-gitops-repo: ## Set gitops repo to NEW_URL (every file naming the current one)
	if [ -z "$(NEW_URL)" ] ; then echo "NEW_URL must not be empty"; exit 1; fi
	old_url=$$(yq '.spec.sync.url' $(FLUX_INSTANCE)); grep -rlF --include='*.yaml' "$${old_url}" envs apps | while read f ; do sed -i "s,$${old_url},$(NEW_URL),g" "$${f}"; done

.PHONY: enable-image-automation
enable-image-automation: ## Deploy image automation (envs/local); tools/gitops-push does it in the in-cluster Gitea's copy, never commit it
	yq -i '.resources |= (. + ["image-automation.yaml"] | unique)' envs/local/kustomization.yaml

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
