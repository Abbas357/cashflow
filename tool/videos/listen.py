"""Writes down what the voice really says and shows every line that differs from the script: listen.py rent shop."""
import re
import sys

import numpy as np
from faster_whisper import WhisperModel

from film import lines, sound, voice_file

# Two ways to write the same sound.
SAME = {'1': 'one', '2': 'two', '3': 'three', '4': 'four', '5': 'five', '6': 'six', 'colour': 'color', 'centre': 'center',
        'instalment': 'installment', 'instalments': 'installments', 'taylor': 'tailor'}


def words(s):
    return ''.join(SAME.get(w, w) for w in re.sub(r'[^a-z0-9 ]', '', s.lower().replace('-', ' ')).split())


def hear(ear, text):
    # Without quiet at both ends the first or last word is often missed.
    a = np.concatenate([np.zeros(12000, np.float32), sound(voice_file(text), 16000), np.zeros(8000, np.float32)])
    return ' '.join(s.text.strip() for s in ear.transcribe(a, beam_size=5)[0])


texts = list(dict.fromkeys(t for code in sys.argv[1:] for t in lines(code)))
left = {t: [] for t in texts}
# The small ear is quick; the better one hears only what the first did not make out.
for name in ('base.en', 'small.en'):
    ear = WhisperModel(name, device='cpu', compute_type='int8', cpu_threads=2)
    for text in list(left):
        left[text].append(hear(ear, text))
        if words(left[text][-1]) == words(text):
            del left[text]
for text, heard in left.items():
    print(f'DIFFERS {voice_file(text).name}\n  written: {text}\n  heard:   ' + '\n           '.join(heard))
print(f'{len(texts)} lines heard, {len(left)} differ')
