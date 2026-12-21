#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-crush-run}"
CRUSH_PKG="${CRUSH_PKG:-crush-pkg}"

CAPS="$("$CRUSH_RUN" caps "$ROOT/src/forth.crush")"
if echo "$CAPS" | grep -qE "needs these grants to run:"; then
    echo "FAIL: forth.crush must require zero capabilities"
    echo "$CAPS"
    exit 1
fi
echo "OK: forth.crush requires zero capabilities"
"$CRUSH_RUN" run -L "$ROOT/src" --max-steps unlimited "$ROOT/tests/test_forth.crush" < /dev/null
(cd "$ROOT" && "$CRUSH_PKG" check)
