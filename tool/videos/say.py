"""Speaks every line of the given videos: say.py rent shop. A line that is already spoken is kept."""
import os
import re
import sys
import wave
import zlib

import numpy as np
from supertonic import TTS

from film import PACE, RATE, SPEAKER, VOICE, WORK, lines, voice_file

# Words the voice gets wrong when written the plain way.
SOUND = {'Collection, Arrears': 'Collection, Areers'}
# Lines that came out badly by chance: another number is another try.
TRY = {
    'Type what you received. A part is fine too. The oldest month is paid first.': 1,
    'Coming days shows the seats already sold.': 1,
    'Dues shows the passengers who still owe.': 4,
    'This is Staff and Salary. It works out what each person is paid, with advances and days absent.': 1,
    'Check the list, then save. Each one gets a slip.': 2,
    'Dues shows who has not paid in full.': 3,
    'Patient dues shows who still owes.': 2,
    'PDF and CSV makes a file, to keep, send or print.': 3,
    'Due dates shows what is late, and what is due next.': 1,
    'Choose Shop.': 1,
    'Press Save cost.': 3,
    'Scan a barcode, with the camera or a scanner.': 1,
}


def trim(a):
    """Without the quiet before the first word and after the last."""
    loud = np.flatnonzero(np.abs(a) > 0.01)
    return a[max(0, loud[0] - RATE // 25):loud[-1] + RATE // 12]


def speed(said):
    """The voice hurries short lines, so each line is given the time its letters and pauses need."""
    alone = speaker.synthesize(said, style, total_steps=1, speed=1, lang='en')[1].item()
    # Three quarters of a second is the quiet round the words, which is cut off afterwards.
    need = len(said) / PACE + 0.35 * len(re.findall('[.?!:] ', said)) + 0.15 * said.count(', ') + 0.75
    return min(1.1, max(0.75, alone / need))


VOICE.mkdir(parents=True, exist_ok=True)
todo = [t for t in dict.fromkeys(t for code in sys.argv[1:] for t in lines(code)) if not voice_file(t).exists()]
if todo:
    speaker = TTS(model_dir=WORK / 'model/supertonic', auto_download=False, intra_op_num_threads=2)
    style = speaker.get_voice_style(SPEAKER)
    assert speaker.sample_rate == RATE
for text in todo:
    said = text
    for old, new in SOUND.items():
        said = said.replace(old, new)
    pace = speed(said)
    # The voice is a little different each time; a fixed start makes a line come out the same again.
    np.random.seed(zlib.crc32(text.encode()) + TRY.get(text, 0))
    a = trim(speaker.synthesize(said, style, total_steps=16, speed=pace, lang='en')[0].squeeze())
    # Every line equally loud.
    a = a * min(0.1 / np.sqrt(np.mean(a ** 2)), 0.98 / np.abs(a).max())
    part = voice_file(text).with_suffix(f'.{os.getpid()}')
    with wave.open(str(part), 'wb') as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((a * 32767).astype(np.int16).tobytes())
    part.rename(voice_file(text))
print(f'{len(todo)} lines spoken')
