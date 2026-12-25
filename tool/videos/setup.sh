#!/usr/bin/env bash
# Gets the voice, the ear and the drawing tools into $WORK, once. The voice is Supertonic 3 (OpenRAIL-M):
# free to use, also for business, if people are told that it is made by a computer.
set -euo pipefail
WORK="${WORK:-${TMPDIR:-/tmp}/cashflow-videos}"
mkdir -p "$WORK/model"
command -v ffmpeg > /dev/null || (apt-get update -qq && apt-get install -y -qq ffmpeg)
[ -x "$WORK/venv/bin/python" ] || python3 -m venv "$WORK/venv"
"$WORK/venv/bin/pip" install -q supertonic==1.3.1 faster-whisper==1.2.1 pillow==13.0.0 cairosvg==2.9.1
SUPERTONIC_CACHE_DIR="$WORK/model/supertonic" "$WORK/venv/bin/python" -c 'from supertonic import TTS; TTS()'
