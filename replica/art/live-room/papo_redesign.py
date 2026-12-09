"""Redraw the live room's main screen in Papo style. Same holes, same handlers; sheets untouched."""
import sys

src, dst = sys.argv[1], sys.argv[2]
t = open(src, encoding='utf-8').read()


def cut(s, a, b, inclusive_end=True, start=0):
    i = s.index(a, start)
    j = s.index(b, i + len(a))
    return s[i:j + (len(b) if inclusive_end else 0)], i, j + (len(b) if inclusive_end else 0)


def rep(a, b, n=1):
    global t
    c = t.count(a)
    assert c == n, (a[:80], c)
    t = t.replace(a, b)


root_open, r0, _ = cut(t, '<div class="r" dir="rtl"', '>')
end_nav_i = t.index('</nav>', t.index('<!-- Bottom bar -->')) + len('</nav>')
region = t[r0:end_nav_i]

old_overlay, _, _ = cut(region, '<sc-if value="{{oldOverlay}}"', '</sc-if>')
decor, _, _ = cut(region, '<svg class="decor"', '</svg>')
wm, _, _ = cut(region, '<sc-if value="{{hasWm}}"', '</sc-if>')
yt, _, _ = cut(region, '<!-- YouTube together', '<!-- PK bar', inclusive_end=False)
video, _, _ = cut(region, '<!-- Video mode', '<!-- Lucky bag', inclusive_end=False)
bag_mini, _, _ = cut(region, '<!-- Lucky bag', '<!-- Seats -->', inclusive_end=False)
seats_sec, _, _ = cut(region, '<section aria-label="الكراسي"', '</section>')
seats_inner = seats_sec[seats_sec.index('>') + 1:-len('</section>')]
msgs_start = region.index('<sc-if value="{{hasPinned}}"')
unread_i = region.index('<sc-if value="{{hasUnread}}"')
msgs_end = region.index('</sc-if>', unread_i) + len('</sc-if>')
msgs = region[msgs_start:msgs_end]
mascot, _, _ = cut(region, '<button onClick="{{papoTap}}"', '</button>')
flies_banners, _, _ = cut(region, '<div style="position: absolute; top: 120px; left: 0; right: 0; height: 30px; pointer-events: none">', '<!-- Chat + left widgets -->', inclusive_end=False)

IC = lambda d, extra='': f'<svg viewBox="0 0 24 24" aria-hidden="true"{extra}><path d="{d}"></path></svg>'

