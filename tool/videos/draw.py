"""Draws the videos from the screens, the voice and the exact place of what each line speaks of: draw.py rent shop."""
import io
import subprocess
import sys
import wave

import cairosvg
import numpy as np
from PIL import Image, ImageDraw, ImageFont

from film import END, OUT, RATE, REPO, SHOTS, load, sound, voice_file

W, H, FPS = 1080, 1920, 30
LEAD = 0.35  # the quiet before each line
PX, PY, PW = 70, 322, 940
GREEN, INK, BACK, RED, WHITE = (0, 107, 60), (26, 26, 26), (244, 246, 245), (227, 20, 30), (255, 255, 255)


def font(weight, size):
    return ImageFont.truetype(str(REPO / f'assets/fonts/roboto-{weight}.ttf'), size)


def wrap(text, f, width):
    lines, line = [], ''
    for word in text.split():
        if line and f.getlength(f'{line} {word}') > width:
            lines.append(line)
            line = word
        else:
            line = f'{line} {word}'.strip()
    return [*lines, line]


def even(text, f, width):
    """The same lines, made about as long as each other, so that no single word is left alone."""
    lines = wrap(text, f, width)
    if len(lines) == 1:
        return lines
    while len(wrap(text, f, width - 10)) == len(lines) < len(text.split()):
        width -= 10
    return wrap(text, f, width)


def ease(x):
    x = min(1.0, max(0.0, x))
    return x * x * (3 - 2 * x)


def stamp(x):
    ms = round(x * 1000)
    return f'{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}'


