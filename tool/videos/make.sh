#!/usr/bin/env bash
# Makes the how-to videos: make.sh rent, make.sh rent shop, or make.sh all. They land in $WORK/out.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
export PYTHONDONTWRITEBYTECODE=1 HF_HUB_DISABLE_XET=1 WORK="${WORK:-${TMPDIR:-/tmp}/cashflow-videos}"
[ $# -gt 0 ] || { echo "Which account type? Name them, or say all."; exit 1; }
[ "$1" != all ] || set -- cashflow expense debt savings committee bills group grocery todo shop rent fees staff project invoices bookings clinic bus tailor instalments
"$HERE/setup.sh"
"$HERE/capture.sh" "$@"
for step in say listen draw; do
  "$WORK/venv/bin/python" "$HERE/$step.py" "$@"
done