NEW = f'''<div class="r pr" dir="rtl" onWheel="{{{{onWheel}}}}" onTouchStart="{{{{onTS}}}}" onTouchEnd="{{{{onTE}}}}" style="width: 390px; height: 844px; position: relative; overflow: hidden; font-family: 'Rubik', system-ui, sans-serif; color: #1E1B2E; background: #FFFBF5; display: flex; flex-direction: column">
  <div class="pr-bg" aria-hidden="true"><span class="b1"></span><span class="b2"></span><span class="b3"></span></div>
  {old_overlay}

  <!-- Header -->
  <header class="pr-top">
    <div class="pr-row">
      <div class="pr-room"><img src="{{{{room.av}}}}" alt=""></div>
      <div class="pr-title">
        <b>{{{{room.name}}}}</b>
        <span><i class="pr-live"><em></em>LIVE</i>المعرف {{{{room.id}}}}</span>
      </div>
      <sc-if value="{{{{roomNotFollowed}}}}" hint-placeholder-val="{{{{ true }}}}"><button class="pr-follow" onClick="{{{{toggleFollowRoom}}}}">+ تابع</button></sc-if>
      <sc-if value="{{{{roomFollowed}}}}" hint-placeholder-val="{{{{ false }}}}"><button class="pr-follow on" onClick="{{{{toggleFollowRoom}}}}">متابَع ✓</button></sc-if>
      <button class="pr-icon" aria-label="الرسائل" onClick="{{{{openInbox}}}}">{IC('M3 7a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2zM3 7l9 6 9-6')}<span class="pr-badge">99+</span></button>
      <button class="pr-icon" aria-label="خروج" onClick="{{{{openExit}}}}">{IC('M6 6l12 12M18 6L6 18')}</button>
    </div>
    <div class="pr-row">
      <button class="pr-chip pr-cup" onClick="{{{{openCup}}}}">{IC('M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0zM17 5h3v2a3 3 0 0 1-3 3M7 5H4v2a3 3 0 0 0 3 3')}كأس الغرفة</button>
      <span class="pr-chip"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="{{{{like.d}}}}" fill="{{{{like.fill}}}}"></path><path d="{{{{like.d2}}}}" fill="{{{{like.fill2}}}}"></path></svg>{{{{hot}}}}/1000</span>
      <span style="flex: 1"></span>
      <div class="pr-avs" aria-hidden="true"><span style="background: #F28C28">أ</span><span style="background: #4B3FD8">A</span><span style="background: #0F9D74">ر</span></div>
      <span class="pr-chip">{IC('M16 21v-1a4 4 0 0 0-8 0v1M12 11a4 4 0 1 0 0-8a4 4 0 0 0 0 8')}{{{{online}}}}</span>
      <button class="pr-icon sm" aria-label="مشاركة" onClick="{{{{share}}}}">{IC('M4 12v8h16v-8M12 3v13M7 8l5-5 5 5')}</button>
      <button class="pr-icon sm" aria-label="تصغير" onClick="{{{{minimize}}}}">{IC('M4 14h6v6M20 10h-6V4M14 10l7-7M3 21l7-7')}</button>
    </div>
  </header>

  {yt}
  <!-- Team challenge -->
  <sc-if value="{{{{pk.on}}}}" hint-placeholder-val="{{{{ false }}}}">
    <div class="pr-pk">
      <div class="pr-pk-head"><b class="k">☕ Kaffee · {{{{pk.redTxt}}}}</b><span>{{{{pk.clock}}}}</span><b class="t">{{{{pk.blueTxt}}}} · Tee 🍵</b></div>
      <div class="pr-pk-bar"><div style="width: {{{{pk.redPct}}}}%"></div></div>
      <div class="pr-pk-acts"><button class="k" onClick="{{{{pk.tapRed}}}}">ادعم Kaffee</button><sc-if value="{{{{pk.hasResult}}}}" hint-placeholder-val="{{{{ false }}}}"><span>{{{{pk.result}}}}</span></sc-if><button class="t" onClick="{{{{pk.tapBlue}}}}">ادعم Tee</button></div>
    </div>
  </sc-if>
  {bag_mini}
  <!-- Stage -->
  <section class="pr-stage" aria-label="المنصة">
    <div class="pr-stage-art" aria-hidden="true">
      <img src="{{{{bgUrl}}}}" alt="">
      <span style="background: {{{{tint}}}}"></span>
      {decor}
      {wm}
    </div>
    <div class="pr-stage-head"><span class="pr-dot"></span>على المنصة<small>{{{{online}}}} في الفصل</small></div>
    <sc-if value="{{{{isAudio}}}}" hint-placeholder-val="{{{{ true }}}}">
      <div class="pr-seats" style="height: {{{{stageH}}}}px">
        <section aria-label="الكراسي" style="position: relative; width: 390px; height: {{{{boxH}}}}px">{seats_inner}</section>
      </div>
    </sc-if>
    {video}
  </section>

  <!-- Chat -->
  <section class="pr-chat" aria-label="الشات">
    <div class="pr-msgs">
      {msgs}
    </div>
    <div class="pr-side">
      {mascot}
      <button class="pr-sbtn offer" onClick="{{{{openPack}}}}">{IC('M20 12v9H4v-9M2 7h20v5H2zM12 21V7M12 7H8a2.5 2.5 0 1 1 0-5c2 0 4 5 4 5zM12 7h4a2.5 2.5 0 1 0 0-5c-2 0-4 5-4 5z')}عروض</button>
      <sc-if value="{{{{chOpen}}}}" hint-placeholder-val="{{{{ false }}}}"><button class="pr-sbtn" onClick="{{{{openChallenge}}}}">{IC('M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z')}ترتيب الأسبوع</button></sc-if>
      <sc-if value="{{{{chClosed}}}}" hint-placeholder-val="{{{{ true }}}}"><button class="pr-sbtn" onClick="{{{{toggleCh}}}}">{IC('M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z')}تحدي الأسبوع</button></sc-if>
      <sc-if value="{{{{gamesOn}}}}" hint-placeholder-val="{{{{ false }}}}"><button class="pr-sbtn" onClick="{{{{openWheel}}}}">{IC('M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M12 3v18M3 12h18')}ألعاب</button></sc-if>
    </div>
  </section>
  {flies_banners}
  <!-- Bottom bar -->
  <nav class="pr-bar" aria-label="أدوات الغرفة">
    <button class="pr-input" onClick="{{{{openChat}}}}">{IC('M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-7l-5 4v-4H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2z')}<span>اكتب للفصل…</span></button>
    <button class="pr-ib" aria-label="إيموجي" onClick="{{{{openEmoji}}}}">{IC('M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M8.5 14a4 4 0 0 0 7 0M9 9.5h.01M15 9.5h.01')}</button>
    <button class="pr-ib pr-hand {{{{micCls}}}}" aria-label="{{{{micLabel}}}}" onClick="{{{{toggleMic}}}}">
      <sc-if value="{{{{onMic}}}}" hint-placeholder-val="{{{{ false }}}}">{IC('M12 3a3 3 0 0 0-3 3v6a3 3 0 0 0 6 0V6a3 3 0 0 0-3-3M5.5 11a6.5 6.5 0 0 0 13 0M12 18v3')}</sc-if>
      <sc-if value="{{{{offMic}}}}" hint-placeholder-val="{{{{ true }}}}">{IC('M8 12V6a1.5 1.5 0 0 1 3 0v5V4.5a1.5 1.5 0 0 1 3 0V11V6a1.5 1.5 0 0 1 3 0v6.5V10a1.5 1.5 0 0 1 3 0v5a7 7 0 0 1-7 7h-1a6 6 0 0 1-5-2.7L3.7 15a1.6 1.6 0 0 1 2.6-1.9L8 15')}</sc-if>
    </button>
    <button class="pr-ib" aria-label="متعدد الوظائف" onClick="{{{{openMore}}}}">{IC('M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z')}</button>
    <button class="pr-gift" aria-label="إرسال هدية" onClick="{{{{openGift}}}}">{IC('M20 12v9H4v-9M2 7h20v5H2zM12 21V7M12 7H8a2.5 2.5 0 1 1 0-5c2 0 4 5 4 5zM12 7h4a2.5 2.5 0 1 0 0-5c-2 0-4 5-4 5z')}</button>
  </nav>'''

