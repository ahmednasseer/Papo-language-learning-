"""Papo backgrounds (390x844) and empty-seat images (120x120) as SVG."""
import math, os, random, sys

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
W, H = 390, 844
FONT = "font-family=\"Rubik, 'Segoe UI', Arial, sans-serif\""


def svg(body, defs='', w=W, h=H):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" preserveAspectRatio="xMidYMid slice">'
            f'<defs>{defs}</defs>{body}</svg>')


def lin(id_, stops, x2='0', y2='1'):
    s = ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
    return f'<linearGradient id="{id_}" x1="0" y1="0" x2="{x2}" y2="{y2}">{s}</linearGradient>'


def rad(id_, c, op=1):
    return f'<radialGradient id="{id_}"><stop offset="0" stop-color="{c}" stop-opacity="{op}"/><stop offset="1" stop-color="{c}" stop-opacity="0"/></radialGradient>'


def glow(id_, x, y, r):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#{id_})"/>'


def stars(rng, n, color, y0=0, y1=H, op=(.35, .9)):
    out = []
    for _ in range(n):
        x, y, s = rng.uniform(8, W - 8), rng.uniform(y0, y1), rng.uniform(.8, 2.4)
        out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{s:.1f}" fill="{color}" opacity="{rng.uniform(*op):.2f}"/>')
    return ''.join(out)


def sparkle(x, y, s, color, op=.9):
    return (f'<path d="M{x} {y-s}L{x+s*.25} {y-s*.25}L{x+s} {y}L{x+s*.25} {y+s*.25}L{x} {y+s}L{x-s*.25} {y+s*.25}L{x-s} {y}L{x-s*.25} {y-s*.25}z" '
            f'fill="{color}" opacity="{op}"/>')


def letters(rng, chars, color, op, n=14, size=(28, 64), y0=0, y1=H):
    out = []
    for i in range(n):
        ch = chars[i % len(chars)]
        x, y, s, r = rng.uniform(10, W - 30), rng.uniform(y0, y1), rng.uniform(*size), rng.uniform(-24, 24)
        out.append(f'<text x="{x:.0f}" y="{y:.0f}" font-size="{s:.0f}" font-weight="800" {FONT} fill="{color}" opacity="{op}" transform="rotate({r:.0f} {x:.0f} {y:.0f})">{ch}</text>')
    return ''.join(out)


def bubble(x, y, w, text, fill, ink, op=1, flip=False):
    h = 34
    tail = f'M{x+w-24} {y+h}l10 12l2-12z' if not flip else f'M{x+14} {y+h}l-6 12l14-12z'
    return (f'<g opacity="{op}"><rect x="{x}" y="{y}" width="{w}" height="{h}" rx="17" fill="{fill}"/><path d="{tail}" fill="{fill}"/>'
            f'<text x="{x+w/2}" y="{y+22}" text-anchor="middle" font-size="15" font-weight="700" {FONT} fill="{ink}">{text}</text></g>')


def skyline(y, color, op=1):
    # Berlin: TV tower, Brandenburg gate, blocks
    p = [f'M0 {H}V{y+60}h30v-30h26v20h22v-44h18v54h20']
    p.append(f'v-70h4v-40h3v-60h4v60h3v40h4v70')  # TV tower stem
    p.append(f'h18v-24h30v24h16v-56h-6v-8h70v8h-6v56h16v-34h28v34h22v-48h24v48h36V{H}z')
    tower = f'<circle cx="{126+7:.0f}" cy="{y-34}" r="11" fill="{color}"/>'
    gate = ''.join(f'<rect x="{205+i*13}" y="{y+20}" width="5" height="40" fill="#000" opacity=".25"/>' for i in range(5))
    return f'<g opacity="{op}"><path d="{"".join(p)}" fill="{color}"/>{tower}{gate}</g>'


def hills(y, c1, c2):
    return (f'<path d="M0 {y+40}C80 {y-10} 160 {y+10} 220 {y+30}S340 {y-20} 390 {y+10}V{H}H0z" fill="{c1}"/>'
            f'<path d="M0 {y+110}C90 {y+60} 200 {y+120} 260 {y+90}S360 {y+70} 390 {y+100}V{H}H0z" fill="{c2}"/>')


