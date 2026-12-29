#!/usr/bin/env bash

# This script checks that every YAML file parses and every kustomize overlay
# builds, off parts included, that image automation is off as committed, and
# the Kyverno Deny policies. What the API server accepts is the Sync
# Rehearsal's to say (make rehearsal).
# This script is meant to be run locally and in CI before the changes
# are merged on the main branch that's synced by Flux.

# Copyright 2020 The Flux authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Prerequisites
# - yq v4.6
# - kustomize v4.1
# - kyverno v1.20

set -o errexit

find . -type f -name '*.yaml' -print0 | while IFS= read -r -d $'\0' file;
  do
    echo "INFO - Validating $file"
    yq e 'true' "$file" > /dev/null
done

# mirror kustomize-controller build options
kustomize_flags=("--load-restrictor=LoadRestrictionsNone")
kustomize_config="kustomization.yaml"

echo "INFO - Validating kustomize overlays"
find . -type f -name $kustomize_config -print0 | while IFS= read -r -d $'\0' file;
  do
    echo "INFO - Validating kustomization ${file/%$kustomize_config}"
    kustomize build "${file/%$kustomize_config}" "${kustomize_flags[@]}" > /dev/null
done

# Image automation runs only when the in-cluster Gitea is the Git Server
# (ADR 0004): off as committed, on once tools/gitops-push has run
# `make enable-image-automation` in Gitea's copy.
deploys_image_automation() {
  kustomize build "$1/envs/local" "${kustomize_flags[@]}" |
    yq -e 'select(.kind == "Kustomization" and .spec.path == "./apps/apps/flux-system")' > /dev/null 2>&1
}

echo "INFO - Validating image automation: off as committed, on in Gitea's copy"
gitea_copy=$(mktemp -d)
trap 'rm -rf "$gitea_copy"' EXIT
cp -r Makefile envs "$gitea_copy"
make -s -C "$gitea_copy" enable-image-automation
if deploys_image_automation .; then
  echo "ERROR - envs/local deploys image automation as committed" >&2
  exit 1
fi
if ! deploys_image_automation "$gitea_copy"; then
  echo "ERROR - make enable-image-automation does not deploy image automation" >&2
  exit 1
fi

# The Kyverno Deny ValidatingPolicies (apps/infra/kyverno-policies, a Trial)
# against the plain manifests Flux applies into namespaces, as Gitea's copy
# has them: the apps, and each tenant's own sync into its targetNamespace.
# Only the cluster checks what a HelmRelease renders and image signatures.
policies_dir=apps/infra/kyverno-policies
kyverno_dir=$(mktemp -d)
trap 'rm -rf "$gitea_copy" "$kyverno_dir"' EXIT

# As the Git Server's copy has them: tools/gitops-push points the repo URLs
# at the in-cluster Gitea.
render_apps() {
  local tracked_url gitea_url
  tracked_url=$(yq '.spec.sync.url' envs/local/flux-system/flux-instance.yaml)
  gitea_url=$(tools/gitea url)
  for app in apps/apps/*/; do kustomize build "$app" "${kustomize_flags[@]}"; echo '---'; done |
    sed "s,$tracked_url,$gitea_url,g"
}

render_tenant_syncs() {
  yq 'select(.kind == "Kustomization" and .spec.targetNamespace) | .spec.path + " " + .spec.targetNamespace' "$1" |
    while read -r path namespace; do
      kustomize build "$path" "${kustomize_flags[@]}" | yq ".metadata.namespace = \"$namespace\""
      echo '---'
    done
}

namespace_labels() {
  yq ea '[select(.kind == "Namespace") | {"name": .metadata.name, "labels": .metadata.labels}] |
    {"apiVersion": "cli.kyverno.io/v1alpha1", "kind": "Value", "metadata": {"name": "namespaces"},
     "namespaceSelector": .}' "$1"
}

echo "INFO - Validating against the Kyverno Deny policies"
yq 'select(.kind == "ValidatingPolicy" and .spec.validationActions[]? == "Deny")' "$policies_dir"/*.yaml > "$kyverno_dir/deny.yaml"
render_apps > "$kyverno_dir/apps.yaml"
render_tenant_syncs "$kyverno_dir/apps.yaml" > "$kyverno_dir/tenants.yaml"
namespace_labels "$kyverno_dir/apps.yaml" > "$kyverno_dir/values.yaml"
kyverno apply "$kyverno_dir/deny.yaml" --resource "$kyverno_dir/apps.yaml" \
  --resource "$kyverno_dir/tenants.yaml" -f "$kyverno_dir/values.yaml" --remove-color -t