t = t[:r0] + NEW + t[end_nav_i:]

# ---------- small UI geometry + copy in the script ----------
rep("boxH: layout.h, seats,", "boxH: layout.h, stageH: Math.round(layout.h * 0.92) + 4, seats,")
rep("const cx = p[0], cy = 90 + p[1];", "const cx = 16 + p[0] * 0.92, cy = 150 + p[1] * 0.92;")
rep("bannerTop: 92 + layout.h,", "bannerTop: 150 + Math.round(layout.h * 0.92),")
rep("'الفريق الأحمر كسب!'", "'فريق Kaffee كسب!'")
rep("'الفريق الأزرق كسب!'", "'فريق Tee كسب!'")
rep("'بدأ تحدي PK بين الأحمر والأزرق'", "'بدأ تحدي الفريقين: Kaffee ضد Tee'")

CSS = '''
/* ===== Papo room (main screen) ===== */
.pr-bg{position:absolute;inset:0;pointer-events:none;overflow:hidden}
.pr-bg span{position:absolute;border-radius:50%;filter:blur(46px)}
.pr-bg .b1{width:260px;height:260px;background:#E3DEF0;top:60px;left:-110px;opacity:.7}
.pr-bg .b2{width:260px;height:260px;background:#FFE4D6;top:420px;right:-120px;opacity:.6}
.pr-bg .b3{width:200px;height:200px;background:#DBE7FF;bottom:40px;left:-60px;opacity:.5}
.pr-top{position:relative;z-index:3;background:#fff;border-bottom:2px solid #ECE7F3;padding:12px 12px 10px;display:flex;flex-direction:column;gap:10px}
.pr-row{display:flex;align-items:center;gap:8px}
.pr-room{width:44px;height:44px;border-radius:14px;overflow:hidden;flex:none;box-shadow:0 0 0 2px #fff,0 0 0 4px #F28C28}
.pr-room img{width:100%;height:100%;object-fit:cover;display:block}
.pr-title{min-width:0;flex:1;display:flex;flex-direction:column;gap:3px}
.pr-title b{font-size:16px;font-weight:700;line-height:20px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pr-title span{display:flex;align-items:center;gap:6px;font-size:12px;color:#77738A;white-space:nowrap}
.pr-live{display:inline-flex;align-items:center;gap:4px;height:18px;padding:0 7px;border-radius:6px;background:#E8590C;color:#fff;font-style:normal;font-size:10.5px;font-weight:700;letter-spacing:.03em}
.pr-live em{width:6px;height:6px;border-radius:50%;background:#fff;animation:blink 1.2s ease-in-out infinite}
.pr-follow{height:34px;padding:0 12px;border-radius:12px;border:0;background:#F28C28;color:#1E1B2E;font:700 13px 'Rubik',sans-serif;box-shadow:0 3px 0 #A9530A;cursor:pointer;flex:none;white-space:nowrap}
.pr-follow:active{transform:translateY(2px);box-shadow:0 1px 0 #A9530A}
.pr-follow.on{background:#F1EEFA;color:#3A30B0;box-shadow:none}
.pr-icon{position:relative;width:38px;height:38px;border-radius:12px;border:0;background:#F1EEFA;color:#3A30B0;display:flex;align-items:center;justify-content:center;cursor:pointer;flex:none;padding:0}
.pr-icon.sm{width:32px;height:32px;border-radius:10px;background:none;color:#5E5A6E}
.pr-icon svg,.pr-chip svg,.pr-sbtn svg,.pr-bar svg{fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
.pr-icon svg{width:20px;height:20px}
.pr-badge{position:absolute;top:-6px;left:-6px;min-width:18px;height:18px;padding:0 4px;box-sizing:border-box;border-radius:9px;background:#E8590C;color:#fff;font-size:10px;font-weight:700;display:flex;align-items:center;justify-content:center;border:2px solid #fff}
.pr-chip{display:inline-flex;align-items:center;gap:5px;height:30px;padding:0 10px;border-radius:10px;background:#F7F5FF;border:2px solid #ECE7F3;color:#3A30B0;font:600 12.5px 'Rubik',sans-serif;white-space:nowrap;box-sizing:border-box}
.pr-chip svg{width:15px;height:15px}
button.pr-chip{cursor:pointer}
.pr-cup{background:#FFF4E8;border-color:#FDE2C4;color:#8A4508}
.pr-avs{display:flex;padding-left:8px}
.pr-avs span{width:24px;height:24px;border-radius:50%;border:2px solid #fff;margin-left:-8px;font-size:10px;font-weight:700;color:#fff;display:flex;align-items:center;justify-content:center}
.pr-pk{position:relative;z-index:2;margin:10px 10px 0;padding:10px 12px;border-radius:18px;background:#fff;border:2px solid #ECE7F3;box-shadow:0 4px 0 #ECE7F3;display:flex;flex-direction:column;gap:8px}
.pr-pk-head{display:flex;align-items:center;justify-content:space-between;font-size:12.5px}
.pr-pk-head .k{color:#C2410C}.pr-pk-head .t{color:#3A30B0}
.pr-pk-head span{padding:0 8px;height:20px;border-radius:10px;background:#F1EEFA;color:#3A30B0;font-weight:700;display:flex;align-items:center;direction:ltr}
.pr-pk-bar{height:12px;border-radius:6px;background:#4B3FD8;overflow:hidden;position:relative}
.pr-pk-bar div{position:absolute;right:0;top:0;bottom:0;background:#F28C28;transition:width .4s}
.pr-pk-acts{display:flex;align-items:center;justify-content:space-between;gap:8px}
.pr-pk-acts span{font-size:12px;font-weight:700;color:#0B5A45}
.pr-pk-acts button{height:30px;padding:0 12px;border-radius:10px;border:0;font:700 12px 'Rubik',sans-serif;color:#fff;cursor:pointer}
.pr-pk-acts .k{background:#F28C28;color:#1E1B2E;box-shadow:0 3px 0 #A9530A}
.pr-pk-acts .t{background:#4B3FD8;box-shadow:0 3px 0 #2E2690}
.pr-stage{position:relative;z-index:1;margin:10px 10px 0;border-radius:22px;background:#fff;border:2px solid #ECE7F3;box-shadow:0 4px 0 #ECE7F3;overflow:hidden;flex:none}
.pr-stage-art{position:absolute;inset:0;pointer-events:none;overflow:hidden}
.pr-stage-art img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:.14}
.pr-stage-art > span{position:absolute;inset:0;opacity:.2}
.pr-stage .decor{width:100%;height:100%;opacity:.3}
.pr-stage .wm{opacity:.25}
.pr-stage-head{position:relative;display:flex;align-items:center;gap:8px;padding:10px 14px 0;font-size:13px;font-weight:700;color:#3A30B0}
.pr-dot{width:8px;height:8px;border-radius:50%;background:#10B981;box-shadow:0 0 0 3px #D5F2E8}
.pr-stage-head small{margin-right:auto;font-size:12px;font-weight:500;color:#77738A}
.pr-seats{position:relative;direction:ltr;overflow:hidden}
.pr-seats > section{transform:scale(.92);transform-origin:0 0;margin-left:3px}
.pr .seat{color:#1E1B2E}
.pr .nm{color:#1E1B2E;text-shadow:none;font-weight:600}
.pr .co{color:#5E5A6E;text-shadow:none}
.pr .sn{color:#9A94B8;text-shadow:none}
.pr .av{box-shadow:0 0 0 2.5px #fff,0 3px 8px rgba(30,27,46,.18)}
.pr .lv{background:#4B3FD8;border:0;border-radius:5px;height:14px;font-weight:700}
.pr .lv.hi{background:#E8590C}
.pr .mute{background:#1E1B2E}
.pr .emp.t-locked{background:#F1EEFA;color:#9A94B8}
.pr .coin{border-radius:2px;background:linear-gradient(135deg,#93C5FD,#1D4ED8);transform:rotate(45deg) scale(.8)}
.pr-chat{position:relative;z-index:1;flex:1;min-height:0;display:flex;gap:8px;padding:10px 10px 6px}
.pr-msgs{flex:1;min-width:0;display:flex;flex-direction:column;justify-content:flex-end;overflow:hidden;position:relative;-webkit-mask-image:linear-gradient(transparent,#000 36px);mask-image:linear-gradient(transparent,#000 36px)}
.pr .list{gap:8px}
.pr .msg{gap:8px}
.pr .mav{width:32px;height:32px;box-shadow:0 0 0 2px #fff,0 2px 6px rgba(30,27,46,.15)}
.pr .mh{color:#5E5A6E;text-shadow:none;font-size:12px;font-weight:600;gap:4px}
.pr .mb{gap:4px}
.pr .bub{background:#fff;color:#1E1B2E;border:2px solid #ECE7F3;border-radius:16px 6px 16px 16px;box-shadow:0 2px 0 #ECE7F3;-webkit-backdrop-filter:none;backdrop-filter:none;font-size:14px;line-height:21px;padding:7px 12px;max-width:232px}
.pr .bub.s-wings,.pr .bub.s-royal{background:#FFF8E6;border-color:#F5B83D;color:#5A3A00;box-shadow:0 2px 0 #F5D58A}
.pr .bub.s-neon{background:#F1EEFA;border-color:#8B80F0;color:#2E2690;box-shadow:0 2px 0 #C9C2EE}
.pr .bub.s-hearts,.pr .bub.s-fire{background:#FFF1EA;border-color:#FDBA74;color:#8A2E08;box-shadow:0 2px 0 #FDD3B0}
.pr .bub.s-ice{background:#E8F0FF;border-color:#93C5FD;color:#1D4ED8;box-shadow:0 2px 0 #C7DBFF}
.pr .bub.s-first{color:#5A3A00;box-shadow:none}
.pr .sys{background:#F1EEFA;color:#3A30B0;font-size:12.5px;line-height:18px;padding:5px 12px;border-radius:999px;-webkit-backdrop-filter:none;backdrop-filter:none}
.pr .sys.gift{background:#FFF4E8;color:#8A4508}
.pr .at{color:#4B3FD8;font-weight:700}
.pr .annc{background:#F7F5FF;border:2px solid #E3DEF0;border-radius:18px;box-shadow:none;-webkit-backdrop-filter:none;backdrop-filter:none}
.pr .annc p{color:#3F3B52;font-size:12.5px}
.pr .annc b{color:#1E1B2E}
.pr .annc .sh2{background:#4B3FD8}
.pr .annc button{background:#fff;color:#C2410C;border:2px solid #FDE2C4;border-radius:10px}
.pr .blv{background:#4B3FD8;color:#fff;font-style:normal;box-shadow:none;height:16px;font-size:10.5px;border-radius:6px;padding:0 6px 0 16px}
.pr .blv svg{width:18px;height:20px;top:-2px;right:-4px}
.pr .blv.hi{background:#E8590C}
.pr .bsv{background:#0F7B5F;font-style:normal;box-shadow:none}
.pr .bfm{background:#F28C28}
.pr .newp{background:#4B3FD8;border-radius:12px;box-shadow:0 3px 0 #2E2690}
.pr-side{width:78px;flex:none;display:flex;flex-direction:column;justify-content:flex-end;align-items:center;gap:10px;padding-bottom:2px}
.pr-sbtn{display:flex;flex-direction:column;align-items:center;gap:3px;width:72px;padding:8px 4px;box-sizing:border-box;border-radius:16px;border:2px solid #ECE7F3;background:#fff;box-shadow:0 3px 0 #ECE7F3;color:#3A30B0;font:700 11px 'Rubik',sans-serif;cursor:pointer;text-align:center}
.pr-sbtn:active{transform:translateY(2px);box-shadow:0 1px 0 #ECE7F3}
.pr-sbtn svg{width:22px;height:22px}
.pr-sbtn.offer{color:#C2410C;border-color:#FDE2C4;background:#FFF4E8;box-shadow:0 3px 0 #FDE2C4}
.pr-bar{position:relative;z-index:3;display:flex;align-items:center;gap:8px;padding:10px 12px 18px;background:#fff;border-top:2px solid #ECE7F3}
.pr-input{flex:1;min-width:0;height:44px;border-radius:14px;border:2px solid #E3DEF0;background:#F7F5FF;color:#77738A;font:400 14px 'Rubik',sans-serif;display:flex;align-items:center;gap:8px;padding:0 12px;cursor:pointer;box-sizing:border-box}
.pr-input svg{width:18px;height:18px;flex:none}
.pr-ib{width:44px;height:44px;border-radius:14px;border:0;background:#F1EEFA;color:#3A30B0;display:flex;align-items:center;justify-content:center;cursor:pointer;flex:none;padding:0}
.pr-ib svg{width:22px;height:22px}
.pr-ib:active,.pr-gift:active{transform:translateY(2px)}
.pr-hand{background:#4B3FD8;color:#fff;box-shadow:0 3px 0 #2E2690}
.pr-hand.on{background:#10B981;box-shadow:0 3px 0 #0B6B52}
.pr-gift{width:48px;height:44px;border-radius:14px;border:0;background:#F28C28;color:#1E1B2E;display:flex;align-items:center;justify-content:center;cursor:pointer;flex:none;box-shadow:0 3px 0 #A9530A;padding:0}
.pr-gift svg{width:22px;height:22px}
'''
k = t.index('</style>')
t = t[:k] + CSS + t[k:]
open(dst, 'w', encoding='utf-8').write(t)
print('ok')