def shelves(color, op):
    out = []
    rng = random.Random(7)
    for row in range(5):
        y = 150 + row * 130
        out.append(f'<rect x="0" y="{y}" width="{W}" height="8" fill="{color}" opacity="{op*1.4:.2f}"/>')
        x = 6
        while x < W - 10:
            bw, bh = rng.uniform(10, 22), rng.uniform(60, 100)
            col = rng.choice(['#4B3FD8', '#F28C28', '#0F9D74', '#1D4ED8', '#F5B83D', '#C2410C'])
            out.append(f'<rect x="{x:.0f}" y="{y-bh:.0f}" width="{bw:.0f}" height="{bh:.0f}" rx="2" fill="{col}" opacity="{op}"/>')
            x += bw + rng.uniform(1, 4)
    return ''.join(out)


def cups(rng, n, color, op):
    out = []
    for _ in range(n):
        x, y, s = rng.uniform(20, W - 50), rng.uniform(60, H - 60), rng.uniform(.8, 1.5)
        out.append(f'<g transform="translate({x:.0f} {y:.0f}) scale({s:.2f})" opacity="{op}" fill="none" stroke="{color}" stroke-width="3" stroke-linecap="round">'
                   '<path d="M0 0h30v16a14 14 0 0 1-28 0z"/><path d="M30 4h5a6 6 0 0 1 0 12h-5"/><path d="M8-8c-3-4 3-6 0-10M18-8c-3-4 3-6 0-10"/></g>')
    return ''.join(out)


def trees(y, color, op):
    out = []
    for i, x in enumerate([20, 70, 130, 250, 310, 360]):
        s = 1 + (i % 3) * .25
        out.append(f'<g transform="translate({x} {y}) scale({s})" opacity="{op}"><rect x="-4" y="0" width="8" height="40" fill="#3B2A1A"/>'
                   f'<circle cx="0" cy="-10" r="26" fill="{color}"/><circle cx="-14" cy="6" r="18" fill="{color}"/><circle cx="14" cy="6" r="18" fill="{color}"/></g>')
    return ''.join(out)


def hearts(rng, n, color, op):
    out = []
    for _ in range(n):
        x, y, s = rng.uniform(10, W - 10), rng.uniform(40, H - 40), rng.uniform(6, 16)
        out.append(f'<path d="M{x:.0f} {y+s*.9:.0f}C{x-s*1.1:.0f} {y+s*.2:.0f} {x-s:.0f} {y-s*.7:.0f} {x-s*.45:.0f} {y-s*.7:.0f}C{x-s*.15:.0f} {y-s*.7:.0f} {x:.0f} {y-s*.4:.0f} {x:.0f} {y-s*.25:.0f}'
                   f'C{x:.0f} {y-s*.4:.0f} {x+s*.15:.0f} {y-s*.7:.0f} {x+s*.45:.0f} {y-s*.7:.0f}C{x+s:.0f} {y-s*.7:.0f} {x+s*1.1:.0f} {y+s*.2:.0f} {x:.0f} {y+s*.9:.0f}z" fill="{color}" opacity="{op}"/>')
    return ''.join(out)


def planet(x, y, r, c1, c2, ring):
    return (f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c1}"/><circle cx="{x-r*.3}" cy="{y-r*.3}" r="{r*.55}" fill="{c2}" opacity=".5"/>'
            f'<ellipse cx="{x}" cy="{y}" rx="{r*1.7}" ry="{r*.42}" fill="none" stroke="{ring}" stroke-width="4" opacity=".8" transform="rotate(-18 {x} {y})"/>')


def lamp_cones():
    return ('<path d="M60 0L-40 844H200z" fill="#FFF3C4" opacity=".07"/><path d="M330 0L190 844H430z" fill="#C9C2EE" opacity=".07"/>'
            '<path d="M195 0L140 844H250z" fill="#FFFFFF" opacity=".05"/>')


def diamonds(color, op):
    out = []
    for r in range(0, 18):
        for c in range(0, 8):
            x, y = c * 56 + (28 if r % 2 else 0), r * 52
            out.append(f'<path d="M{x} {y-14}l14 14-14 14-14-14z" fill="none" stroke="{color}" stroke-width="1.2" opacity="{op}"/>')
    return ''.join(out)


def grid_floor(color):
    out = [f'<path d="M0 {560+i*i*7}H{W}" stroke="{color}" stroke-width="1" opacity="{.15+i*.05:.2f}"/>' for i in range(1, 11)]
    out += [f'<path d="M195 520L{x} {H}" stroke="{color}" stroke-width="1" opacity=".25"/>' for x in range(-400, 800, 70)]
    return ''.join(out)


