#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=/dev/null
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

"${ROOT_DIR}/scripts/docker-power-platform.sh" pac solution create-settings --solution-zip "${ROOT_DIR}/${SOLUTION_ZIP_UNMANAGED}" --settings-file "${ROOT_DIR}/${SOLUTION_SETTINGS_PATH}"
