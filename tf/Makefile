# Copyright 2019 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Please note that this file was generated from [terraform-google-module-template](https://github.com/terraform-google-modules/terraform-google-module-template).
# Please make sure to contribute relevant changes upstream!

# Make will use bash instead of sh
SHELL := /usr/bin/env bash

DOCKER_TAG_VERSION_DEVELOPER_TOOLS := 1.22
DOCKER_IMAGE_DEVELOPER_TOOLS := cft/developer-tools
REGISTRY_URL := gcr.io/cloud-foundation-cicd
DOCKER_RESTART = no

TF_LOG = OFF # OFF, TRACE, DEBUG, INFO, WARN or ERROR
# TF_LOG_CORE/TF_LOG_PROVIDER=

# Node containers of the kind cluster in this workspace's state. Read from the
# state, not a fixed name. Prints nothing without state.
KIND_NODES = name=$$(tofu output -json cluster 2>/dev/null | yq -p json '.[0].name // ""') && \
	if [ -n "$$name" ]; then docker ps -aq --filter "label=io.x-k8s.kind.cluster=$$name"; fi

# Var-file fed to every `tofu apply`. sample.tfvars works as is once
# ../tools/gen-keys.sh has created the keys.
# Note: terraform.tfvars is auto-loaded first; TFVARS overrides on top of it.
TFVARS ?= sample.tfvars

.DEFAULT_GOAL := help

.PHONY: help
help:  ## Display this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

.PHONY: docker-test-lint
docker-test-lint: ## Execute lint tests within the docker container
	docker run --rm -it \
		-v $(CURDIR):/workspace \
		$(REGISTRY_URL)/${DOCKER_IMAGE_DEVELOPER_TOOLS}:${DOCKER_TAG_VERSION_DEVELOPER_TOOLS} \
		/usr/local/bin/test_lint.sh

.PHONY: docker-generate-docs
docker-generate-docs: ## Generate documentation
	docker run --rm -it \
		-v $(CURDIR):/workspace \
		$(REGISTRY_URL)/${DOCKER_IMAGE_DEVELOPER_TOOLS}:${DOCKER_TAG_VERSION_DEVELOPER_TOOLS} \
		/bin/bash -c 'source /usr/local/bin/task_helper_functions.sh && generate_docs'

# Alias for backwards compatibility
.PHONY: generate-docs
generate-docs: docker-generate-docs

.terraform:
	tofu init

# The kubernetes/kubectl providers derive their connection from the kind_cluster
# resource, so create the cluster first (no-op if it already exists), then
# reconcile everything in one command. The kind host ports are picked once per
# checkout and workspace (../tools/kind-ports) and passed on every apply.
.PHONY: apply
apply: .terraform ## Reconcile everything (creates the kind cluster first if needed)
	@ports=$$(../tools/kind-ports) && \
	TF_LOG=$(TF_LOG) tofu apply -target=kind_cluster.default -var-file=$(TFVARS) -var "extra_port_mappings=$$ports" -auto-approve && \
	TF_LOG=$(TF_LOG) tofu apply -var-file=$(TFVARS) -var "extra_port_mappings=$$ports" -auto-approve && \
	../tools/kind-ports --urls

.PHONY: urls
urls: ## Show the host URLs of the published services
	@../tools/kind-ports --urls

.PHONY: repick-ports
repick-ports: ## Pick other host ports for this workspace; the next apply recreates the cluster on them
	@../tools/kind-ports --repick && echo "make apply recreates the cluster on these ports"

.PHONY: quick-destroy
quick-destroy: ## Quick destruction: remove this workspace's kind nodes, then forget its state
	{ $(KIND_NODES); } | xargs -r docker rm -f
	tofu state list | cut -f 1 -d '[' | sort | uniq | xargs -r tofu state rm

.PHONY: flux-destroy
flux-destroy: ## Only destroy flux module (TODO: broken)
	@ports=$$(../tools/kind-ports) && \
	TF_LOG=$(TF_LOG) tofu apply -destroy -target=module.flux -var-file=$(TFVARS) -var "extra_port_mappings=$$ports" -auto-approve

.PHONY: docker-update-restart
docker-update-restart: ## Update Docker Restart Policy of this workspace's kind nodes
	{ $(KIND_NODES); } | xargs -r docker update --restart=$(DOCKER_RESTART)

.PHONY: run-registry-proxy
run-registry-proxy: ## Run pull through registry proxy/-ies
	docker run -d --name docker-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://registry-1.docker.io registry:2
	docker run -d --name quay-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://quay.io registry:2
	docker run -d --name k8s-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://registry.k8s.io registry:2
	docker run -d --name ghcr-proxy --restart=always --net=kind \
    	-e REGISTRY_PROXY_REMOTEURL=https://ghcr.io registry:2

.PHONY: run-registry
run-registry: ## Run docker registry (host port kept in tf/.registry-port; push to localhost:<it>/<image>)
	docker run -d --name registry --restart=always --net=kind \
    	-p 127.0.0.1:$$(../tools/host-port .registry-port):5000 registry:2
	@echo "registry: push to localhost:$$(cat .registry-port)/<image>; the nodes pull it as localhost:5000/<image>"
