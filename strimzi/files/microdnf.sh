#!/usr/bin/env bash
#
# microdnf.sh - run microdnf at build time on any Strimzi base image.
#
# From operator 1.4.0 the Strimzi image ships without microdnf, rpm and gpg,
# but keeps its RPM database. On those bases this runs the microdnf of a UBI 9
# minimal image mounted at UBI_ROOT, against the root filesystem being built.
# Older bases use their own microdnf.
#
# Bind-mounted by the Dockerfile; not part of the final image.

set -euo pipefail

UBI_ROOT="${UBI_ROOT:-/mnt/ubi}"

if command -v microdnf >/dev/null 2>&1; then
  exec microdnf "$@"
fi

if [[ ! -x "${UBI_ROOT}/usr/bin/microdnf" ]]; then
  echo "ERROR: no microdnf in the base image and none mounted at ${UBI_ROOT}" >&2
  exit 1
fi

# Use the UBI loader and libraries only for the UBI binaries, so that package
# scriptlets run with the target image's own glibc.
# The loader is in lib64 on amd64 and in lib on arm64.
loader="$(find "${UBI_ROOT}/usr/lib64" "${UBI_ROOT}/usr/lib" -maxdepth 1 -name 'ld-linux-*.so.*' -print -quit)"
if [[ -z "$loader" ]]; then
  echo "ERROR: no dynamic loader found in ${UBI_ROOT}" >&2
  exit 1
fi
ubi_run=("$loader" --library-path "${UBI_ROOT}/usr/lib64")

# Signature checks call gpg by its fixed path.
gpg_wrappers=()
cleanup() { [[ ${#gpg_wrappers[@]} -eq 0 ]] || rm -f "${gpg_wrappers[@]}"; }
trap cleanup EXIT
for tool in gpg gpg2 gpgconf; do
  if [[ ! -e "/usr/bin/${tool}" ]]; then
    gpg_wrappers+=("/usr/bin/${tool}")
    printf '#!/bin/sh\nexec %s %s "$@"\n' "${ubi_run[*]}" "${UBI_ROOT}/usr/bin/${tool}" >"/usr/bin/${tool}"
    chmod 755 "/usr/bin/${tool}"
  fi
done

RPM_CONFIGDIR="${UBI_ROOT}/usr/lib/rpm" \
  "${ubi_run[@]}" "${UBI_ROOT}/usr/bin/microdnf" --releasever=9 "$@"
