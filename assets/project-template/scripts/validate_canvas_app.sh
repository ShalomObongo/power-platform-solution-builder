#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=/dev/null
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

mkdir -p "${ROOT_DIR}/tmp/official_unpacked"

"${ROOT_DIR}/scripts/pack_canvas_app.sh"
"${ROOT_DIR}/scripts/docker-power-platform.sh" pasopa -test "${ROOT_DIR}/${CANVAS_MSAPP_PATH}"
"${ROOT_DIR}/scripts/docker-power-platform.sh" pac canvas unpack --msapp "${ROOT_DIR}/${CANVAS_MSAPP_PATH}" --sources "${ROOT_DIR}/tmp/official_unpacked"
"${ROOT_DIR}/scripts/docker-power-platform.sh" pac canvas validate --directory "${ROOT_DIR}/tmp/official_unpacked"