class Film:
    def __init__(self, code):
        self.code, self.d = code, load(code)
        self.k = PW / self.d['size'][0]
        self.ph = round(self.d['size'][1] * self.k)
        big = Image.new('L', (PW * 2, self.ph * 2), 0)
        ImageDraw.Draw(big).rounded_rectangle((0, 0, PW * 2 - 1, self.ph * 2 - 1), 72, fill=255)
        self.mask = big.resize((PW, self.ph), Image.LANCZOS)
        self.kept = {}

    def icon(self, size):
        svg = REPO / f'assets/icons/types/{self.code}.svg'
        png = cairosvg.svg2png(url=str(svg if svg.exists() else REPO / 'assets/brand/logo.svg'), output_width=size, output_height=size)
        return Image.open(io.BytesIO(png)).convert('RGBA')

    def screen(self, name):
        if name not in self.kept:
            if len(self.kept) > 24:
                self.kept.clear()
            self.kept[name] = Image.open(SHOTS / f'{name}.png').convert('RGB').resize((PW, self.ph), Image.LANCZOS)
        return self.kept[name]

    def card(self):
        im = Image.new('RGB', (W, H), GREEN)
        d = ImageDraw.Draw(im)
        d.rounded_rectangle((W // 2 - 150, 520, W // 2 + 150, 820), 64, fill=WHITE)
        ic = self.icon(220)
        im.paste(ic, (W // 2 - 110, 560), ic)
        y = 900
        for line in even(self.d['label'], font('bold', 88), 940):
            d.text((W // 2, y), line, font=font('bold', 88), fill=WHITE, anchor='ma')
            y += 104
        y += 24
        for line in even(self.d['card'], font('regular', 50), 860):
            d.text((W // 2, y), line, font=font('regular', 50), fill=(226, 242, 233), anchor='ma')
            y += 68
        d.text((W // 2, 1740), 'Cash Flow', font=font('medium', 44), fill=WHITE, anchor='ma')
        return im

    def ending(self):
        im = Image.new('RGB', (W, H), GREEN)
        d = ImageDraw.Draw(im)
        first, then = END.split('. ')
        d.text((W // 2, 860), f'{first}.', font=font('bold', 88), fill=WHITE, anchor='ma')
        d.text((W // 2, 980), then, font=font('regular', 54), fill=(226, 242, 233), anchor='ma')
        d.text((W // 2, 1740), 'Cash Flow', font=font('medium', 44), fill=WHITE, anchor='ma')
        return im

    def page(self, text):
        im = Image.new('RGB', (W, H), BACK)
        d = ImageDraw.Draw(im)
        ic = self.icon(64)
        im.paste(ic, (PX, 44), ic)
        d.text((PX + 84, 76), self.d['label'], font=font('bold', 40), fill=INK, anchor='lm')
        size = 50
        while len(wrap(text, font('medium', size), PW)) > 3:
            size -= 2
        for i, line in enumerate(wrap(text, font('medium', size), PW)):
            d.text((PX, 138 + i * round(size * 1.18)), line, font=font('medium', size), fill=INK)
        d.rounded_rectangle((PX - 3, PY - 3, PX + PW + 2, PY + self.ph + 2), 39, fill=(205, 214, 209))
        return im

    def hole(self, rect):
        """The place spoken of, with room for the field labels that sit on its edge, and for the line round it."""
        l, t, r, b = (v * self.k for v in rect)
        return max(17, l - 20), max(17, t - 20), min(PW - 18, r + 20), min(self.ph - 18, b + 20)

    def ring(self, rect, wider):
        """A bold red line, with a white one inside so that it also shows on a red button."""
        out = []
        for grow, wide in ((5, 5), (15, 11)):
            im = Image.new('L', (PW * 2, self.ph * 2), 0)
            l, t, r, b = self.hole(rect)
            g = grow + wider
            ImageDraw.Draw(im).rounded_rectangle([v * 2 for v in (l - g, t - g, r + g, b + g)], 36 + g * 2, outline=255, width=wide * 2)
            out.append(im.resize((PW, self.ph), Image.LANCZOS))
        return out

    def plan(self):
        scenes = [dict(kind='card', text=self.d['opening']), *map(dict, self.d['scenes']), dict(kind='end', text=END)]
        t = 0.0
        for p in scenes:
            p['sound'] = sound(voice_file(p['text']))
            said = len(p['sound']) / RATE
            p['start'], p['voice'], p['said'] = t, t + LEAD, said
            typing = 0
            if len(p.get('frames', ())) > 1:
                p['type'] = LEAD + said * 0.3
                p['pace'] = min(0.16, 2.0 / len(p['frames']))
                typing = p['type'] + p['pace'] * len(p['frames'])
            p['len'] = max(LEAD + said, typing) + (0.95 if p['kind'] in ('press', 'end') else 0.75)
            t += p['len']
        return scenes, t

    def make(self):
        OUT.mkdir(parents=True, exist_ok=True)
        scenes, long = self.plan()
        track = np.zeros(int((long + 0.2) * RATE), np.float32)
        for p in scenes:
            i = int(p['voice'] * RATE)
            track[i:i + len(p['sound'])] += p['sound']
        wav, mp4 = OUT / f'{self.code}.wav', OUT / f'{self.code}.mp4'
        with wave.open(str(wav), 'wb') as w:
            w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
            w.writeframes((np.clip(track, -1, 1) * 32767).astype(np.int16).tobytes())
        (OUT / f'{self.code}.srt').write_text('\n'.join(
            f"{i + 1}\n{stamp(p['voice'])} --> {stamp(p['voice'] + p['said'])}\n{p['text']}\n" for i, p in enumerate(scenes)))
        ff = subprocess.Popen(
            ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(FPS),
             '-i', '-', '-i', str(wav), '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', '-pix_fmt', 'yuv420p', '-threads', '2',
             '-af', 'loudnorm=I=-16:TP=-1.5:LRA=11,aresample=48000', '-c:a', 'aac', '-b:a', '160k',
             '-movflags', '+faststart', '-shortest', str(mp4)], stdin=subprocess.PIPE)
        before = None
        for p in scenes:
            before = self.scene(p, before, ff.stdin)
        ff.stdin.close()
        assert ff.wait() == 0
        wav.unlink()
        print(f"{self.code} {long:.0f} s, {len(scenes) - 2} scenes, {mp4.stat().st_size / 1e6:.1f} MB{'  TOO LONG' if long >= 180 else ''}")

    def scene(self, p, before, pipe):
        count = round(p['len'] * FPS)
        if p['kind'] in ('card', 'end'):
            still = self.card() if p['kind'] == 'card' else self.ending()
            raw = still.tobytes()
            for i in range(count):
                f = ease(i / FPS / 0.4)
                pipe.write(raw if before is None or f >= 1 else Image.blend(before, still, f).tobytes())
            return still

        base = self.page(p['text'])
        red, white = Image.new('RGB', (PW, self.ph), RED), Image.new('RGB', (PW, self.ph), WHITE)
        rings = {}

        def at_time(at):
            """What the picture shows then. The same answer means the same picture."""
            shown = p['frames'][0]
            if 'type' in p and at >= p['type']:
                shown = p['frames'][min(len(p['frames']) - 1, 1 + int((at - p['type']) / p['pace']))]
            tap = (at - (p['len'] - 0.75)) / 0.55 if p['kind'] == 'press' else -1
            level = round(ease((at - 0.3) / 0.45) * 14) if p['rect'] else 0
            return shown, level, round(tap * 16) if 0 <= tap <= 1 else -1

        def draw(shown, level, tap):
            s = self.screen(shown)
            if level:
                if level not in rings:
                    if len(rings) > 1:
                        rings.clear()
                    rings[level] = [m.point(lambda v: int(v * level / 14)) for m in self.ring(p['rect'], 46 * (1 - level / 14))]
                inner, outer = rings[level]
                s = Image.composite(red, Image.composite(white, s, inner), outer)
            if tap >= 0:
                l, t, r, b = self.hole(p['rect'])
                rad = 24 + 60 * ease(tap / 16)
                x, y = (l + r) / 2, (t + b) / 2
                for color, grow in ((white, 7), (red, 0)):
                    m = Image.new('L', (PW, self.ph), 0)
                    ImageDraw.Draw(m).ellipse((x - rad - grow, y - rad - grow, x + rad + grow, y + rad + grow), fill=int(205 * (1 - tap / 16)))
                    s = Image.composite(color, s, m)
            im = base.copy()
            im.paste(s, (PX, PY), self.mask)
            return im

        last = raw = None
        for i in range(count):
            now = at_time(i / FPS)
            f = ease(i / FPS / 0.35)
            if f < 1:
                im = draw(*now)
                pipe.write((im if before is None else Image.blend(before, im, f)).tobytes())
                continue
            if now != last:
                last, raw = now, draw(*now).tobytes()
            pipe.write(raw)
        shown, level, _ = at_time(p['len'])
        return draw(shown, level, -1)


for code in sys.argv[1:]:
    Film(code).make()
