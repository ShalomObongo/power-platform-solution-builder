#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=/dev/null
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

if [[ ! -d "${ROOT_DIR}/solution_src/src" ]]; then
  echo "solution_src/src is missing" >&2
  exit 1
fi

"${ROOT_DIR}/scripts/docker-power-platform.sh" pac solution pack --zipfile "${ROOT_DIR}/${SOLUTION_ZIP_UNMANAGED}" --folder "${ROOT_DIR}/solution_src/src" --packagetype Unmanaged --allowDelete --allowWrite --clobber
echo "Packed ${SOLUTION_ZIP_UNMANAGED}"
