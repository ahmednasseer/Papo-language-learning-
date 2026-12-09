"""Point the live room at uploaded assets and apply the Papo skin (CSS + bottom bar icons). Logic untouched."""
import re, sys

src, blobs, dst = sys.argv[1], sys.argv[2], sys.argv[3]
t = open(src, encoding='utf-8').read()


def rep(a, b, n=None):
    global t
    c = t.count(a)
    assert c > 0 and (n is None or c == n), (a[:80], c)
    t = t.replace(a, b)


# ---------- assets -> /_blob urls ----------
M = dict(l.split() for l in open(blobs, encoding='utf-8') if l.strip())
rep("'./assets/32b2c22cee9e4d3284413add9881a12b.png?k=' + (st.entry || 0)", "'./assets/32b2c22cee9e4d3284413add9881a12b.png'", 1)
rep("'./assets/ae416523f2c118912d56a60843acd192.png?k=' + (st.unbox || 0)", "'./assets/ae416523f2c118912d56a60843acd192.png'", 1)
for f, i in M.items():
    t = t.replace('./assets/' + f, '/_blob/' + i)
left = re.findall(r'\./assets/[^\s"\')]+', t)
assert not left, left[:5]

# ---------- weekly challenge widget: start folded, Papo button ----------
rep("micAllowed: false, pendingSeat: null", "micAllowed: false, pendingSeat: null", 1)
rep("chOpen: true, barrage: false", "chOpen: false, barrage: false", 1)
rep('style="height: 26px; padding: 0 8px; border-radius: 8px; border: 1.5px solid #E9B949; background: #1c1303; color: #FFE58A;',
    'style="height: 30px; padding: 0 10px; border-radius: 10px; border: 1px solid rgba(255,255,255,0.18); background: rgba(18,15,28,0.6); color: #fff;', 1)

# ---------- header room avatar ----------
rep('<div style="width: 40px; height: 40px; border-radius: 8px; overflow: hidden; flex: none">',
    '<div style="width: 40px; height: 40px; border-radius: 12px; overflow: hidden; flex: none; box-shadow: 0 0 0 2px #F28C28">', 1)

# ---------- bottom bar: Papo stroke icons ----------
i = t.index('<nav class="bar" aria-label="أدوات الغرفة">'); j = t.index('</nav>', i) + len('</nav>')
NAV = '''<nav class="bar" aria-label="أدوات الغرفة">
    <button class="bb" aria-label="دردشة" onClick="{{openChat}}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-7l-5 4v-4H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2z"></path><path d="M8 11h.01M12 11h.01M16 11h.01"></path></svg></button>
    <button class="bb" aria-label="إيموجي" onClick="{{openEmoji}}"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M8.5 14a4 4 0 0 0 7 0M9 9.5h.01M15 9.5h.01"></path></svg></button>
    <button class="bb" aria-label="الرسائل" onClick="{{openInbox}}"><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="3"></rect><path d="M7 9l5 4 5-4"></path></svg><span class="badge">+99</span></button>
    <button class="bb {{micCls}}" aria-label="{{micLabel}}" onClick="{{toggleMic}}">
      <sc-if value="{{onMic}}" hint-placeholder-val="{{ false }}"><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="9" y="3" width="6" height="11" rx="3"></rect><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 18v3"></path></svg></sc-if>
      <sc-if value="{{offMic}}" hint-placeholder-val="{{ true }}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 12V6a1.5 1.5 0 0 1 3 0v5V4.5a1.5 1.5 0 0 1 3 0V11V6a1.5 1.5 0 0 1 3 0v6.5V10a1.5 1.5 0 0 1 3 0v5a7 7 0 0 1-7 7h-1a6 6 0 0 1-5-2.7L3.7 15a1.6 1.6 0 0 1 2.6-1.9L8 15"></path></svg></sc-if>
    </button>
    <button class="bb" aria-label="متعدد الوظائف" onClick="{{openMore}}"><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="4" width="7" height="7" rx="2"></rect><rect x="13" y="4" width="7" height="7" rx="2"></rect><rect x="4" y="13" width="7" height="7" rx="2"></rect><rect x="13" y="13" width="7" height="7" rx="2"></rect></svg></button>
    <sc-if value="{{gamesOn}}" hint-placeholder-val="{{ true }}"><button class="bb" aria-label="ألعاب" onClick="{{openGames}}"><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="7" width="18" height="11" rx="4"></rect><path d="M8 11v3M6.5 12.5h3M15 12h.01M17 14h.01"></path></svg></button></sc-if>
    <span style="flex: 1"></span>
    <button class="bb gift" aria-label="إرسال هدية" onClick="{{openGift}}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 12v9H4v-9M2 7h20v5H2zM12 21V7M12 7H8a2.5 2.5 0 1 1 0-5c2 0 4 5 4 5zM12 7h4a2.5 2.5 0 1 0 0-5c-2 0-4 5-4 5z"></path></svg></button>
  </nav>'''
