"""Light empty-seat images, one per theme, matched to the stage backgrounds (120x120 SVG)."""
import os, sys

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

# key: (ring, soft fill, base shadow, motif)
S = {
    'classic': ('#4B3FD8', '#F1EEFA', '#C9C2EE', '<rect x="84" y="10" width="26" height="18" rx="3" fill="#2F5D50" stroke="#C9A27A" stroke-width="3"/>'),
    'party':   ('#6C5CE7', '#F1EEFA', '#C9C2EE', '<path d="M82 8h12l-6 12zM96 8h12l-6 12z" fill="#F28C28"/><path d="M80 8h30" stroke="#C9C2EE" stroke-width="2"/>'),
    'bday':    ('#F28C28', '#FFF4E8', '#FDD3B0', '<ellipse cx="98" cy="18" rx="9" ry="11" fill="#8B80F0"/><path d="M98 29q-3 6 2 10" stroke="#C9C2EE" stroke-width="1.5" fill="none"/>'),
    'cp':      ('#1D4ED8', '#E8F0FF', '#BFD3FF', '<rect x="78" y="6" width="34" height="20" rx="10" fill="#FFFFFF" stroke="#93C5FD" stroke-width="2"/><path d="M86 26l-3 7 9-7z" fill="#93C5FD"/><text x="95" y="20" text-anchor="middle" font-size="11" font-weight="800" font-family="Rubik, Arial, sans-serif" fill="#1D4ED8">Hi</text>'),
    'ramadan': ('#D9A21B', '#FFF8E6', '#F5D58A', '<path d="M100 6a11 11 0 1 0 9 18a9 9 0 1 1-9-18z" fill="#F5B83D"/>'),
    'royal':   ('#D9A21B', '#FFF8E6', '#F5D58A', '<path d="M82 22l4-14 6 7 6-9 6 9 6-7 4 14z" fill="#F5B83D" stroke="#B8860B" stroke-width="1.5"/>'),
    'crystal': ('#B45309', '#FFF7ED', '#F3D9BC', '<rect x="86" y="6" width="9" height="22" rx="2" fill="#8B80F0"/><rect x="96" y="9" width="9" height="19" rx="2" fill="#F28C28"/><rect x="106" y="6" width="7" height="22" rx="2" fill="#34D399"/>'),
    'galaxy':  ('#6C5CE7', '#F1EEFA', '#C9C2EE', '<circle cx="98" cy="17" r="8" fill="#FDBA74"/><ellipse cx="98" cy="17" rx="15" ry="4" fill="none" stroke="#F28C28" stroke-width="2" transform="rotate(-18 98 17)"/>'),
    'heart':   ('#E8590C', '#FFF1EA', '#FDD3B0', None),
    'planet':  ('#4B3FD8', '#F1EEFA', '#C9C2EE', '<path d="M97 4v6M94 10h6v14h-6zM90 24h14l-2 8h-10z" fill="#8B80F0"/><circle cx="97" cy="14" r="5" fill="#8B80F0"/>'),
    'stage':   ('#4B3FD8', '#F1EEFA', '#C9C2EE', '<rect x="92" y="4" width="12" height="18" rx="6" fill="#4B3FD8"/><path d="M88 16a10 10 0 0 0 20 0M98 26v6" stroke="#4B3FD8" stroke-width="2.5" fill="none" stroke-linecap="round"/>'),
    'star':    ('#0F9D74', '#ECFDF5', '#A7F3D0', '<path d="M98 30C92 22 92 12 104 6c2 12-2 20-6 24z" fill="#34D399"/><path d="M98 30l4-14" stroke="#0F7B5F" stroke-width="1.5"/>'),
}

for k, (ring, fill, base, motif) in S.items():
    if k == 'heart':
        shape = (f'<path d="M60 112C22 88 8 70 8 48 8 32 20 20 36 20c10 0 18 6 24 14 6-8 14-14 24-14 16 0 28 12 28 28 0 22-14 40-52 64z" fill="{base}" transform="translate(0 4)"/>'
                 f'<path d="M60 112C22 88 8 70 8 48 8 32 20 20 36 20c10 0 18 6 24 14 6-8 14-14 24-14 16 0 28 12 28 28 0 22-14 40-52 64z" fill="{fill}" stroke="{ring}" stroke-width="4" stroke-dasharray="9 6"/>')
        motif = ''
    else:
        shape = (f'<circle cx="60" cy="64" r="44" fill="{base}"/>'
                 f'<circle cx="60" cy="60" r="44" fill="{fill}"/><circle cx="60" cy="60" r="42" fill="none" stroke="{ring}" stroke-width="4" stroke-dasharray="10 7"/>')
    body = shape + f'<path d="M60 46v28M46 60h28" stroke="{ring}" stroke-width="6" stroke-linecap="round"/>' + (motif or '')
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120" width="120" height="120">{body}</svg>'
    open(os.path.join(OUT, 'seatl-' + k + '.svg'), 'w', encoding='utf-8').write(svg)
print(list(S))
