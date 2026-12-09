"""Light, playful, educational stage backgrounds for the Papo live room (390x400, SVG).
Motifs stay at the edges and top so the teacher in the middle stays clear."""
import math, os, random, sys

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
W, H = 390, 400
F = 'font-family="Rubik, Segoe UI, Arial, sans-serif"'


def svg(body, defs=''):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" preserveAspectRatio="xMidYMid slice"><defs>{defs}</defs>{body}</svg>'


def lin(i, a, b, x2='0', y2='1'):
    return f'<linearGradient id="{i}" x1="0" y1="0" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'


def bg(a, b):
    return lin('g', a, b), '<rect width="390" height="400" fill="url(#g)"/>'


def floor(color, top=330):
    return f'<path d="M0 {top}Q195 {top-18} 390 {top}V400H0z" fill="{color}"/>'


def chalkboard(x, y, w, h, words):
    s = f'<rect x="{x-6}" y="{y-6}" width="{w+12}" height="{h+12}" rx="10" fill="#C9A27A"/><rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" fill="#2F5D50"/>'
    for i, wd in enumerate(words):
        s += f'<text x="{x+w/2}" y="{y+24+i*22}" text-anchor="middle" font-size="15" font-weight="600" {F} fill="#F4F1E6" opacity=".9">{wd}</text>'
    return s + f'<rect x="{x+w-40}" y="{y+h-6}" width="26" height="5" rx="2" fill="#F4F1E6" opacity=".8"/>'


def plant(x, y, s=1):
    return (f'<g transform="translate({x} {y}) scale({s})"><path d="M-14 0h28l-4 26h-20z" fill="#F28C28"/>'
            '<path d="M0 0C-4-18-18-24-22-34C-8-30 0-20 0 0M0 0C4-20 16-28 24-36C12-28 4-18 0 0M0 0V-40" fill="#34A37A" stroke="#2C8A66" stroke-width="2"/></g>')


def clock(x, y):
    return (f'<circle cx="{x}" cy="{y}" r="18" fill="#fff" stroke="#4B3FD8" stroke-width="4"/>'
            f'<path d="M{x} {y}V{y-10}M{x} {y}h8" stroke="#1E1B2E" stroke-width="3" stroke-linecap="round"/>')


def shelf(x, y, w, rng):
    s = f'<rect x="{x}" y="{y}" width="{w}" height="8" rx="3" fill="#C9A27A"/>'
    cx = x + 4
    cols = ['#8B80F0', '#F28C28', '#34D399', '#60A5FA', '#F5B83D', '#FDBA74', '#4B3FD8']
    while cx < x + w - 12:
        bw, bh = rng.choice([10, 12, 14]), rng.choice([34, 40, 44, 48])
        s += f'<rect x="{cx}" y="{y-bh}" width="{bw}" height="{bh}" rx="2" fill="{rng.choice(cols)}"/>'
        cx += bw + 2
    return s


def bunting(y, cols):
    s = f'<path d="M-10 {y}Q195 {y+36} 400 {y}" fill="none" stroke="#C9C2EE" stroke-width="2"/>'
    for i in range(12):
        x = 6 + i * 34
        yy = y + 36 * (1 - ((x - 195) / 205) ** 2) * .55
        s += f'<path d="M{x} {yy:.0f}h22l-11 18z" fill="{cols[i % len(cols)]}"/>'
    return s


def bubble(x, y, w, txt, fill, ink, flip=False):
    tail = f'M{x+w-22} {y+30}l8 10l2-10z' if not flip else f'M{x+14} {y+30}l-4 10l12-10z'
    return (f'<rect x="{x}" y="{y}" width="{w}" height="30" rx="15" fill="{fill}"/><path d="{tail}" fill="{fill}"/>'
            f'<text x="{x+w/2}" y="{y+20}" text-anchor="middle" font-size="13" font-weight="700" {F} fill="{ink}">{txt}</text>')


def cloud(x, y, s=1, c='#FFFFFF'):
    return f'<g transform="translate({x} {y}) scale({s})" fill="{c}"><circle cx="0" cy="0" r="16"/><circle cx="18" cy="-8" r="20"/><circle cx="38" cy="2" r="14"/><rect x="-10" y="0" width="56" height="14" rx="7"/></g>'


def star(x, y, r, c, op=1):
    pts = ' '.join(f'{x+(r if i%2==0 else r*.45)*math.sin(i*math.pi/5):.1f},{y-(r if i%2==0 else r*.45)*math.cos(i*math.pi/5):.1f}' for i in range(10))
    return f'<polygon points="{pts}" fill="{c}" opacity="{op}"/>'


def heart(x, y, s, c, op=1):
    return (f'<path transform="translate({x} {y}) scale({s})" d="M0 9C-11 2-10-7-4.5-7C-1.5-7 0-4 0-2.5C0-4 1.5-7 4.5-7C10-7 11 2 0 9z" fill="{c}" opacity="{op}"/>')


