kind_cluster := "dev"
kind_config := justfile_directory() / "config/kind/dev.yaml"

default:
    @just --list

# Deploy one explicitly named host with deploy-rs.
deploy host:
    nix run deploy-rs -- .#{{ host }}

# Create the local Kind cluster if it does not already exist.
# The cluster is local and is unrelated to remote NixOS deployments.
k8s-up:
    #!/usr/bin/env bash
    set -euo pipefail
    if kind get clusters 2>/dev/null | grep -Fxq "{{ kind_cluster }}"; then
        echo "Kind cluster '{{ kind_cluster }}' already exists."
    else
        kind create cluster \
            --name "{{ kind_cluster }}" \
            --config "{{ kind_config }}" \
            --wait 120s
    fi

# Delete the local Kind cluster.
k8s-down:
    kind delete cluster --name "{{ kind_cluster }}"
