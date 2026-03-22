#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=/dev/null
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

if [[ -z "${PAC_ENVIRONMENT_URL}" ]]; then
  echo "PAC_ENVIRONMENT_URL is empty in .power-platform/project.env" >&2
  exit 1
fi

"${ROOT_DIR}/scripts/docker-power-platform.sh" pac solution export --environment "${PAC_ENVIRONMENT_URL}" --name "${SOLUTION_UNIQUE_NAME}" --path "${ROOT_DIR}/output/${SOLUTION_UNIQUE_NAME}.exported.zip" --managed false --overwrite
