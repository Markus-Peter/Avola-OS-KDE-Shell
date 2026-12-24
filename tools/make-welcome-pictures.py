#!/usr/bin/env python3
"""The pictures of the "Welcome to Avola" tour (share/welcome/, read docs/welcome-tour.md).

    tools/make-welcome-pictures.py <Linux-Apps checkout>     (needs PySide6 and the Inter font for the two key caps)

Writes share/welcome/images/<name>-{dark,light}.svg, 560 x 280 units. All our own drawings: the Doorway, the marks of
PTLA (from Linux-Apps, its own dark and light files), SLIDE and PULSE, and made-up windows. Plain SVG – no fonts (text
as paths), no links, no words that would need a translation. Don't edit the SVGs by hand.
"""
import base64
import json
import math
import os
import sys
from pathlib import Path

os.environ.setdefault('QT_QPA_PLATFORM', 'offscreen')
from PySide6.QtGui import QFont, QGuiApplication, QPainterPath

OUT = Path(__file__).resolve().parent.parent / 'share/welcome/images'
SRC = Path(__file__).resolve().parent / 'welcome'
APPS = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / 'linux-apps')
QGuiApplication([])

PAL = {   # Avola's own dark and light colours (branding: Doorway)
    'dark': dict(bg='#0E0F13', win='#1B1D23', card='#262931', line='#3A3E48', ink='#E9E9EC', dim='#8B8F9A', gold='#E6C15A', on='#0E0F13'),
    'light': dict(bg='#F4F4F6', win='#FFFFFF', card='#ECEDF1', line='#CFD1D8', ink='#17181B', dim='#7C808A', gold='#B08A1E', on='#FFFFFF')}
TILES = ['#14B8A6', '#8B5CF6', '#F59E0B', '#EC4899', '#22C55E', '#6366F1']


def rect(x, y, w, h, r, fill, extra=''):
    return f'<rect x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" rx="{r:g}" fill="{fill}" {extra}/>'


def line(d, colour, w, extra=''):
    return f'<path d="{d}" fill="none" stroke="{colour}" stroke-width="{w:g}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'


def at(x, y, s, body):
    return f'<g transform="translate({x:g} {y:g}) scale({s:g})">{body}</g>'


def text(t, x, y, px, colour):
    """Text as a path, centred on x, y."""
    f = QFont('Inter'); f.setPixelSize(px); f.setWeight(QFont.DemiBold)
    p = QPainterPath(); p.addText(0, 0, f, t)
    b = p.boundingRect(); d = []; i = 0
    dx, dy = x - b.center().x(), y - b.center().y()
    while i < p.elementCount():
        e = p.elementAt(i)
        if e.type == QPainterPath.CurveToElement:
            q = [p.elementAt(i + k) for k in range(3)]
            d.append('C' + ' '.join(f'{a.x + dx:.2f} {a.y + dy:.2f}' for a in q)); i += 3
        else:
            d.append(f'{"M" if e.type == QPainterPath.MoveToElement else "L"}{e.x + dx:.2f} {e.y + dy:.2f}'); i += 1
    return f'<path d="{"".join(d)}" fill="{colour}"/>'


def door(c):      # the Doorway, as in branding/avola/avola-mark-*.svg (x 18-82, y 14-92)
    return (line('M22 88V46a28 28 0 0 1 56 0v42', c['ink'], 8) + line('M38 88V52a12 12 0 0 1 24 0v36', c['gold'], 8))


def ring(c):      # the ring of PULSE's and SLIDE's marks, 54 units
    return f'<circle cx="27" cy="27" r="24" fill="{c["win"]}"/><circle cx="27" cy="27" r="24" fill="{c["gold"]}" fill-opacity=".14" stroke="{c["gold"]}" stroke-width="1.8"/>'


def pulse(c):     # PulseLogo.qml
    return ring(c) + line('M9 28H18L22 20L27 38L32 14L36 28H45', c['gold'], 2.8)


