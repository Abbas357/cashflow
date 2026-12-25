"""One picture with every scene of a video, to look at: sheet.py <folder of shots> <code>..."""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FONTS = Path(__file__).resolve().parents[2] / 'assets/fonts'
shots = Path(sys.argv[1])
small = ImageFont.truetype(str(FONTS / 'roboto-medium.ttf'), 15)
w, h, top, across = 250, 419, 62, 8

for code in sys.argv[2:]:
    d = json.loads((shots / f'{code}.json').read_text())
    lw, lh = d['size']
    rows = -(-len(d['scenes']) // across)
    sheet = Image.new('RGB', (across * (w + 8), rows * (h + top + 8)), 'white')
    draw = ImageDraw.Draw(sheet)
    for i, s in enumerate(d['scenes']):
        im = Image.open(shots / f"{s['frames'][-1]}.png").convert('RGB').resize((int(lw * 2), int(lh * 2)))
        if s['rect']:
            ImageDraw.Draw(im).rounded_rectangle([v * 2 for v in s['rect']], 12, outline=(227, 20, 30), width=9)
        x, y = i % across * (w + 8), i // across * (h + top + 8)
        sheet.paste(im.resize((w, h), Image.LANCZOS), (x, y + top))
        line, lines = '', []
        for word in f"{i + 1}{'*' if s['kind'] == 'press' else ''} {s['text']}".split():
            if small.getlength(f'{line} {word}') > w:
                lines.append(line)
                line = word
            else:
                line = f'{line} {word}'.strip()
        for k, t in enumerate(lines + [line]):
            draw.text((x, y + 2 + k * 17), t, font=small, fill='black')
    words = sum(len(s['text'].split()) for s in d['scenes']) + len(d['opening'].split()) + 10
    print(code, len(d['scenes']), 'scenes, about', round(words * 60 / 142 + len(d['scenes']) * 1.5 + 4), 'seconds')
    sheet.save(shots / f'sheet_{code}.png')