def chalkboard():
    words = [('der Tisch', 40, 120), ('die Lampe', 220, 170), ('das Buch', 70, 260), ('Hallo!', 250, 320), ('ich bin', 40, 420), ('du bist', 230, 470), ('Danke', 120, 600), ('ä ö ü ß', 220, 690)]
    out = ''.join(f'<text x="{x}" y="{y}" font-size="22" {FONT} font-weight="600" fill="#F4F1E6" opacity=".22" transform="rotate(-4 {x} {y})">{w}</text>' for w, x, y in words)
    return out + '<path d="M30 540q60-20 120 0t120 0" stroke="#F4F1E6" stroke-width="2" fill="none" opacity=".18"/>'


def make_bgs():
    B = {}
    r = random.Random
    # 1 Papo night (default chat)
    rng = r(1)
    B['papo_night'] = svg(
        '<rect width="390" height="844" fill="url(#g)"/>' + glow('a', 320, 120, 220) + glow('b', 40, 520, 240) + glow('c', 300, 760, 200)
        + letters(rng, 'äöüßÄÖÜ', '#FFFFFF', .06, 12) + stars(rng, 40, '#FFFFFF', 0, 520, (.2, .6)),
        lin('g', [(0, '#2A2270'), (.55, '#1B1538'), (1, '#120F1C')]) + rad('a', '#6C5CE7', .55) + rad('b', '#F28C28', .22) + rad('c', '#4B3FD8', .45))
    # 2 chalkboard class
    rng = r(2)
    B['chalk_class'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + glow('a', 195, 200, 300) + chalkboard()
                           + '<rect x="0" y="0" width="390" height="14" fill="#6B4A2B" opacity=".8"/>',
                           lin('g', [(0, '#1F3B34'), (1, '#0F1F1B')]) + rad('a', '#3E6B5F', .5))
    # 3 Berlin night
    rng = r(3)
    B['berlin_night'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + glow('a', 300, 470, 260) + stars(rng, 50, '#FFFFFF', 0, 430)
                            + sparkle(80, 90, 6, '#FFE3B3') + skyline(500, '#140F2A', 1) + '<rect y="560" width="390" height="284" fill="#140F2A"/>',
                            lin('g', [(0, '#1B1538'), (.6, '#4B3FD8'), (.8, '#E8590C'), (1, '#140F2A')]) + rad('a', '#F28C28', .45))
    # 4 café
    rng = r(4)
    B['cafe_warm'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + glow('a', 100, 150, 240) + cups(rng, 9, '#FFE3B3', .16)
                         + bubble(30, 640, 130, 'Einen Kaffee!', '#FFFFFF', '#8A4508', .14) + bubble(220, 720, 110, 'Bitte', '#FFFFFF', '#8A4508', .12, True),
                         lin('g', [(0, '#6B3410'), (.5, '#3D1E0C'), (1, '#1E1208')]) + rad('a', '#F5B83D', .35))
    # 5 park
    rng = r(5)
    B['park_green'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + glow('a', 300, 120, 220) + stars(rng, 30, '#D9F99D', 0, 500, (.2, .6))
                          + hills(560, '#0F4A38', '#0A2E24') + trees(600, '#13694F', .9),
                          lin('g', [(0, '#0B3B4A'), (.6, '#0E5A48'), (1, '#062018')]) + rad('a', '#6EE7B7', .3))
    # 6 library
    B['library_blue'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + shelves('#C9D7FF', .12) + glow('a', 195, 300, 260),
                            lin('g', [(0, '#13254F'), (1, '#0A1430')]) + rad('a', '#1D4ED8', .35))
    # 7 friends (peach)
    rng = r(7)
    B['friends_peach'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + glow('a', 320, 160, 220) + glow('b', 60, 600, 240)
                             + bubble(24, 120, 110, 'Hallo!', '#FFFFFF', '#B4380B', .16) + bubble(230, 260, 130, 'Wie geht\'s?', '#FFFFFF', '#3A30B0', .14, True)
                             + bubble(40, 520, 120, 'Super!', '#FFFFFF', '#0F7B5F', .14) + bubble(220, 650, 120, 'Tschüss', '#FFFFFF', '#B4380B', .12, True),
                             lin('g', [(0, '#8A3A2B'), (.5, '#5A2448'), (1, '#24112A')]) + rad('a', '#FDBA74', .45) + rad('b', '#8B80F0', .35))
    # 8 evening lamp
    rng = r(8)
    B['evening_lamp'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + '<path d="M330 0v90" stroke="#C9C2EE" stroke-width="2" opacity=".5"/>'
                            + '<path d="M310 90h40l14 30h-68z" fill="#F5B83D" opacity=".9"/>' + '<path d="M296 120L120 844H520V120z" fill="url(#a)"/>'
                            + letters(rng, ['der', 'die', 'das'], '#FFFFFF', .05, 9, (26, 44)),
                            lin('g', [(0, '#221B52'), (1, '#120F1C')]) + lin('a', [(0, '#F5B83D'), (1, '#F5B83D00')]).replace('stop-color="#F5B83D"', 'stop-color="#F5B83D" stop-opacity=".22"', 1))
    # 9 Rhine sunset
    rng = r(9)
    B['rhine_sunset'] = svg('<rect width="390" height="844" fill="url(#g)"/><circle cx="195" cy="470" r="70" fill="#FFD98A" opacity=".9"/>'
                            + hills(470, '#5A2448', '#2A1640') + '<path d="M0 640q195-30 390 0V844H0z" fill="#1B1538"/>'
                            + '<path d="M60 690h270" stroke="#F5B83D" stroke-width="3" opacity=".35"/><path d="M110 720h170" stroke="#F5B83D" stroke-width="3" opacity=".25"/>',
                            lin('g', [(0, '#352A8C'), (.45, '#E8590C'), (.62, '#F5B83D'), (1, '#1B1538')]))
    # 10 der/die/das violet
    rng = r(10)
    dots = ''.join(f'<circle cx="{rng.uniform(0,W):.0f}" cy="{rng.uniform(0,H):.0f}" r="{rng.uniform(20,60):.0f}" fill="{c}" opacity=".12"/>'
                   for c in ['#1D4ED8', '#E8590C', '#0F9D74'] * 6)
    B['ddd_violet'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + dots
                          + '<text x="30" y="700" font-size="56" font-weight="800" ' + FONT + ' fill="#DBE7FF" opacity=".1">der</text>'
                          + '<text x="150" y="760" font-size="56" font-weight="800" ' + FONT + ' fill="#FFE4D6" opacity=".1">die</text>'
                          + '<text x="260" y="700" font-size="56" font-weight="800" ' + FONT + ' fill="#D5F2E8" opacity=".1">das</text>',
                          lin('g', [(0, '#3A30B0'), (1, '#160F33')]))
    # 11 Ramadan night
    rng = r(11)
    B['ramadan_night'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + stars(rng, 60, '#FFE58A', 0, 600)
                             + '<path d="M300 70a40 40 0 1 0 30 66a32 32 0 1 1-30-66z" fill="#F5B83D"/>' + diamonds('#F5B83D', .06),
                             lin('g', [(0, '#13234F'), (1, '#0B1028')]))
    # 12 stage
    B['papo_stage'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + lamp_cones()
                          + '<ellipse cx="195" cy="760" rx="220" ry="60" fill="#4B3FD8" opacity=".25"/>',
                          lin('g', [(0, '#1E1B2E'), (1, '#0C0A14')]))
    # 13 hearts (friends)
    rng = r(13)
    B['hearts_rose'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + glow('a', 195, 300, 280) + hearts(rng, 22, '#FDBA74', .2),
                           lin('g', [(0, '#5A1E3A'), (1, '#1F0F1E')]) + rad('a', '#E8590C', .3))
    # 14 letter grid
    rng = r(14)
    B['letter_grid'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + grid_floor('#8B80F0') + letters(rng, 'ABCDEFGHÄÖÜß', '#8B80F0', .12, 18, (22, 40), 0, 520),
                           lin('g', [(0, '#120F1C'), (1, '#221B52')]))
    # 15 planets
    rng = r(15)
    B['planets'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + stars(rng, 70, '#FFFFFF') + planet(320, 140, 34, '#F28C28', '#FFD98A', '#FDE68A')
                       + planet(70, 620, 22, '#4B3FD8', '#8B80F0', '#C9C2EE') + sparkle(200, 380, 8, '#FFFFFF', .7),
                       lin('g', [(0, '#160F33'), (1, '#0B0A1A')]))
    # 16 royal (gold pattern)
    B['gold_pattern'] = svg('<rect width="390" height="844" fill="url(#g)"/>' + diamonds('#F5B83D', .12) + glow('a', 195, 280, 260),
                            lin('g', [(0, '#2A1A08'), (1, '#120B04')]) + rad('a', '#F5B83D', .25))
    for k, v in B.items():
        open(os.path.join(OUT, 'bg-' + k + '.svg'), 'w', encoding='utf-8').write(v)
    return list(B)


