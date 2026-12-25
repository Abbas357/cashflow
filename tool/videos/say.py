"""Speaks every line of the given videos: say.py rent shop. A line that is already spoken is kept."""
import os
import subprocess
import sys
import wave

import numpy as np
from kokoro_onnx import Kokoro

from film import RATE, VOICE, WORK, lines, voice_file

# Words the voice gets wrong when written the plain way.
SOUND = {'Press Send a reminder': 'Press: Send a reminder'}

VOICE.mkdir(parents=True, exist_ok=True)
todo = [t for t in dict.fromkeys(t for code in sys.argv[1:] for t in lines(code)) if not voice_file(t).exists()]
if todo:
    np.savez(WORK / 'model/voices.npz', af_heart=np.fromfile(WORK / 'model/af_heart.bin', np.float32).reshape(-1, 1, 256))
    speaker = Kokoro(str(WORK / 'model/model.onnx'), str(WORK / 'model/voices.npz'))
for text in todo:
    said = text
    for old, new in SOUND.items():
        said = said.replace(old, new)
    a, rate = speaker.create(said, voice='af_heart', speed=0.8, lang='en-us', sentence_pause=0.6, clause_pause=0.25)
    assert rate == RATE
    # Slowed further in the model itself, the voice says a small "uh" before some words.
    slow = subprocess.run(['ffmpeg', '-loglevel', 'error', '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-af', 'rubberband=tempo=0.86', '-f', 'f32le', '-'],
                          input=a.astype(np.float32).tobytes(), capture_output=True, check=True).stdout
    part = voice_file(text).with_suffix(f'.{os.getpid()}')
    with wave.open(str(part), 'wb') as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((np.clip(np.frombuffer(slow, np.float32), -1, 1) * 32767).astype(np.int16).tobytes())
    part.rename(voice_file(text))
print(f'{len(todo)} lines spoken')