def slide(c):     # SlideLogo.qml
    disc = ''.join(f'<ellipse cx="{x}" cy="{y}" rx="9" ry="3.6" fill="none" stroke="{c["gold"]}" stroke-width="2.6" stroke-opacity="{o}"/>'
                   for x, y, o in ((22, 21, 1), (27, 27, .6), (32, 33, .35)))
    return ring(c) + disc + line('M13 41H37M33 38L37 41L33 44', c['gold'], 2.6)


def mic(c):
    return (f'<rect x="21" y="12" width="12" height="19" rx="6" fill="{c["gold"]}"/>'
            + line('M16 26a11 11 0 0 0 22 0M27 37v5M21.5 42h11', c['gold'], 2.6))


def dots(c):      # three colours: "make it yours"
    return ''.join(f'<circle cx="{x}" cy="{y}" r="6.5" fill="{f}"/>' for x, y, f in ((27, 18.5, c['gold']), (19.5, 32, '#22A06B'), (34.5, 32, '#D6409F')))


def ptla(mode):
    s = (APPS / f'ptla/data/logo/ptla-logo-avola-{mode}.svg').read_text()
    return s[s.index('>') + 1:s.rindex('</svg>')]


def tile(x, y, s, colour, r=.28):
    return rect(x, y, s, s, s * r, colour) + rect(x + s * .28, y + s * .28, s * .44, s * .44, s * .12, '#FFFFFF', 'fill-opacity=".85"')


def window(c, x, y, w, h):
    return (rect(x, y, w, h, 10, c['win'], f'stroke="{c["line"]}"')
            + ''.join(f'<circle cx="{x + w - 14 - 12 * i:g}" cy="{y + 12:g}" r="3" fill="{c["gold"] if i == 0 else c["line"]}"/>' for i in range(3)))


def tick(x, y, c):
    return f'<circle cx="{x:g}" cy="{y:g}" r="7.5" fill="{c["gold"]}"/>' + line(f'M{x - 3.2:g} {y + .2:g}l2.3 2.3 4.3-4.6', c['on'], 1.9)


def avola(c, mode):
    b = '<defs><radialGradient id="g" cx=".5" cy=".5" r=".5">' + ''.join(
        f'<stop offset="{o}" stop-color="{c["gold"]}" stop-opacity="{a}"/>' for o, a in ((0, .42), (.5, .14), (1, 0))) + '</radialGradient></defs>'
    b += '<ellipse cx="280" cy="150" rx="210" ry="130" fill="url(#g)"/>'
    b += f'<path d="M264 214L70 262H490L296 214Z" fill="{c["gold"]}" fill-opacity=".10"/>'
    b += at(280 - 50 * 2.15, 20, 2.15, door(c))
    small = ring(c) + at(27 - 50 * .36, 8.5, .36, door(c)) + tile(12, 33, 8, TILES[0]) + tile(23, 35, 8, TILES[2]) + tile(34, 33, 8, TILES[1])
    for x, y, s, m in ((40, 164, 1.42, small), (146, 186, 1.16, pulse(c)), (351, 186, 1.16, slide(c)), (443, 164, 1.42, ring(c) + dots(c))):
        b += at(x, y, s, m)
    return b