t = t[:i] + NAV + t[j:]

# ---------- Papo skin (overrides, last in the stylesheet) ----------
SKIN = '''
/* ===== Papo skin ===== */
.pill{background:rgba(18,15,28,.5);box-shadow:inset 0 0 0 1px rgba(255,255,255,.14);border-radius:14px;-webkit-backdrop-filter:blur(8px);backdrop-filter:blur(8px)}
.hbtn{width:36px;height:36px;border-radius:12px;background:rgba(18,15,28,.45);filter:none}
.av{box-shadow:0 0 0 2.5px rgba(255,255,255,.92),0 4px 10px rgba(0,0,0,.35)}
.ring.vip-gold{inset:-5px;border:3px solid #F5B83D;box-shadow:0 0 12px rgba(245,184,61,.6)}
.ring.vip-purple{inset:-5px;border:3px solid #8B80F0;box-shadow:0 0 12px rgba(139,128,240,.7)}
.ring.mine{inset:-5px;border:3px solid #F28C28}
.spk i{border-color:rgba(52,211,153,.95)}
@keyframes halo{0%,100%{box-shadow:0 0 0 2px #34D399,0 0 8px 1px rgba(52,211,153,.5)}50%{box-shadow:0 0 0 3px #6EE7B7,0 0 18px 5px rgba(52,211,153,.8)}}
.eq{box-shadow:0 0 0 1.5px #34D399,0 2px 6px rgba(0,0,0,.5)}
.eq b{background:linear-gradient(180deg,#A7F3D0,#10B981)}
.lv{background:#4B3FD8;border:0;border-radius:6px;height:14px;font-weight:700}
.lv.hi{background:#E8590C}
.blv{background:#4B3FD8;font-style:normal;box-shadow:none;border-radius:7px}
.blv.hi{background:#E8590C}
.coin{border-radius:2px;background:linear-gradient(135deg,#93C5FD,#1D4ED8);transform:rotate(45deg) scale(.8)}
.bub{background:rgba(18,15,28,.58);border-radius:16px 16px 16px 6px}
.sys{background:rgba(18,15,28,.58)}
.sys.gift{background:linear-gradient(90deg,rgba(75,63,216,.78),rgba(232,89,12,.62))}
.annc{background:rgba(31,27,46,.85);border:1px solid rgba(139,128,240,.45);border-radius:18px}
.annc .sh2{background:#F28C28}
.annc button{background:#E8590C;border-radius:10px}
nav.bar{gap:6px;padding:8px 10px 16px}
.bb{width:44px;height:44px;border-radius:14px;background:rgba(18,15,28,.58);box-shadow:inset 0 0 0 1px rgba(255,255,255,.14);-webkit-backdrop-filter:blur(8px);backdrop-filter:blur(8px)}
.bb svg{width:22px;height:22px;fill:none;stroke:#fff;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
.bb.on{background:#10B981;box-shadow:none}
.bb.gift{background:linear-gradient(135deg,#F28C28,#E8590C);box-shadow:0 3px 0 #9A3A07}
.badge{background:#E8590C}
.sh{background:#1F1B2E;border-radius:24px 24px 0 0;box-shadow:0 -10px 30px rgba(0,0,0,.35)}
.x{background:rgba(255,255,255,.1);border-radius:12px}
.gbtn{background:#4B3FD8;box-shadow:0 4px 0 #2E2690;border-radius:14px}
.gbtn:active{transform:translateY(3px);box-shadow:0 1px 0 #2E2690}
.tab{background:rgba(255,255,255,.08);color:#B9B3D6;border-radius:12px}
.tab.on{background:#4B3FD8;color:#fff}
.fn .c{background:rgba(255,255,255,.08);border-radius:16px}
.fn .c.on{background:#4B3FD8}
.row{background:rgba(255,255,255,.06);border-radius:14px}
.inp{background:rgba(255,255,255,.08);border-radius:14px}
.sendb{border-radius:14px}
.chip{background:rgba(255,255,255,.08)}
.chip.on{border-color:#F28C28}
.gt.on{border-color:#F28C28;background:rgba(242,140,40,.12)}
.cd.on,.cnt.on{border-color:#8B80F0;background:rgba(75,63,216,.25)}
.th.on,.thc.on .im,.lo.on .pv{border-color:#F28C28}
.thc.on,.lo.on span.l{color:#FDBA74}
.toast,.stoast{background:#fff;color:#1E1B2E;border-radius:14px;box-shadow:0 10px 30px rgba(0,0,0,.35)}
.cmenu,.rbar{background:rgba(31,27,46,.95)}
.at{color:#FDBA74}
'''
k = t.index('</style>')
t = t[:k] + SKIN + t[k:]
open(dst, 'w', encoding='utf-8').write(t)
print('ok')
