#!/usr/bin/env bash
set -euo pipefail

# ---
# Kali Linux requires some extra magic to discern the version of the ISO
# ---

BASE_URL="https://kali.download/base-images/current"
SUMS_URL="${BASE_URL}/SHA256SUMS"
TMPDIR_DEFAULT="${HOME}/.cache/packer/"

line="$(curl -fsSL "${SUMS_URL}" | awk '/kali-linux-[0-9]+\.[0-9]+-installer-amd64\.iso$/ {print; exit}')"
if [[ -z "${line}" ]]; then
  echo "Could not find latest Kali installer ISO in ${SUMS_URL}" >&2
  exit 1
fi

checksum="$(awk '{print $1}' <<< "${line}")"
filename="$(awk '{print $2}' <<< "${line}")"
iso_url="${BASE_URL}/${filename}"

export PKR_VAR_kali_iso_url="${iso_url}"
export PKR_VAR_kali_iso_checksum="sha256:${checksum}"

# The built Kali VM is too large for /tmp
mkdir -p "${TMPDIR_DEFAULT}"
export TMPDIR="${TMPDIR:-${TMPDIR_DEFAULT}}"

# ---
# Build all VMs
# ---

packer build . "$@"
