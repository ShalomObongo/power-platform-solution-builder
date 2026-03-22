#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_ENV="${ROOT_DIR}/.power-platform/project.env"

if [[ ! -f "${PROJECT_ENV}" ]]; then
  echo "Missing ${PROJECT_ENV}" >&2
  exit 1
fi

# shellcheck source=/dev/null
source "${PROJECT_ENV}"

: "${SOLUTION_UNIQUE_NAME:?SOLUTION_UNIQUE_NAME must be set in .power-platform/project.env}"

export ROOT_DIR
export PAC_HOME="${PAC_HOME:-${ROOT_DIR}/.power-platform/pac-home}"
export DOTNET_SDK_IMAGE="${DOTNET_SDK_IMAGE:-mcr.microsoft.com/dotnet/sdk:10.0}"
export PAC_VERSION="${PAC_VERSION:-2.4.1}"
export POWERAPPS_TOOLING_DIR="${POWERAPPS_TOOLING_DIR:-${ROOT_DIR}/tmp/PowerApps-Tooling}"

mkdir -p "${PAC_HOME}" "${ROOT_DIR}/output" "${ROOT_DIR}/tmp" "${ROOT_DIR}/work"
