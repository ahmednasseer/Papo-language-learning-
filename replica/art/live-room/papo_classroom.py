"""Make the live room read as a class: teacher in the middle, a lesson board, less social clutter."""
import re, sys

p = sys.argv[1]
t = open(p, encoding='utf-8').read()


def rep(a, b, n=1):
    global t
    c = t.count(a)
    assert c == n, (a[:80], c)
    t = t.replace(a, b)


# teacher in the middle: 8 seats, host layout (teacher seat is the big one)
rep("{ name: 'حصة A1 · في المطعم', id: '33330', av: 0, theme: 'chat', count: 18, layoutKey: '18-grid', online: 18, hot: 20 }",
    "{ name: 'حصة A1 · في المطعم', id: '33330', av: 0, theme: 'chat', count: 8, layoutKey: '8-host', online: 18, hot: 20 }")
rep("theme: 'chat', bg: null, count: 18, layoutKey: '18-grid',", "theme: 'chat', bg: null, count: 8, layoutKey: '8-host',")

# lesson board (uses the existing pinned announcement)
rep("beauty: true, pinned: '', annDraft: ''", "beauty: true, pinned: 'die Rechnung = الحساب · der Kellner = الجرسون', annDraft: ''")
i = t.index('<sc-if value="{{hasPinned}}" hint-placeholder-val="{{ false }}">\n        <div style="position: absolute; top: 0;')
j = t.index('</sc-if>', i) + len('</sc-if>')
t = t[:i] + t[j:]
BOARD = '''<!-- Lesson board -->
  <sc-if value="{{hasPinned}}" hint-placeholder-val="{{ true }}">
    <div class="pr-board">
      <span class="pr-board-ic" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M3 4h18v12H3zM8 20h8M12 16v4"></path></svg></span>
      <div style="min-width: 0"><small>سبورة الحصة</small><b dir="auto">{{pinned}}</b></div>
    </div>
  </sc-if>

  <!-- Chat -->'''
rep('<!-- Chat -->\n  <section class="pr-chat"', BOARD + '\n  <section class="pr-chat"')

# header: who teaches instead of a room id; likes without the /1000 target
rep('<span><i class="pr-live"><em></em>LIVE</i>المعرف {{room.id}}</span>', '<span><i class="pr-live"><em></em>LIVE</i>مع م. سارة</span>')
rep('{{hot}}/1000</span>', '{{hot}}</span>')

# calmer chat copy: plain bubbles for the seeded and bot lines
for s in [", skin: 'hearts'", ", skin: 'wings'", ", skin: 'ice'", ", skin: 'fire'", ", skin: 'royal'"]:
    rep(s, '', 1)
rep("this.WELCOME ='دي حصة تعليمية على Papo. اتكلم ألماني براحتك واحترم المدرّس وزمايلك، وفريق Papo بيتابع الحصص طول الوقت. لو شفت أي حاجة مش مناسبة بلّغ عنها فورًا.';",
    "this.WELCOME ='اتكلم ألماني براحتك واحترم المدرّسة وزمايلك. لو شفت حاجة مش مناسبة بلّغ عنها.';")

CSS = '''
/* ===== classroom pass ===== */
.pr .co{display:none}
.pr .nm .lv{display:none}
.pr .nm{font-size:11px;max-width:64px}
.pr .seat.big{width:96px}
.pr .seat.big .nm{max-width:96px;font-size:12.5px;font-weight:700;flex-direction:column;gap:2px}
.pr .seat.big .nm:after{content:"المدرّسة";padding:1px 7px;border-radius:6px;background:#F28C28;color:#1E1B2E;font-size:10px;font-weight:700;line-height:14px}
.pr .mh .blv,.pr .mh .bsv,.pr .mh .bfm,.pr .mh .mbadge,.pr .sys .blv{display:none}
.pr .mh{font-size:12px;color:#3A30B0}
.pr .annc{padding:8px 10px}
.pr .annc p{font-size:12px;line-height:18px}
.pr-board{position:relative;z-index:1;display:flex;align-items:center;gap:10px;margin:10px 10px 0;padding:10px 12px;border-radius:18px;background:#1F3B34;color:#F4F1E6;box-shadow:0 4px 0 #6B4A2B;flex:none}
.pr-board-ic{width:34px;height:34px;border-radius:10px;background:rgba(255,255,255,.12);display:flex;align-items:center;justify-content:center;flex:none}
.pr-board-ic svg{width:20px;height:20px;fill:none;stroke:#F4F1E6;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
.pr-board small{display:block;font-size:11px;color:#BFD8CF;font-weight:600}
.pr-board b{display:block;font-size:14px;font-weight:600;line-height:20px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
'''
k = t.index('</style>')
t = t[:k] + CSS + t[k:]
open(p, 'w', encoding='utf-8').write(t)
print('ok')
