"""What the voice, the check and the drawing share: the words of one video, and where each piece lies."""
import hashlib
import json
import os
import subprocess
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]
WORK = Path(os.environ.get('WORK') or Path(os.environ.get('TMPDIR', '/tmp')) / 'cashflow-videos')
SHOTS, VOICE, OUT = WORK / 'shots', WORK / 'voice', WORK / 'out'
RATE = 24000
# Two voices mixed: the first is the clear one, the second gives warmth and a light accent. Alone, the second says "dipe" for "type".
SPEAKER, SPEED, PITCH = {'af_heart': 0.7, 'hf_alpha': 0.3}, 0.85, 1.14
END = 'That is all. Now it is your turn.'


def load(code):
    return json.loads((SHOTS / f'{code}.json').read_text())


def lines(code):
    d = load(code)
    return [d['opening'], *(s['text'] for s in d['scenes']), END]


def voice_file(text):
    """Named by its words and the voice, so a line is only spoken again when one of them changes."""
    return VOICE / f'{hashlib.sha1(f"{SPEAKER} {SPEED} {PITCH} {text}".encode()).hexdigest()[:16]}.wav'


def sound(path, rate=RATE):
    raw = subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', str(path), '-ar', str(rate), '-ac', '1', '-f', 'f32le', '-'],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32)