def balloon(x, y, c):
    return f'<ellipse cx="{x}" cy="{y}" rx="16" ry="20" fill="{c}"/><path d="M{x} {y+20}q-6 20 4 40" stroke="#C9C2EE" stroke-width="1.5" fill="none"/><ellipse cx="{x-5}" cy="{y-7}" rx="4" ry="6" fill="#fff" opacity=".45"/>'


def skyline(y, c):
    return (f'<path d="M0 400V{y+20}h26v-26h22v18h20v-40h16v48h16v-60h4v-30h3v-44h4v44h3v30h4v60h16v-20h28v20h14v-48h-6v-8h66v8h-6v48h14v-30h26v30h20v-42h22v42h34V400z" fill="{c}"/>'
            f'<circle cx="133" cy="{y-106}" r="9" fill="{c}"/>')


def make():
    A = {}
    r = random.Random
    # 1 classroom (default)
    d, b = bg('#F1EEFA', '#FFFBF5')
    A['classroom'] = svg(b + chalkboard(20, 20, 112, 60, ['Hallo! 👋'.replace(' 👋', ''), 'Guten Tag']) + clock(340, 46) + plant(36, 300, .9)
                         + floor('#EADFD2') + '<path d="M0 352h390" stroke="#DCCDBB" stroke-width="2"/>', d)
    # 2 library
    rng = r(2); d, b = bg('#FFF8EC', '#FFFBF5')
    A['library'] = svg(b + shelf(0, 90, 96, rng) + shelf(0, 170, 96, rng) + shelf(294, 90, 96, rng) + shelf(294, 170, 96, rng) + floor('#EADFD2'), d)
    # 3 café
    d, b = bg('#FFE9DA', '#FFF6EE')
    awn = ''.join(f'<path d="M{i*39} 0h39v34a19.5 12 0 0 1-39 0z" fill="{["#F28C28", "#FFFFFF"][i%2]}"/>' for i in range(10))
    A['cafe'] = svg(b + awn + bubble(24, 70, 104, 'Einen Kaffee!', '#FFFFFF', '#8A4508') + bubble(270, 96, 90, 'Bitte!', '#FFFFFF', '#4B3FD8', True)
                    + '<g transform="translate(330 300)"><path d="M0 0h34v20a17 17 0 0 1-34 0z" fill="#FFFFFF" stroke="#8A4508" stroke-width="3"/><path d="M34 5h6a7 7 0 0 1 0 14h-6" fill="none" stroke="#8A4508" stroke-width="3"/><path d="M10-6c-3-5 3-7 0-12M22-6c-3-5 3-7 0-12" stroke="#C9A27A" stroke-width="2.5" fill="none" stroke-linecap="round"/></g>'
                    + floor('#F3D3BC'), d)
    # 4 park
    d, b = bg('#DFF1FF', '#F3FBF4')
    trees = ''.join(f'<g transform="translate({x} 300)"><rect x="-4" y="-6" width="8" height="30" fill="#9A6B45"/><circle cx="0" cy="-22" r="24" fill="#7FD3A8"/><circle cx="-12" cy="-8" r="16" fill="#5FC495"/><circle cx="12" cy="-8" r="16" fill="#5FC495"/></g>' for x in [30, 360])
    A['park'] = svg(b + '<circle cx="330" cy="54" r="26" fill="#FFD98A"/>' + cloud(40, 50, 1) + cloud(220, 80, .8)
                    + '<path d="M0 320C80 290 160 300 220 316S340 290 390 304V400H0z" fill="#BFE8CF"/><path d="M0 352C90 330 210 362 260 346S360 336 390 350V400H0z" fill="#9EDDBA"/>' + trees, d)
    # 5 Berlin
    d, b = bg('#E7E3FA', '#FFF4EA')
    A['berlin'] = svg(b + '<circle cx="80" cy="80" r="30" fill="#FFD98A" opacity=".8"/>' + cloud(240, 60, .9) + skyline(300, '#C9C2EE') + floor('#D8D3F5', 360), d)
    # 6 space (pastel)
    rng = r(6); d, b = bg('#DCD8FA', '#F3F0FF')
    st = ''.join(star(rng.uniform(10, 380), rng.uniform(10, 380), rng.uniform(3, 6), '#FFFFFF', .9) for _ in range(18))
    A['space'] = svg(b + st + '<circle cx="330" cy="70" r="26" fill="#FDBA74"/><ellipse cx="330" cy="70" rx="44" ry="10" fill="none" stroke="#F28C28" stroke-width="3" transform="rotate(-18 330 70)"/>'
                     + '<circle cx="50" cy="330" r="18" fill="#8B80F0"/><circle cx="44" cy="324" r="6" fill="#B9B0F5"/>', d)
    # 7 Ramadan (light)
    rng = r(7); d, b = bg('#E3ECFF', '#FFF8EA')
    lan = ''.join(f'<path d="M{x} 0V{y}" stroke="#C9A27A" stroke-width="1.5"/><path d="M{x-10} {y}h20l5 8v18l-5 8h-20l-5-8v-18z" fill="{c}"/><rect x="{x-6}" y="{y+6}" width="12" height="20" rx="3" fill="#FFF4D6"/>'
                  for x, y, c in [(40, 40, '#F5B83D'), (110, 70, '#F28C28'), (290, 60, '#8B80F0'), (350, 34, '#F5B83D')])
    A['ramadan'] = svg(b + lan + '<path d="M210 40a24 24 0 1 0 18 38a19 19 0 1 1-18-38z" fill="#F5B83D"/>' + ''.join(star(rng.uniform(10, 380), rng.uniform(100, 300), 3, '#F5B83D', .7) for _ in range(10)) + floor('#E7DCC8'), d)
    # 8 evening class (bunting)
    d, b = bg('#F1EEFA', '#FFFBF5')
    A['evening'] = svg(b + bunting(10, ['#4B3FD8', '#F28C28', '#34D399', '#F5B83D', '#8B80F0']) + plant(354, 310, .8) + floor('#E6DFF5'), d)
    # 9 birthday
    d, b = bg('#FFF1E6', '#FFFBF5')
    A['birthday'] = svg(b + balloon(40, 60, '#8B80F0') + balloon(78, 90, '#F28C28') + balloon(320, 70, '#34D399') + balloon(356, 50, '#F5B83D')
                        + bunting(0, ['#FDBA74', '#C9C2EE', '#A7F3D0']) + floor('#F5DCC8'), d)
    # 10 friends (bubbles)
    d, b = bg('#EAF6FF', '#FFF7F0')
    A['friends'] = svg(b + bubble(20, 30, 80, 'Hallo!', '#FFFFFF', '#E8590C') + bubble(280, 50, 96, 'Wie geht’s?', '#FFFFFF', '#4B3FD8', True)
                       + bubble(18, 250, 84, 'Super!', '#FFFFFF', '#0F7B5F') + bubble(290, 280, 86, 'Tschüss', '#FFFFFF', '#E8590C', True), d)
    # 11 der/die/das
    d, b = bg('#F4F2FF', '#FFFBF5')
    A['articles'] = svg(b + '<circle cx="40" cy="60" r="60" fill="#DBE7FF"/><circle cx="360" cy="90" r="56" fill="#FFE4D6"/><circle cx="330" cy="360" r="70" fill="#D5F2E8"/>'
                        + f'<text x="22" y="70" font-size="26" font-weight="800" {F} fill="#1D4ED8">der</text><text x="336" y="98" font-size="26" font-weight="800" {F} fill="#B4380B">die</text><text x="302" y="368" font-size="26" font-weight="800" {F} fill="#0B6B52">das</text>', d)
    # 12 stage (curtains)
    d, b = bg('#FFF8EC', '#FFFBF5')
    A['stage'] = svg(b + '<path d="M0 0h70C60 120 70 260 40 400H0z" fill="#6C5CE7"/><path d="M390 0h-70c10 120 0 260 30 400h40z" fill="#6C5CE7"/>'
                     + '<path d="M0 0h390v26H0z" fill="#4B3FD8"/><path d="M110 26L60 400h270L280 26z" fill="#FFF3C4" opacity=".55"/>' + floor('#EADFD2', 350), d)
    # 13 hearts
    rng = r(13); d, b = bg('#FFEEF2', '#FFF8F3')
    A['hearts'] = svg(b + ''.join(heart(rng.choice([rng.uniform(10, 90), rng.uniform(300, 380)]), rng.uniform(20, 380), rng.uniform(1, 2.2), rng.choice(['#FDBA74', '#F9A8D4', '#C9C2EE']), .9) for _ in range(16)), d)
    # 14 notebook
    d, b = bg('#FFFFFF', '#FFFDF7')
    lines = ''.join(f'<path d="M0 {y}H390" stroke="#DBE7FF" stroke-width="1.5"/>' for y in range(40, 400, 28))
    A['notebook'] = svg(b + lines + '<path d="M44 0V400" stroke="#FDBA74" stroke-width="2"/>'
                        + f'<text x="300" y="60" font-size="18" {F} fill="#8B80F0" transform="rotate(-6 300 60)">ä ö ü</text><text x="60" y="360" font-size="16" {F} fill="#F28C28" transform="rotate(4 60 360)">ich bin…</text>', d)
    # 15 sunset hills
    d, b = bg('#FFE3CC', '#FFF4E8')
    A['sunset'] = svg(b + '<circle cx="195" cy="250" r="54" fill="#FFD98A"/><path d="M0 280C90 230 160 260 220 274S340 236 390 254V400H0z" fill="#F5C2A8"/><path d="M0 330C110 296 230 340 290 320S370 316 390 326V400H0z" fill="#E9B7D4"/>', d)
    # 16 gold pattern (light)
    d, b = bg('#FFF8E6', '#FFFCF3')
    pat = ''.join(f'<path d="M{c*48+(24 if r_%2 else 0)} {r_*44-10}l10 10-10 10-10-10z" fill="none" stroke="#F5D58A" stroke-width="1.5"/>' for r_ in range(11) for c in range(9))
    A['gold'] = svg(b + pat, d)
    for k, v in A.items():
        open(os.path.join(OUT, 'stage-' + k + '.svg'), 'w', encoding='utf-8').write(v)
    print(list(A))


make()
