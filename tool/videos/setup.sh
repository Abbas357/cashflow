#!/usr/bin/env bash
# Gets the voice, the ear and the drawing tools into $WORK, once. The voice is Kokoro, free to use (Apache 2.0).
set -euo pipefail
WORK="${WORK:-${TMPDIR:-/tmp}/cashflow-videos}"
FROM=https://huggingface.co/onnx-community/Kokoro-82M-v1.0-ONNX/resolve/main
mkdir -p "$WORK/model"
command -v ffmpeg > /dev/null || (apt-get update -qq && apt-get install -y -qq ffmpeg)
[ -x "$WORK/venv/bin/python" ] || python3 -m venv "$WORK/venv"
"$WORK/venv/bin/pip" install -q kokoro-onnx==0.6.1 faster-whisper==1.2.1 pillow==13.0.0 cairosvg==2.9.1
get() { [ -s "$WORK/model/$2" ] || { curl -fsSL --retry 3 -o "$WORK/model/$2.part" "$FROM/$1" && mv "$WORK/model/$2.part" "$WORK/model/$2"; }; }
get onnx/model.onnx model.onnx
get voices/af_heart.bin af_heart.bin
get voices/hf_alpha.bin hf_alpha.bin
