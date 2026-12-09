"""Light Papo theme for the live room + Papo mascot. Room state/flows unchanged (one tiny handler added for the mascot)."""
import re, sys

src, papo_svg, papo_css, dst = sys.argv[1:5]
t = open(src, encoding='utf-8').read()


def rep(a, b, n=None, where=None):
    global t
    c = t.count(a)
    assert c > 0 and (n is None or c == n), (a[:90], c)
    t = t.replace(a, b)


# ---------- split markup / script so text replacements stay in the markup ----------
ms = t.index('</helmet>'); me = t.index('<script type="text/x-dc"')
head, mark, tail = t[:ms], t[ms:me], t[me:]


def mrep(a, b, n=None):
    global mark
    c = mark.count(a)
    assert c > 0 and (n is None or c == n), ('MARK', a[:90], c)
    mark = mark.replace(a, b)


# root + overlays
mrep('color: #fff; background: #120F1C; display: flex; flex-direction: column">', 'color: #1E1B2E; background: #FFFBF5; display: flex; flex-direction: column">', 1)
mrep('<div style="position: absolute; top: 0; left: 0; right: 0; height: 120px; background: linear-gradient(180deg, rgba(0,0,0,0.45), rgba(0,0,0,0))"></div>',
     '<div style="position: absolute; inset: 0; background: rgba(255,251,245,0.84)"></div>', 1)
mrep('<div style="position: absolute; bottom: 0; left: 0; right: 0; height: 140px; background: linear-gradient(0deg, rgba(0,0,0,0.5), rgba(0,0,0,0))"></div>', '', 1)
# header text
mrep('line-height: 20px; white-space: nowrap; text-shadow: 0 1px 2px rgba(0,0,0,.6);', 'line-height: 20px; white-space: nowrap;', 1)
mrep('color: rgba(255,255,255,0.7)">المعرف', 'color: #77738A">المعرف', 1)
mrep('<circle cx="12" cy="8" r="4" fill="#fff"></circle><path d="M4 21a8 8 0 0 1 16 0z" fill="#fff"></path>',
     '<circle cx="12" cy="8" r="4" fill="#3A30B0"></circle><path d="M4 21a8 8 0 0 1 16 0z" fill="#3A30B0"></path>', 1)
# weekly challenge button -> white chip
mrep('border: 1px solid rgba(255,255,255,0.18); background: rgba(18,15,28,0.6); color: #fff;', 'border: 2px solid #ECE7F3; background: #fff; color: #3A30B0;', 1)
# sheets: dark inline fills -> light
mrep('background: #2A2640; color: #fff', 'background: #F1EEFA; color: #3A30B0')
for a, b in [('background: #2A2640', 'background: #F1EEFA'), ('background: #221E33', 'background: #F7F5FF'), ('background: #252038', 'background: #F7F5FF'),
             ('background: #1C1930', 'background: #FFFFFF'), ('background: #14111F', 'background: #FFFFFF'), ('background: #1F1B2E', 'background: #F7F5FF')]:
    if a in mark:
        mark = mark.replace(a, b)
for a, b in [('color: #B9B3D6', 'color: #5E5A6E'), ('color: #9A94B8', 'color: #5E5A6E'), ('color: #A9A3C8', 'color: #5E5A6E'),
             ('color: #8A84A8', 'color: #77738A'), ('color: #D8D3F5', 'color: #3F3B52')]:
    mark = mark.replace(a, b)
mrep('border: none; background: rgba(255,255,255,0.1); color: #fff;', 'border: none; background: #F1EEFA; color: #3A30B0;')
mrep('<span style="color: #fff; border-bottom: 2px solid #B9B0F5; padding-bottom: 4px">هدايا</span>', '<span style="color: #1E1B2E; border-bottom: 2px solid #4B3FD8; padding-bottom: 4px">هدايا</span>', 1)
mrep('<b style="color: #fff">{{pf.following}}</b>', '<b style="color: #1E1B2E">{{pf.following}}</b>', 1)
mrep('<b style="color: #fff">{{pf.followers}}</b>', '<b style="color: #1E1B2E">{{pf.followers}}</b>', 1)
mrep('<b style="color: #fff">{{pf.coinsTxt}}</b>', '<b style="color: #1E1B2E">{{pf.coinsTxt}}</b>', 1)

# ---------- Papo mascot in the side column ----------
svg = open(papo_svg, encoding='utf-8').read().replace('{{papoLean}}', '0').replace('{{papoPx}}', '0').replace('{{papoPy}}', '0')
MASCOT = ('<button onClick="{{papoTap}}" aria-label="Papo · ترجمة الشات" style="position: relative; width: 76px; height: 84px; border: none; background: none; padding: 0; cursor: pointer">\n'
          '        <span style="position: absolute; top: -24px; right: -6px; z-index: 2; white-space: nowrap; padding: 3px 9px; border-radius: 10px; background: #fff; border: 2px solid #E3DEF0; color: #3A30B0; font-size: 11px; font-weight: 700">{{papoHint}}</span>\n'
          '        <div class="{{papoKls}}" style="width: 100%; height: 100%">' + svg + '</div>\n'
          '      </button>\n      ')
anchor = '<button aria-label="حزمة الهدايا" onClick="{{openPack}}"'
assert mark.count(anchor) == 1
mark = mark.replace(anchor, MASCOT + anchor)

t = head + mark + tail

