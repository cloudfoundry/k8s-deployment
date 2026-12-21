#!/usr/bin/env bash
# Picks the registry for Docker Hub images. Use the GHCR mirror when it is reachable and
# populated, otherwise fall back to Docker Hub. An explicit MIRROR_REGISTRY always wins.
# Source this file; it exports MIRROR_REGISTRY.

mirror::resolve() {
  if [ -n "${MIRROR_REGISTRY:-}" ]; then
    export MIRROR_REGISTRY
    return
  fi
  local mirror="ghcr.io/cloudfoundry/mirror"
  if docker manifest inspect "${mirror}/registry:3" >/dev/null 2>&1; then
    export MIRROR_REGISTRY="${mirror}"
  else
    echo "Mirror ${mirror} is not available, falling back to Docker Hub (docker.io)" >&2
    export MIRROR_REGISTRY="docker.io"
  fi
}
