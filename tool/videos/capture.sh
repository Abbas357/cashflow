#!/usr/bin/env bash
# Draws the screens of the given account types into $WORK/shots: capture.sh rent shop
# With DRAFT=1 they go to $WORK/draft, small, and what is typed is not drawn letter by letter.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-${TMPDIR:-/tmp}/cashflow-videos}"
FONTS="$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")/bin/cache/artifacts/material_fonts"
OUT="$WORK/${DRAFT:+draft}"
[ -n "${DRAFT:-}" ] || OUT="$WORK/shots"
mkdir -p "$WORK/app" "$OUT"
python3 "$HERE/app_copy.py" "$WORK"
cd "$WORK/app"
for type in "$@"; do
  echo "import 'screenshots_test.dart'; void main() => drawTour('$type');" > "test/tour_${type}_test.dart"
done
flutter test --no-pub --concurrency=4 $(printf "test/tour_%s_test.dart " "$@") --dart-define=SHOTS="$OUT" --dart-define=FONTS="$FONTS" \
  --dart-define=SCALE="${DRAFT:-3}" --dart-define=DRAFT="$([ -n "${DRAFT:-}" ] && echo true || echo false)"
