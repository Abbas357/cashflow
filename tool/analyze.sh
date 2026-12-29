#!/usr/bin/env bash
# The code check: `flutter analyze`, passing only when every issue is one of the two notices
# that Flutter's built-in Material and Cupertino libraries have moved to packages (decision 37,
# until Phase 52). Anything else fails, a new deprecation included.
#
#   bash tool/analyze.sh
set -uo pipefail
cd "$(dirname "$0")/.."

# The issues come on one stream and their number on the other: apart, their lines cannot mix.
count="$(mktemp)"
trap 'rm -f "$count"' EXIT
out="$(flutter analyze 2> "$count" | tr -d '\r')"
status=$?

# Flutter puts "-" between the parts of a line on Windows and "•" elsewhere.
known="^ *info (•|-) 'package:flutter/(material|cupertino)\.dart' is deprecated .* (•|-) deprecated_member_use$"
found="$(sed -nE 's/^([0-9]+) issues? found\..*/\1/p' "$count")"
notices="$(grep -cE "$known" <<< "$out")"
# With issues to report, Flutter says only here that a file could not be checked.
broke="$(grep -c 'Error from the analysis server' "$count")"

if [ $status -eq 0 ]; then
  echo "Passed: no issues, and no notice about the Material and Cupertino libraries."
elif [ "$broke" = 0 ] && [ -n "$found" ] && [ "$found" = "$notices" ]; then
  echo "Passed: $notices known notices about the Material and Cupertino libraries, nothing else."
else
  grep -vE "$known" <<< "$out"
  cat "$count"
  echo "Failed: see above. ($notices known notices about the Material and Cupertino libraries are not shown.)"
  exit 1
fi
