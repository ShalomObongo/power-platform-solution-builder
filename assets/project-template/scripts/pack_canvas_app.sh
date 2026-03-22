#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=/dev/null
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

if [[ ! -d "${ROOT_DIR}/powerapps_app_src" ]]; then
  echo "powerapps_app_src/ is missing" >&2
  exit 1
fi

"${ROOT_DIR}/scripts/docker-power-platform.sh" pasopa -pack "${ROOT_DIR}/${CANVAS_MSAPP_PATH}" "${ROOT_DIR}/powerapps_app_src"
echo "Packed ${CANVAS_MSAPP_PATH}"
