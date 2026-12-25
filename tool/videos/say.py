"""Speaks every line of the given videos: say.py rent shop. A line that is already spoken is kept."""
import os
import subprocess
import sys
import wave

import numpy as np
from kokoro_onnx import Kokoro

from film import PITCH, RATE, SPEAKER, SPEED, VOICE, WORK, lines, voice_file

# Words the voice gets wrong when written the plain way.
SOUND = {'Press Send a reminder': 'Press: Send a reminder'}

VOICE.mkdir(parents=True, exist_ok=True)
todo = [t for t in dict.fromkeys(t for code in sys.argv[1:] for t in lines(code)) if not voice_file(t).exists()]
if todo:
    mix = sum(part * np.fromfile(WORK / f'model/{name}.bin', np.float32).reshape(-1, 1, 256) for name, part in SPEAKER.items())
    np.savez(WORK / 'model/voices.npz', mix=mix.astype(np.float32))
    speaker = Kokoro(str(WORK / 'model/model.onnx'), str(WORK / 'model/voices.npz'))
for text in todo:
    said = text
    for old, new in SOUND.items():
        said = said.replace(old, new)
    a, rate = speaker.create(said, voice='mix', speed=SPEED, lang='en-us', sentence_pause=0.5, clause_pause=0.22)
    assert rate == RATE
    sweet = subprocess.run(['ffmpeg', '-loglevel', 'error', '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-af',
                            f'rubberband=pitch={PITCH}:pitchq=quality:formant=shifted,equalizer=f=220:t=q:w=1:g=1.5,treble=g=-2:f=5500',
                            '-f', 'f32le', '-'], input=a.astype(np.float32).tobytes(), capture_output=True, check=True).stdout
    part = voice_file(text).with_suffix(f'.{os.getpid()}')
    with wave.open(str(part), 'wb') as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((np.clip(np.frombuffer(sweet, np.float32), -1, 1) * 32767).astype(np.int16).tobytes())
    part.rename(voice_file(text))
print(f'{len(todo)} lines spoken')