# ---------- mascot handler (UI only) ----------
rep("      info: infoDefs[st.infoKey || 'rank']",
    "      papoKls: 'papo b-none ' + (st.translate ? 'm-talk' : 'm-idle'), papoHint: st.translate ? 'بترجم ✓' : 'أترجم؟',\n"
    "      papoTap: () => { this.setState({ translate: !st.translate }); this.say(st.translate ? 'Papo وقف ترجمة الشات' : 'Papo هيترجم الشات للألماني'); },\n"
    "      info: infoDefs[st.infoKey || 'rank']", 1)

# ---------- mascot CSS with renamed keyframes (avoid clashes with the room's) ----------
css = open(papo_css, encoding='utf-8').read()
names = re.findall(r'@keyframes\s+([\w-]+)', css)
for n in names:
    css = re.sub(r'@keyframes\s+' + re.escape(n) + r'\b', '@keyframes pp_' + n, css)
def ren(m):
    v = m.group(1)
    for n in names:
        v = re.sub(r'(?<![\w-])' + re.escape(n) + r'(?![\w-])', 'pp_' + n, v)
    return 'animation:' + v
css = re.sub(r'animation:([^;}]*)', ren, css)

LIGHT = '''
/* ===== Papo light ===== */
.r{color:#1E1B2E}
header{background:#fff;border-bottom:2px solid #ECE7F3;padding-bottom:10px !important}
.hbtn{background:#F1EEFA;color:#3A30B0;filter:none}
.pill{background:#F1EEFA;color:#3A30B0;box-shadow:none;-webkit-backdrop-filter:none;backdrop-filter:none}
section[aria-label="الكراسي"]:before{content:"";position:absolute;top:4px;bottom:0;left:8px;right:8px;border-radius:22px;background:#fff;border:2px solid #ECE7F3;box-shadow:0 4px 0 #ECE7F3}
.nm,.co{color:#1E1B2E;text-shadow:none}
.sn{color:#77738A;text-shadow:none}
.emp.t-locked{background:#F1EEFA;color:#77738A}
.bub{background:#fff;color:#1E1B2E;border:2px solid #ECE7F3;-webkit-backdrop-filter:none;backdrop-filter:none}
.bub[class*=" s-"]{color:#fff}
.mh{color:#5E5A6E;text-shadow:none}
.sys{background:#F1EEFA;color:#3A30B0;-webkit-backdrop-filter:none;backdrop-filter:none}
.sys.gift{background:#FFF4E8;color:#8A4508}
.at{color:#4B3FD8;font-weight:700}
.annc{background:#fff;border:2px solid #E3DEF0;box-shadow:0 4px 0 #ECE7F3;-webkit-backdrop-filter:none;backdrop-filter:none}
.annc p{color:#3F3B52}
.annc b{color:#1E1B2E}
nav.bar{background:#fff;border-top:2px solid #ECE7F3}
.bb{background:#F1EEFA;box-shadow:none;-webkit-backdrop-filter:none;backdrop-filter:none}
.bb svg{stroke:#3A30B0}
.bb.on{background:#10B981}
.bb.on svg,.bb.gift svg{stroke:#fff}
.sh{background:#fff;color:#1E1B2E;box-shadow:0 -10px 30px rgba(30,27,46,.18)}
.gsh{color:#fff}
.x{background:#F1EEFA;color:#3A30B0}
.tab{background:#F1EEFA;color:#5E5A6E}
.tab.on{background:#4B3FD8;color:#fff}
.fn{color:#3F3B52}
.fn .c{background:#F1EEFA;color:#3A30B0}
.fn .c.on{background:#4B3FD8;color:#fff}
.row{background:#F7F5FF;color:#1E1B2E}
.inp{background:#F1EEFA;color:#1E1B2E}
.inp::placeholder{color:#77738A}
.chip{background:#F1EEFA;color:#1E1B2E}
.gt{color:#1E1B2E}
.cd{background:#F7F5FF;color:#1E1B2E}
.cd.on,.cnt.on{background:#F1EEFA;border-color:#4B3FD8}
.cnt{background:#F7F5FF;color:#1E1B2E}
.cnt small{color:#5E5A6E}
.lo,.thc{color:#5E5A6E}
.skr{background:#F7F5FF;color:#1E1B2E}
.inc{background:#F1EEFA;color:#3F3B52}
.etab.on{background:#F1EEFA}
.cfocus{background:rgba(255,251,245,.97);color:#1E1B2E;-webkit-backdrop-filter:none;backdrop-filter:none}
.cmenu{background:#fff;color:#1E1B2E;box-shadow:0 14px 40px rgba(30,27,46,.25),0 0 0 1px #ECE7F3}
.cm-row{color:#1E1B2E;border-top-color:#F1EEF6}
.cm-head{border-bottom-color:#F1EEF6}
.cm-row.danger{color:#C2410C}
.rbar{background:#fff;box-shadow:0 10px 30px rgba(30,27,46,.2),0 0 0 1px #ECE7F3}
.back{background:rgba(30,27,46,.3)}
.back.focus{background:rgba(255,251,245,.55)}
'''
k = t.index('</style>')
t = t[:k] + LIGHT + '\n/* ===== Papo mascot ===== */\n' + css + '\n' + t[k:]
open(dst, 'w', encoding='utf-8').write(t)
print('ok', len(names), 'keyframes renamed')
