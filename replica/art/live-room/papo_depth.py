"""Depth + tidy pass for the live room main view; theme background art removed from the view."""
import sys

p = sys.argv[1]
t = open(p, encoding='utf-8').read()


def rep(a, b, n=1):
    global t
    c = t.count(a)
    assert c == n, (a[:80], c)
    t = t.replace(a, b)


# stage: no theme picture, decor or watermark in the view
i = t.index('<div class="pr-stage-art" aria-hidden="true">')
depth = 0; j = i
while True:
    o = t.find('<div', j + 1); c = t.find('</div>', j + 1)
    if o != -1 and o < c:
        depth += 1; j = o
    else:
        if depth == 0:
            j = c + len('</div>'); break
        depth -= 1; j = c
t = t[:i] + '<div class="pr-stage-art" aria-hidden="true"><span class="pr-floor"></span></div>' + t[j:]

# "follow me" chat card
rep('border-radius: 18px; border: none; background: rgba(40,36,34,0.62); color: #fff; font-size: 13.5px; font-weight: 700; cursor: pointer',
    'border-radius: 14px; border: 2px solid #ECE7F3; background: #fff; color: #1E1B2E; font-size: 13.5px; font-weight: 700; cursor: pointer; box-shadow: 0 3px 0 #E3DEF0')

CSS = '''
/* ===== depth pass ===== */
.pr-stage{background:linear-gradient(180deg,#F7F5FF 0%,#FFFFFF 70%)}
.pr-stage-art{background-image:radial-gradient(#E3DEF0 1.3px,transparent 1.4px);background-size:18px 18px;opacity:.75}
.pr-floor{position:absolute;left:50%;bottom:-70px;width:320px;height:140px;margin-left:-160px;border-radius:50%;background:radial-gradient(closest-side,#ECE7F3,rgba(236,231,243,0))}
.pr-seats{padding-top:12px}
.pr .av{box-shadow:0 0 0 3px #fff,0 5px 0 3px #DCD6F0,0 8px 14px rgba(30,27,46,.12)}
.pr .seat.big .av{box-shadow:0 0 0 4px #fff,0 6px 0 4px #F5C98F,0 10px 18px rgba(232,89,12,.18)}
.pr .ring{display:none}
.pr .seat .nm{margin-top:6px;padding:1px 7px;border-radius:8px;background:#fff;box-shadow:0 2px 0 #E3DEF0;border:1px solid #ECE7F3;line-height:16px}
.pr .seat.big .nm{padding:3px 8px 4px}
.pr .simg{display:none}
.pr .emp.hide{display:flex}
.pr .emp:not(.t-locked){width:42px;height:42px;border-radius:50%;background:#F7F5FF;border:2px dashed #C9C2EE;box-shadow:0 4px 0 #ECE7F3;box-sizing:border-box;position:relative}
.pr .emp:not(.t-locked):before,.pr .emp:not(.t-locked):after{content:"";position:absolute;left:50%;top:50%;background:#8B80F0;border-radius:2px}
.pr .emp:not(.t-locked):before{width:14px;height:2.5px;margin:-1.25px 0 0 -7px}
.pr .emp:not(.t-locked):after{width:2.5px;height:14px;margin:-7px 0 0 -1.25px}
.pr .emp.t-locked{box-shadow:0 4px 0 #ECE7F3}
.pr .sn{margin-top:6px;font-weight:600}
.pr .bub{box-shadow:0 3px 0 #E3DEF0}
.pr .sys{box-shadow:0 2px 0 #DCD6F0}
.pr .sys.gift{box-shadow:0 2px 0 #FDE2C4}
.pr .annc{background:#fff;box-shadow:0 3px 0 #E3DEF0}
.pr .mav{box-shadow:0 0 0 2px #fff,0 3px 0 2px #DCD6F0}
.pr-icon{box-shadow:0 3px 0 #DCD6F0}
.pr-icon:active,.pr-ib:active,.pr-stat.btn:active{transform:translateY(2px);box-shadow:0 1px 0 #DCD6F0}
.pr-stat.btn{box-shadow:0 3px 0 #E3DEF0}
.pr-ib{box-shadow:0 3px 0 #DCD6F0}
.pr-input{box-shadow:inset 0 2px 0 #ECE7F3}
.pr-pin{box-shadow:0 3px 0 #FDE2C4}
.pr-chat{padding:12px 12px 8px}
.pr-stage,.pr-pk,.pr-pin{margin-left:12px;margin-right:12px}
.pr-top{box-shadow:0 2px 0 #F1EEF6}
'''
k = t.index('</style>')
t = t[:k] + CSS + t[k:]
open(p, 'w', encoding='utf-8').write(t)
print('ok')
