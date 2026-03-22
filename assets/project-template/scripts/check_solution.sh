#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=/dev/null
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

mkdir -p "${ROOT_DIR}/${SOLUTION_CHECK_OUTPUT_DIR}"

"${ROOT_DIR}/scripts/docker-power-platform.sh" pac solution check --path "${ROOT_DIR}/${SOLUTION_ZIP_UNMANAGED}" --outputDirectory "${ROOT_DIR}/${SOLUTION_CHECK_OUTPUT_DIR}" --geo "${SOLUTION_CHECK_GEO}"
