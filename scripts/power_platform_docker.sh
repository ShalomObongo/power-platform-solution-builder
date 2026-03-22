#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  power_platform_docker.sh pac <pac arguments...>
  power_platform_docker.sh pasopa <pasopa arguments...>

Environment variables:
  WORKSPACE_ROOT         Project root to mount into the container (default: current directory)
  PAC_HOME               Persistent PAC auth/cache directory (default: $WORKSPACE_ROOT/.power-platform/pac-home)
  DOTNET_SDK_IMAGE       Docker image for PAC/PASopa (default: mcr.microsoft.com/dotnet/sdk:10.0)
  PAC_VERSION            PAC CLI package version (default: 2.4.1)
  POWERAPPS_TOOLING_DIR  Local PowerApps-Tooling checkout for PASopa (default: $WORKSPACE_ROOT/tmp/PowerApps-Tooling)
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

mode="$1"
shift

workspace_root="${WORKSPACE_ROOT:-$(pwd)}"
pac_home="${PAC_HOME:-$workspace_root/.power-platform/pac-home}"
dotnet_sdk_image="${DOTNET_SDK_IMAGE:-mcr.microsoft.com/dotnet/sdk:10.0}"
pac_version="${PAC_VERSION:-2.4.1}"
tooling_dir="${POWERAPPS_TOOLING_DIR:-$workspace_root/tmp/PowerApps-Tooling}"
pasopa_dll="/tooling/artifacts/bin/PASopa/release/PASopa.dll"

mkdir -p "$pac_home"

docker_args=(run --rm -i)
if [[ -t 0 && -t 1 ]]; then
  docker_args+=(-t)
fi

docker_base=(
  docker
  "${docker_args[@]}"
  -e HOME=/pac-home
  -e DOTNET_CLI_HOME=/pac-home
  -v "$pac_home:/pac-home"
  -v "$workspace_root:/workspace"
  -w /workspace
)

case "$mode" in
  pac)
    if [[ $# -eq 0 ]]; then
      usage
      exit 1
    fi
    exec "${docker_base[@]}" "$dotnet_sdk_image" dotnet dnx --yes "microsoft.powerapps.cli.tool@${pac_version}" -- "$@"
    ;;
  pasopa)
    if [[ $# -eq 0 ]]; then
      usage
      exit 1
    fi
    if [[ ! -f "$tooling_dir/artifacts/bin/PASopa/release/PASopa.dll" ]]; then
      echo "PASopa not found at $tooling_dir/artifacts/bin/PASopa/release/PASopa.dll" >&2
      echo "Set POWERAPPS_TOOLING_DIR to a built PowerApps-Tooling checkout." >&2
      exit 1
    fi
    exec "${docker_base[@]}" -v "$tooling_dir:/tooling:ro" "$dotnet_sdk_image" dotnet "$pasopa_dll" "$@"
    ;;
  *)
    usage
    exit 1
    ;;
esac
