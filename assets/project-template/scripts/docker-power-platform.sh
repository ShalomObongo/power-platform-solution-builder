#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PAC_HOME="${PAC_HOME:-${ROOT_DIR}/.power-platform/pac-home}"
DOTNET_SDK_IMAGE="${DOTNET_SDK_IMAGE:-mcr.microsoft.com/dotnet/sdk:10.0}"
PAC_VERSION="${PAC_VERSION:-2.4.1}"
POWERAPPS_TOOLING_DIR="${POWERAPPS_TOOLING_DIR:-${ROOT_DIR}/tmp/PowerApps-Tooling}"

usage() {
  cat <<'EOF'
Usage:
  docker-power-platform.sh pac <pac arguments...>
  docker-power-platform.sh pasopa <pasopa arguments...>
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

mode="$1"
shift

mkdir -p "${PAC_HOME}"

docker_args=(run --rm -i)
if [[ -t 0 && -t 1 ]]; then
  docker_args+=(-t)
fi

base=(
  docker
  "${docker_args[@]}"
  -e HOME=/pac-home
  -e DOTNET_CLI_HOME=/pac-home
  -v "${PAC_HOME}:/pac-home"
  -v "${ROOT_DIR}:/workspace"
  -w /workspace
)

case "${mode}" in
  pac)
    exec "${base[@]}" "${DOTNET_SDK_IMAGE}" dotnet dnx --yes "microsoft.powerapps.cli.tool@${PAC_VERSION}" -- "$@"
    ;;
  pasopa)
    if [[ ! -f "${POWERAPPS_TOOLING_DIR}/artifacts/bin/PASopa/release/PASopa.dll" ]]; then
      echo "PASopa not found at ${POWERAPPS_TOOLING_DIR}/artifacts/bin/PASopa/release/PASopa.dll" >&2
      exit 1
    fi
    exec "${base[@]}" -v "${POWERAPPS_TOOLING_DIR}:/tooling:ro" "${DOTNET_SDK_IMAGE}" dotnet /tooling/artifacts/bin/PASopa/release/PASopa.dll "$@"
    ;;
  *)
    usage
    exit 1
    ;;
esac
