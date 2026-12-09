# Draws wgt/icon.png, the Lumen logo: a house whose doorway is lit.  python3 dev/make-icon.py wgt/icon.png
import sys, math
from PIL import Image, ImageDraw, ImageFilter, ImageChops
S = 4; N = 512 * S
def p(x, y): return (int(x * S), int(y * S))
def px(v): return int(v * S)
mask = Image.new('L', (N, N), 0)
ImageDraw.Draw(mask).rounded_rectangle([0, 0, N - 1, N - 1], radius=px(114), fill=255)
# background: deep warm charcoal, a little lighter at the top
base = Image.new('RGBA', (N, N))
bd = ImageDraw.Draw(base)
for y in range(N):
    t = y / N
    c = (int(34 - 16 * t), int(31 - 15 * t), int(30 - 15 * t), 255)
    bd.line([(0, y), (N, y)], fill=c)
# light spilling out of the doorway, wider on the floor
glow = Image.new('L', (N, N), 0)
g = ImageDraw.Draw(glow)
g.ellipse([*p(256 - 150, 300), *p(256 + 150, 470)], fill=150)
g.ellipse([*p(256 - 70, 250), *p(256 + 70, 420)], fill=255)
glow = glow.filter(ImageFilter.GaussianBlur(px(46)))
warm = Image.new('RGBA', (N, N), (255, 178, 92, 255))
base = Image.composite(warm, base, glow.point(lambda v: int(v * 0.7)))
d = ImageDraw.Draw(base)
ink = (244, 239, 230, 255); w = px(28)
door_l, door_r, floor = 210, 302, 392
outline = [p(door_l - 4, floor), p(132, floor), p(132, 238), p(256, 126), p(380, 238), p(380, floor), p(door_r + 4, floor)]
d.line(outline, fill=ink, width=w, joint='curve')
for q in (outline[0], outline[-1], outline[1], outline[5]):
    d.ellipse([q[0] - w // 2, q[1] - w // 2, q[0] + w // 2, q[1] + w // 2], fill=ink)
# the lit doorway, arched
door = Image.new('L', (N, N), 0)
dd = ImageDraw.Draw(door)
dd.rectangle([*p(door_l + 12, 318), *p(door_r - 12, floor + 14)], fill=255)
dd.ellipse([*p(door_l + 12, 282), *p(door_r - 12, 354)], fill=255)
lit = Image.new('RGBA', (N, N))
ld = ImageDraw.Draw(lit)
for y in range(px(280), px(410)):
    t = (y - px(280)) / px(130)
    ld.line([(0, y), (N, y)], fill=(255, int(232 - 40 * t), int(178 - 70 * t), 255))
base = Image.composite(lit, base, door)
out = Image.new('RGBA', (N, N), (0, 0, 0, 0)); out.paste(base, (0, 0), mask)
out.resize((512, 512), Image.LANCZOS).save(sys.argv[1])
