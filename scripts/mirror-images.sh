#!/usr/bin/env bash
# Mirrors the Docker Hub images used by this repo into ghcr.io/cloudfoundry/mirror so CI
# is not subject to Docker Hub pull rate limits. Requires `crane` (logged in to ghcr.io) and `yq`.
# Keep the list in sync with helmfile.yaml.gotmpl, scripts/docker-compose-*.yaml, init.sh and the setup-cf action.
set -euo pipefail

cd "$(dirname "$0")/.."
TARGET="${MIRROR_REGISTRY:-ghcr.io/cloudfoundry/mirror}"
ISTIO_VERSION=$(yq '.charts.istiod.version' versions.yaml)
NATS_VERSION=$(yq '.charts.nats.version' versions.yaml)

IMAGES=(
  "bitnamilegacy/minio:2025.7.23-debian-12-r3"
  "bitnamilegacy/postgresql:17.6.0-debian-12-r4"
  "bitnamilegacy/os-shell:12-debian-12-r51"
  "nats:${NATS_VERSION}-alpine"
  "natsio/nats-server-config-reloader:0.21.1"
  "istio/pilot:${ISTIO_VERSION}"
  "istio/proxyv2:${ISTIO_VERSION}"
  "erichough/nfs-server:latest"
  "kindest/node:v1.37.0"
  "alpine:latest"
  "alpine/openssl:latest"
  "linuxserver/openssh-server:latest"
  "nginx:alpine"
  "registry:3"
)

mirror_image() {
  local image=$1
  # crane needs fully qualified names; unqualified Docker Hub images live under library/.
  local src="index.docker.io/$([[ "$image" == */* ]] || printf 'library/')${image}"
  local dst="${TARGET}/${image}"

  # Skip the copy when the mirror already has the same digest (saves Docker Hub pulls and CI time).
  local src_digest dst_digest
  src_digest=$(crane digest "${src}")   # a failure here must fail the job
  [[ -n "${src_digest}" ]] || { echo "No digest for ${src}" >&2; return 1; }
  dst_digest=$(crane digest "${dst}" 2>/dev/null || true)
  if [[ "${src_digest}" == "${dst_digest}" ]]; then
    echo "[${image}] up to date"
    return
  fi
  echo "[${image}] Mirroring ${src} -> ${dst}"
  crane copy "${src}" "${dst}"
}

for image in "${IMAGES[@]}"; do
  mirror_image "$image"
done