def ptla_page(c, mode):
    b = at(8, 22, .47, ptla(mode)) + window(c, 262, 30, 272, 220)
    b += rect(263, 52, 62, 197, 0, c['card'], 'fill-opacity=".6"')
    for i in range(7):
        on = i == 2
        if on: b += rect(269, 62 + i * 24, 50, 17, 6, c['gold'], 'fill-opacity=".32"')
        b += rect(276, 68 + i * 24, (34, 26, 36, 22, 30, 25, 32)[i], 5, 2.5, c['ink'] if on else c['dim'], 'fill-opacity=".8"')
    for i in range(6):
        x, y = 336 + (i % 2) * 97, 62 + (i // 2) * 61
        chosen = i in (0, 3, 4)
        b += rect(x, y, 90, 53, 9, c['card'], f'stroke="{c["gold"] if chosen else c["line"]}" stroke-width="{1.6 if chosen else 1}"')
        b += tile(x + 9, y + 9, 20, TILES[i]) + rect(x + 36, y + 13, (30, 24, 28, 32, 22, 30)[i], 5, 2.5, c['ink'], 'fill-opacity=".9"')
        b += rect(x + 9, y + 36, (56, 62, 48, 58, 64, 50)[i], 4, 2, c['dim'], 'fill-opacity=".7"')
        if chosen: b += tick(x + 80, y + 10, c)
    return b


def slide_page(c, mode):
    def disc(x, y, o, solid=False):
        body = f'M{x - 62} {y}v20a62 23 0 0 0 124 0v-20'
        return (f'<path d="{body}" fill="{c["card"]}" stroke="{c["gold"]}" stroke-opacity="{o}" stroke-width="2.5"/>'
                f'<ellipse cx="{x}" cy="{y}" rx="62" ry="23" fill="{c["gold"] if solid else c["win"]}" stroke="{c["gold"]}" stroke-opacity="{o}" stroke-width="2.5"/>')
    b = line('M60 224H500', c['line'], 2)
    # before (go back) · now (running, kept) · newer (update)
    b += disc(104, 150, .45) + disc(456, 150, .7) + at(280 - 280 * 1.22, 128 - 128 * 1.22, 1.22, disc(280, 132, 1, True))
    b += at(280 - 50 * .4, 128 - 14, .4, line('M22 88V46a28 28 0 0 1 56 0v42', c['on'], 9) + line('M38 88V52a12 12 0 0 1 24 0v36', c['on'], 9))
    b += line('M192 96C176 70 142 68 122 98M121 82l0 18 17-4', c['dim'], 4)                    # back to the one before
    b += line('M438 98C418 68 384 70 368 96M385 94l-18 4-1-18', c['gold'], 4)                   # the update comes in
    for x, col, r in ((104, c['dim'], 6), (280, c['gold'], 9), (456, c['dim'], 6)):
        b += f'<circle cx="{x}" cy="224" r="{r}" fill="{col}"/>'
    b += f'<circle cx="280" cy="224" r="15" fill="none" stroke="{c["gold"]}" stroke-width="2" stroke-opacity=".5"/>'
    b += rect(80, 146, 48, 6, 3, c['dim'], 'fill-opacity=".55"') + line('M456 140v17m-7-7l7 7 7-7', c['gold'], 3.4)
    return b


def graph(x, y, w, h, vals, c, alpha=.2):
    pts = [(x + w * i / (len(vals) - 1), y + h - h * v) for i, v in enumerate(vals)]
    d = 'M' + 'L'.join(f'{a:.1f} {b:.1f}' for a, b in pts)
    return f'<path d="{d}L{x + w:g} {y + h:g}L{x:g} {y + h:g}Z" fill="{c["gold"]}" fill-opacity="{alpha}"/>' + line(d, c['gold'], 2)


def wave(n, seed, base, amp):
    return [max(.04, min(.96, base + amp * (.55 * math.sin(i * .55 + seed) + .3 * math.sin(i * 1.27 + seed * 2.1) + .25 * math.sin(i * 2.3 + seed * .7)))) for i in range(n)]


def pulse_page(c, mode):
    b = rect(26, 14, 508, 30, 10, c['win'], f'stroke="{c["line"]}"')                            # the top bar
    b += at(38, 19.5, .11, door(c)) + ''.join(rect(62 + 22 * i, 21, 16, 16, 4, c['gold'] if i == 0 else c['card']) for i in range(4))
    b += rect(250, 26, 60, 6, 3, c['ink'], 'fill-opacity=".85"')
    b += rect(392, 18, 126, 22, 8, c['gold'], 'fill-opacity=".18"') + at(396, 18.5, .39, pulse(c))
    for i in range(3): b += graph(424 + 31 * i, 23, 25, 12, wave(9, i * 2 + 1, .5, .5), c, .25)
    b += f'<path d="M448 50l7-6 7 6Z" fill="{c["win"]}"/>'
    b += rect(150, 52, 384, 214, 12, c['win'], f'stroke="{c["line"]}"')                          # its panel
    b += at(34, 100, 1.7, pulse(c))
    b += rect(164, 64, 356, 92, 9, c['card'])
    b += rect(176, 74, 44, 6, 3, c['ink'], 'fill-opacity=".9"') + ''.join(rect(446 + 24 * i, 71, 20, 11, 5.5, c['gold'], 'fill-opacity=".3"') for i in range(3))
    b += ''.join(line(f'M176 {y}H508', c['line'], .8) for y in (98, 118, 138)) + graph(176, 90, 332, 56, wave(46, 1.3, .46, .46), c)
    for i in range(3):
        x = 164 + i * 121
        b += rect(x, 166, 114, 88, 9, c['card']) + rect(x + 10, 176, (34, 28, 40)[i], 6, 3, c['ink'], 'fill-opacity=".9"')
        b += line(f'M{x + 10} 216H{x + 104}', c['line'], .8) + graph(x + 10, 192, 94, 52, wave(16, 3 + i * 1.7, (.62, .3, .45)[i], (.12, .4, .4)[i]), c)
    return b


def look_page(c, mode):
    looks = {'dark': [('#0F2A2E', '#8EC3CB', '#17363B'), ('#0E0F13', '#E6C15A', '#1B1D23'), ('#120A1C', '#E5389B', '#221530')],
             'light': [('#DCEBED', '#48919C', '#FFFFFF'), ('#F0EBDD', '#B08A1E', '#FFFFFF'), ('#F3E1EC', '#C42B80', '#FFFFFF')]}[mode]
    ink = '#E9E9EC' if mode == 'dark' else '#2A2C33'

    def desk(kind, bg, acc, win):
        s = rect(0, 0, 240, 150, 10, bg, f'stroke="{c["line"]}" stroke-width="1.5"')
        if kind != 1:      # the real wallpapers: Midgard's aurora, Supernova's shockwave (tools/welcome/, made from the themes' own files)
            pic = SRC / f'{"midgard-aurora" if kind == 0 else "supernova-shockwave"}-{mode}.jpg'
            s += f'<image x="0" y="0" width="240" height="150" xlink:href="data:image/jpeg;base64,{base64.b64encode(pic.read_bytes()).decode()}"/>'
            s += ''.join(f'<path d="M0 0H10A10 10 0 0 0 0 10Z" fill="{c["bg"]}" transform="translate({x} {y}) scale({i} {j})"/>'
                         for x, y, i, j in ((0, 0, 1, 1), (240, 0, -1, 1), (0, 150, 1, -1), (240, 150, -1, -1)))
            s += f'<rect x="0" y="0" width="240" height="150" rx="10" fill="none" stroke="{c["line"]}" stroke-width="1.5"/>'
        else:    # Avola's arches
            for r in range(24, 132, 18): s += line(f'M{120 - r * .85:g} 148V{112 - r * .1:g}a{r * .85:g} {r * .62:g} 0 0 1 {r * 1.7:g} 0V148', acc, 1.6, f'stroke-opacity="{.75 - r / 210:.2f}"')
        s += rect(8, 7, 224, 12, 5, win) + rect(13, 10, 14, 6, 3, acc) + rect(105, 11, 30, 4, 2, ink, 'fill-opacity=".8"') + rect(206, 11, 20, 4, 2, acc, 'fill-opacity=".8"')
        if kind == 1: s += rect(26, 34, 92, 62, 6, win, f'stroke="{acc}" stroke-opacity=".7"')
        if kind == 1: s += ''.join(rect(35, 46 + 11 * i, (44, 66, 54, 32)[i], 4, 2, acc if i == 0 else ink, 'fill-opacity=".75"') for i in range(4))
        s += rect(74, 130, 92, 14, 7, win, f'stroke="{acc}" stroke-opacity=".6"') + ''.join(rect(83 + 15.5 * i, 133, 8, 8, 2.5, acc if i == 1 else ink, 'fill-opacity=".85"') for i in range(5))
        return s
    b = at(14, 34, .9, desk(0, *looks[0])) + at(330, 34, .9, desk(2, *looks[2])) + at(146, 48, 1.12, desk(1, *looks[1]))
    for i, col in enumerate((looks[0][1], '#22A06B', looks[1][1], '#D9622B', looks[2][1])):      # accent colours to pick from
        b += f'<circle cx="{208 + 36 * i}" cy="246" r="10" fill="{col}"/>'
    return b + f'<circle cx="280" cy="246" r="15" fill="none" stroke="{c["ink"]}" stroke-width="2"/>'


def dictation(c, mode):
    b = f'<circle cx="112" cy="118" r="74" fill="{c["gold"]}" fill-opacity=".07"/><circle cx="112" cy="118" r="58" fill="{c["gold"]}" fill-opacity=".10"/>'
    b += at(112 - 27 * 1.62, 118 - 27 * 1.62, 1.62, ring(c) + mic(c))
    for i, h in enumerate((12, 30, 52, 24, 64, 40, 18, 46, 26, 10)):                             # speech …
        b += line(f'M{198 + 8 * i} {118 - h / 2:g}v{h}', c['gold'], 3.6, f'stroke-opacity="{1 - i * .055:.2f}"')
    b += window(c, 300, 44, 234, 150)                                                            # … becomes text
    for y, ws in ((78, (38, 60, 30, 44)), (100, (54, 26, 66)), (122, (30, 48, 40, 52)), (144, (44, 36))):
        x = 318
        for w in ws: b += rect(x, y, w, 7, 3.5, c['ink'], 'fill-opacity=".82"'); x += w + 8
    b += line('M409 138v19', c['gold'], 2.6)
    for x, w, t in ((55, 62, 'Meta'), (135, 34, 'A')):                                           # the keys
        b += rect(x, 224, w, 34, 7, c['line']) + rect(x, 221, w, 32, 7, c['card'], f'stroke="{c["line"]}"') + text(t, x + w / 2, 237, 15, c['ink'])
    return b + line('M126 232v10M121 237h10', c['dim'], 2.2)


def lock(c, x, y, s):
    return at(x, y, s, f'<circle r="15" fill="{c["bg"]}"/><circle r="12.5" fill="{c["gold"]}"/>' + line('M-3.6 -1.5v-2.4a3.6 3.6 0 0 1 7.2 0v2.4', c['on'], 1.9)
              + rect(-5.6, -1.5, 11.2, 8, 2, c['on']))


def immutable(c, mode):      # the system: shielded and locked – your files: open, with a copy on a backup drive
    b = f'<circle cx="142" cy="138" r="122" fill="{c["gold"]}" fill-opacity=".07"/>'
    b += f'<path d="M142 34C170 54 200 61 224 61V136C224 188 188 222 142 242C96 222 60 188 60 136V61C84 61 114 54 142 34Z" fill="{c["win"]}" stroke="{c["gold"]}" stroke-width="4" stroke-linejoin="round"/>'
    b += at(142 - 50 * 1.22, 62, 1.22, door(c)) + lock(c, 204, 204, 1.55)
    b += line('M282 46V234', c['line'], 2, 'stroke-dasharray="2 9"')
    b += f'<path d="M318 92a8 8 0 0 1 8-8h28l11 12h43a8 8 0 0 1 8 8v66a8 8 0 0 1-8 8H326a8 8 0 0 1-8-8Z" fill="{c["card"]}" stroke="{c["dim"]}" stroke-width="2.2"/>'
    for i, col in enumerate((TILES[0], TILES[2], TILES[3])):                                    # letters, pictures, music
        b += rect(329 + 27 * i, 62 + (i % 2) * 6, 22, 52, 4, c['win'], f'stroke="{c["line"]}"') + rect(333 + 27 * i, 67 + (i % 2) * 6, 14, 10, 2, col)
    b += f'<path d="M318 112H416V170a8 8 0 0 1-8 8H326a8 8 0 0 1-8-8Z" fill="{c["card"]}" stroke="{c["dim"]}" stroke-width="2.2" stroke-linejoin="round"/>'
    b += line('M426 136H452M444 127l9 9-9 9', c['gold'], 4)
    b += rect(466, 84, 66, 94, 10, c['win'], f'stroke="{c["gold"]}" stroke-width="2.6"') + line('M480 162H500', c['dim'], 3)
    b += f'<circle cx="517" cy="162" r="3.6" fill="{c["gold"]}"/>'
    for i, col in enumerate((TILES[0], TILES[2], TILES[3])): b += rect(480, 98 + 17 * i, 9, 9, 2.5, col) + rect(495, 100.5 + 17 * i, (24, 18, 22)[i], 4, 2, c['ink'], 'fill-opacity=".8"')
    return b + line('M349 214H501', c['line'], 2) + tick(425, 214, c)


def cube(x, y, s, col, c):   # a container
    return (f'<path d="M{x} {y - s * .5:g}l{s * .5:g} {s * .25:g}v{s * .52:g}l{-s * .5:g} {s * .25:g}l{-s * .5:g} {-s * .25:g}v{-s * .52:g}Z" fill="{col}" fill-opacity=".92"/>'
            + line(f'M{x - s * .5:g} {y - s * .25:g}l{s * .5:g} {s * .25:g}l{s * .5:g} {-s * .25:g}M{x} {y:g}v{s * .5:g}', '#FFFFFF', 1.8, 'stroke-opacity=".75"'))


def software(c, mode):       # four sources flow into the one app menu
    b = ''
    icons = (lambda x, y: at(x - 50 * .32, y - 17, .32, door(c)),                                              # PTLA
             lambda x, y: cube(x, y, 27, '#6366F1', c),                                                        # Flatpak: a sealed box
             lambda x, y: rect(x - 11, y - 13, 22, 26, 4, '#14B8A6') + line(f'M{x} {y - 6}v11m-4.5-4.5l4.5 4.5 4.5-4.5', '#FFFFFF', 2.2),   # AppImage: one file
             lambda x, y: rect(x - 14, y - 11, 28, 22, 4, '#F59E0B') + line(f'M{x - 8} {y - 4}l5 4-5 4M{x + 1} {y + 5}h6', '#FFFFFF', 2.2))   # terminal
    for i, icon in enumerate(icons):
        y = 46 + 63 * i
        b += line(f'M126 {y}C210 {y} 214 140 300 140', c['gold'], 2.4, f'stroke-opacity="{.95 - .16 * i:.2f}"')
        b += rect(58, y - 25, 68, 50, 12, c['win'], f'stroke="{c["gold"] if i == 0 else c["line"]}" stroke-width="{2 if i == 0 else 1.2}"') + icon(92, y)
    b += line('M294 132l9 8-9 8', c['gold'], 3)
    b += window(c, 318, 28, 208, 224) + rect(334, 50, 176, 16, 8, c['card'], f'stroke="{c["line"]}"') + f'<circle cx="345" cy="58" r="3.4" fill="none" stroke="{c["dim"]}" stroke-width="1.6"/>'
    cols = TILES + ['#38BDF8', '#EF4444', '#A3A3A3', '#D9622B', '#0EA5A5', '#C084FC']
    for i in range(12):
        x, y = 337 + 45 * (i % 4), 80 + 56 * (i // 4)
        b += tile(x, y, 32, cols[i]) + rect(x + 4, y + 38, 24, 4, 2, c['dim'], 'fill-opacity=".8"')
    return b


def dx(c, mode):             # code, containers, a virtual machine, games
    b = window(c, 28, 34, 236, 158)
    code = ((0, (34, 52)), (1, (26, 60, 30)), (1, (44, 24)), (2, (58, 38)), (2, (30, 46, 22)), (1, (20,)), (0, (40, 28)))
    pal = (c['gold'], '#14B8A6', c['ink'], '#8B5CF6')
    for i, (ind, ws) in enumerate(code):
        x, y = 62 + 14 * ind, 62 + 17 * i
        b += rect(41, y, 9, 5, 2.5, c['dim'], 'fill-opacity=".5"')
        for j, w in enumerate(ws): b += rect(x, y, w, 5.5, 2.75, pal[(i + j) % 4], 'fill-opacity=".9"'); x += w + 7
    b += ''.join(cube(x, y, 46, col, c) for x, y, col in ((336, 84, '#6366F1'), (311, 122, '#14B8A6'), (361, 122, c['gold'])))      # containers
    b += rect(416, 48, 116, 82, 8, c['win'], f'stroke="{c["line"]}"') + rect(427, 59, 94, 54, 5, c['card'], f'stroke="{c["gold"]}" stroke-opacity=".7"')     # a computer in the computer
    b += at(474 - 50 * .4, 66, .4, door(c)) + line('M456 146h36M474 130v16', c['line'], 4)
    b += (f'<path d="M352 184H464C490 184 502 206 506 232C509 252 488 260 474 246L460 232H356L342 246C328 260 307 252 310 232C314 206 326 184 352 184Z" '
          f'fill="{c["card"]}" stroke="{c["gold"]}" stroke-width="2.6" stroke-linejoin="round"/>')                                                             # a gamepad
    b += line('M352 200v20M342 210h20', c['ink'], 5) + ''.join(f'<circle cx="{x}" cy="{y}" r="4.6" fill="{f}"/>' for x, y, f in ((462, 200, TILES[0]), (462, 220, TILES[3]), (452, 210, TILES[2]), (472, 210, TILES[5])))
    b += line('M400 206h16', c['dim'], 3.4)
    b += rect(28, 208, 236, 40, 9, c['win'], f'stroke="{c["line"]}"') + line('M44 221l7 7-7 7', c['gold'], 3) + rect(60, 225, 74, 6, 3, c['ink'], 'fill-opacity=".85"') + rect(141, 225, 42, 6, 3, c['dim'], 'fill-opacity=".8"') + rect(190, 220, 8, 16, 1.5, c['gold'])
    return b



def guitar(c, electric):     # PLUG's guitars, from Linux-Apps app-plug/tools/plug-mark-paths.json (coloured as in its plug-mark.py)
    P = json.loads((APPS / 'app-plug/tools/plug-mark-paths.json').read_text())
    f = lambda k, col: f'<path d="{P[k]}" fill="{col}"/>'
    b = f('head', c['ink']) + line(P['tunerLines'], c['ink'], .48) + f('tunerBtns', c['ink']) + f('posts', c['bg']) + f('nut', c['gold'])
    if electric:
        return (b + f('body', c['gold']) + f('neck', c['ink']) + f('pickups', c['on']) + f('covers', c['card'] if c['on'] == '#FFFFFF' else c['ink'])
                + f('bridge', c['on']) + f('knobs', c['on']) + f('jackPlate', c['on']) + f('plugPlugged', c['ink']))
    return b + f('acBody', c['gold']) + f('neck', c['ink']) + f('acHole', c['on']) + line(P['acBridge'], c['on'], 1.23)


def note(x, y, s, col, o=1):
    return at(x, y, s, f'<g opacity="{o}"><ellipse cx="0" cy="0" rx="5" ry="3.8" transform="rotate(-18)" fill="{col}"/>' + line('M4.6 -1V-19C6 -14 12 -14 11 -7', col, 2.2) + '</g>')


def plug_page(c, mode):      # plugged: the electric guitar on its amplifier, online – unplugged: the acoustic one, and the music still plays
    b = '<defs><radialGradient id="u" cx=".5" cy=".5" r=".5">' + ''.join(
        f'<stop offset="{o}" stop-color="{c["gold"]}" stop-opacity="{a}"/>' for o, a in ((0, .34), (.55, .12), (1, 0))) + '</radialGradient></defs>'
    b += line('M285 34V246', c['line'], 2, 'stroke-dasharray="2 9"')
    # left: guitar, cable, amplifier, and out into the net
    b += line('M78 224C84 262 150 262 172 246C190 232 186 214 206 214', c['ink'], 5)
    b += at(-38, -20, 5.1, guitar(c, True))
    b += rect(196, 150, 72, 86, 9, c['win'], f'stroke="{c["gold"]}" stroke-width="2.4"') + rect(204, 158, 56, 12, 4, c['card'])
    b += ''.join(f'<circle cx="{211 + 10 * i}" cy="164" r="2.6" fill="{c["gold"] if i == 0 else c["dim"]}"/>' for i in range(4))
    b += f'<circle cx="238" cy="204" r="22" fill="{c["card"]}" stroke="{c["line"]}" stroke-width="2"/><circle cx="238" cy="204" r="8" fill="{c["dim"]}"/>'
    b += rect(200, 208, 12, 12, 3, c['ink'])
    b += line('M232 138V108M224 116l8-8 8 8', c['gold'], 3.4)
    b += f'<circle cx="232" cy="72" r="23" fill="{c["win"]}" stroke="{c["gold"]}" stroke-width="2.8"/><ellipse cx="232" cy="72" rx="10" ry="23" fill="none" stroke="{c["gold"]}" stroke-width="2"/>'
    b += line('M209 72H255M213 60H251M213 84H251', c['gold'], 2)
    # right: a spotlight, the acoustic guitar, notes, the cable left on the floor
    b += '<ellipse cx="412" cy="138" rx="124" ry="132" fill="url(#u)"/>' + f'<ellipse cx="404" cy="234" rx="92" ry="11" fill="{c["gold"]}" fill-opacity=".16"/>'
    b += at(270, -12, 5.35, guitar(c, False).replace('fill="none"', 'fill="none"'))
    b += note(356, 84, 1.5, c['ink']) + note(326, 128, 1.15, c['ink'], .6) + note(498, 146, 1.35, c['ink'], .85) + note(524, 100, 1.0, c['ink'], .5)
    b += line('M540 226C520 212 500 226 508 238C516 250 486 254 474 244', c['dim'], 4)
    return b + at(474, 244, 1, f'<g transform="rotate(200)"><rect x="-1" y="-5.5" width="15" height="11" rx="3" fill="{c["dim"]}"/><rect x="14" y="-2" width="12" height="4" rx="2" fill="{c["dim"]}"/></g>')


PAGES = {'software': software, 'dx': dx, 'avola': avola, 'immutable': immutable, 'ptla': ptla_page, 'slide': slide_page, 'pulse': pulse_page, 'look': look_page, 'dictation': dictation, 'plug': plug_page}
OUT.mkdir(parents=True, exist_ok=True)
for name, draw in PAGES.items():
    for mode, c in PAL.items():
        # a quiet card behind it, so the picture sits well on any theme's window colour
        body = rect(.5, .5, 559, 279, 14, c['bg'], f'stroke="{c["line"]}" stroke-opacity=".6"') + draw(c, mode)
        # PLUG's page goes into an image only together with PLUG (tools/welcome-plug.sh)
        folder = OUT.parent / 'plug/images' if name == 'plug' else OUT
        folder.mkdir(parents=True, exist_ok=True)
        (folder / f'{name}-{mode}.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 560 280" width="560" height="280">{body}</svg>\n')
print(f'wrote {2 * len(PAGES)} pictures to {OUT}')