def seat_svg(ring, fill, deco='', plus='#FFFFFF', shape=None):
    base = shape or f'<circle cx="60" cy="60" r="46" fill="{fill}"/><circle cx="60" cy="60" r="46" fill="none" stroke="url(#r)" stroke-width="5"/>'
    body = (base + '<circle cx="48" cy="44" r="16" fill="#FFFFFF" opacity=".12"/>'
            + f'<path d="M60 44v32M44 60h32" stroke="{plus}" stroke-width="7" stroke-linecap="round"/>' + deco)
    return svg(body, lin('r', [(0, ring[0]), (1, ring[1])], '1', '1'), 120, 120)


def make_seats():
    S = {
        'classic': seat_svg(('#B9B0F5', '#4B3FD8'), 'rgba(75,63,216,.35)'),
        'party': seat_svg(('#FDBA74', '#E8590C'), 'rgba(232,89,12,.28)', '<circle cx="18" cy="22" r="5" fill="#F5B83D"/><rect x="96" y="16" width="8" height="8" fill="#8B80F0" transform="rotate(20 100 20)"/><circle cx="104" cy="96" r="4" fill="#34D399"/>'),
        'bday': seat_svg(('#FFE58A', '#F5B83D'), 'rgba(245,184,61,.25)', '<rect x="54" y="8" width="12" height="10" rx="3" fill="#FDBA74"/><path d="M60 0c4 3 2 6 0 7-2-1-4-4 0-7z" fill="#F5B83D"/>'),
        'cp': seat_svg(('#FDBA74', '#8B80F0'), 'rgba(139,128,240,.3)', '<rect x="78" y="4" width="36" height="22" rx="11" fill="#FFFFFF"/><path d="M88 26l-4 8 10-8z" fill="#FFFFFF"/><text x="96" y="20" text-anchor="middle" font-size="12" font-weight="800" ' + FONT + ' fill="#4B3FD8">Hi</text>'),
        'ramadan': seat_svg(('#FFE58A', '#1D4ED8'), 'rgba(29,78,216,.35)', '<path d="M100 6a12 12 0 1 0 10 20a10 10 0 1 1-10-20z" fill="#F5B83D"/>'),
        'royal': seat_svg(('#FFE58A', '#B8860B'), 'rgba(245,184,61,.22)', '<path d="M42 16l6-14 7 9 5-11 5 11 7-9 6 14z" fill="#F5B83D" stroke="#7A4F00" stroke-width="1.5"/>'),
        'crystal': seat_svg(('#BDEBFF', '#1D4ED8'), 'rgba(29,78,216,.28)', '<path d="M100 4l10 10-10 18-10-18z" fill="#BDEBFF" opacity=".9"/>'),
        'galaxy': seat_svg(('#C9C2EE', '#352A8C'), 'rgba(53,42,140,.45)', '<path d="M18 14l2 5 5 2-5 2-2 5-2-5-5-2 5-2z" fill="#FFFFFF"/><path d="M100 96l1.5 3.5 3.5 1.5-3.5 1.5-1.5 3.5-1.5-3.5-3.5-1.5 3.5-1.5z" fill="#FFFFFF"/>'),
        'heart': seat_svg(('#FDBA74', '#E8590C'), 'rgba(232,89,12,.3)', shape='<path d="M60 108C24 84 8 66 8 44 8 28 20 16 36 16c10 0 18 6 24 14 6-8 14-14 24-14 16 0 28 12 28 28 0 22-16 40-52 64z" fill="rgba(232,89,12,.3)" stroke="url(#r)" stroke-width="5"/>'),
        'planet': seat_svg(('#FDBA74', '#4B3FD8'), 'rgba(75,63,216,.3)', '<ellipse cx="60" cy="60" rx="58" ry="14" fill="none" stroke="#FDBA74" stroke-width="3" opacity=".7" transform="rotate(-18 60 60)"/>'),
        'stage': seat_svg(('#FFFFFF', '#8B80F0'), 'rgba(30,27,46,.55)', '<rect x="92" y="4" width="14" height="22" rx="7" fill="#FFFFFF"/><path d="M88 20a11 11 0 0 0 22 0M99 31v6" stroke="#FFFFFF" stroke-width="2.5" fill="none"/>'),
        'star': seat_svg(('#FFE58A', '#F28C28'), 'rgba(242,140,40,.3)', shape='<path d="M60 6l15 32 35 4-26 24 7 34-31-17-31 17 7-34-26-24 35-4z" fill="rgba(242,140,40,.3)" stroke="url(#r)" stroke-width="5" stroke-linejoin="round"/>'),
    }
    for k, v in S.items():
        open(os.path.join(OUT, 'seat-' + k + '.svg'), 'w', encoding='utf-8').write(v)
    return list(S)


print(make_bgs())
print(make_seats())
