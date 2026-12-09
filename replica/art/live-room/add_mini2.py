"""Floating mini-live card, linked to your state in the room (speak / mine / muted / hand)."""
import re, sys

path, bottom = sys.argv[1], int(sys.argv[2])
t = open(path, encoding='utf-8').read()
assert 'lmOn' not in t, 'already has mini'

CSS = '''
/* ===== mini live (C-LiveMini), linked to your state in the room ===== */
.lmw{position:absolute;left:12px;right:12px;z-index:60}
.lm{display:flex;align-items:center;gap:8px;width:100%;box-sizing:border-box;padding:8px 8px 8px 10px;border-radius:20px;background:#fff;border:2px solid #ECE7F3;box-shadow:0 4px 0 #E3DEF0,0 12px 26px rgba(30,27,46,.16);animation:lmIn .35s cubic-bezier(.2,1.3,.4,1);font-family:Rubik,sans-serif}
@keyframes lmIn{from{opacity:0;transform:translateY(14px) scale(.96)}to{opacity:1;transform:none}}
.lm-open{display:flex;align-items:center;gap:10px;flex:1;min-width:0;text-decoration:none;color:#1E1B2E}
.lm-av{position:relative;width:46px;height:46px;flex:none}
.lm-av img{width:46px;height:46px;border-radius:50%;display:block;box-shadow:0 0 0 2.5px #fff,0 0 0 4.5px #E8590C}
.lm-av.talk:after{content:"";position:absolute;inset:-7px;border-radius:50%;border:2.5px solid #34D399;animation:lmRing 1.4s ease-out infinite}
@keyframes lmRing{from{transform:scale(.92);opacity:1}to{transform:scale(1.18);opacity:0}}
.lm-eq{position:absolute;bottom:-3px;left:-3px;display:flex;align-items:flex-end;gap:1.5px;height:16px;padding:2px 4px;border-radius:8px;background:#10B981;border:2px solid #fff;box-sizing:border-box}
.lm-eq b{width:2.5px;border-radius:2px;background:#fff;animation:lmEq .7s ease-in-out infinite}
.lm-eq b:nth-child(1){height:5px;animation-delay:-.2s}.lm-eq b:nth-child(2){height:9px;animation-delay:-.45s}.lm-eq b:nth-child(3){height:6px;animation-delay:-.1s}
@keyframes lmEq{0%,100%{transform:scaleY(.45)}50%{transform:scaleY(1.15)}}
.lm-txt{display:flex;flex-direction:column;gap:2px;min-width:0}
.lm-top{display:flex;align-items:center;gap:6px;min-width:0}
.lm-top b{font:700 14px Rubik,sans-serif;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.lm-live{display:inline-flex;align-items:center;gap:4px;height:17px;padding:0 6px;border-radius:6px;background:#E8590C;color:#fff;font:700 10px Rubik,sans-serif;font-style:normal;letter-spacing:.03em;flex:none}
.lm-live em{width:5px;height:5px;border-radius:50%;background:#fff;animation:lmBl 1.2s ease-in-out infinite}
@keyframes lmBl{50%{opacity:.25}}
.lm-txt small{font:500 12px Rubik,sans-serif;color:#5E5A6E;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.lm-btn{width:38px;height:38px;border-radius:12px;border:0;display:flex;align-items:center;justify-content:center;cursor:pointer;flex:none;padding:0}
.lm-btn:active{transform:translateY(2px)}
.lm-btn svg{width:18px;height:18px;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
.lm-mic{background:#10B981;color:#fff;box-shadow:0 3px 0 #0B6B52}
.lm-mic.off{background:#1E1B2E;box-shadow:0 3px 0 #000}
.lm-hand{background:#FFF4E8;color:#8A4508;box-shadow:0 3px 0 #FDE2C4;font-size:18px}
.lm-x{width:30px;height:30px;border-radius:10px;border:0;background:#F1EEFA;color:#5E5A6E;display:flex;align-items:center;justify-content:center;cursor:pointer;flex:none;padding:0}
.lm-x svg{width:15px;height:15px;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round}
'''
MARK = f'''  <sc-if value="{{{{lmOn}}}}" hint-placeholder-val="{{{{false}}}}">
    <div class="lmw" style="bottom:{bottom}px">
      <div class="lm" role="region" aria-label="الحصة اللايف">
        <a class="lm-open" href="P11-LiveRoom.dc.html" aria-label="ارجع للحصة">
          <span class="{{{{lmAvCls}}}}"><img src="/_blob/7d3cc3dcf3d59fe6e9464b5eaa4eb338" alt=""><sc-if value="{{{{lmTalk}}}}" hint-placeholder-val="{{{{true}}}}"><i class="lm-eq" aria-hidden="true"><b></b><b></b><b></b></i></sc-if></span>
          <span class="lm-txt"><span class="lm-top"><i class="lm-live"><em></em>LIVE</i><b>{{{{lmTitle}}}}</b></span><small>{{{{lmSub}}}}</small></span>
        </a>
        <sc-if value="{{{{lmShowMic}}}}" hint-placeholder-val="{{{{false}}}}"><button class="{{{{lmMicCls}}}}" onClick="{{{{lmToggleMic}}}}" aria-label="{{{{lmMicAria}}}}"><svg viewBox="0 0 24 24"><path d="{{{{lmMicPath}}}}"></path></svg></button></sc-if>
        <sc-if value="{{{{lmShowHand}}}}" hint-placeholder-val="{{{{false}}}}"><button class="lm-btn lm-hand" onClick="{{{{lmLower}}}}" aria-label="نزّل إيدك">✋</button></sc-if>
        <button class="lm-x" onClick="{{{{lmClose}}}}" aria-label="اقفل اللايف المصغّر"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"></path></svg></button>
      </div>
    </div>
  </sc-if>
'''
METHODS = '''  lmRead() {
    let v = null;
    try { v = JSON.parse(localStorage.getItem('papo.liveMini') || 'null'); } catch (e) {}
    if (!v) { try { v = window.top.__papoMini; } catch (e) { v = window.__papoMini; } }
    return v && v.on ? v : null;
  }
  lmClear() { try { localStorage.removeItem('papo.liveMini'); } catch (e) {} try { window.top.__papoMini = null; } catch (e) { window.__papoMini = null; } this.setState({ lmV: null }); }
  lmSet(patch) { const v = Object.assign({}, this.lmRead() || {}, patch); try { localStorage.setItem('papo.liveMini', JSON.stringify(v)); } catch (e) {} try { window.top.__papoMini = v; } catch (e) { window.__papoMini = v; } this.setState({ lmV: v }); }
  lmStart() { this.setState({ lmV: this.lmRead() }); this.lmT = setInterval(() => { const m = this.lmRead(); if (JSON.stringify(m) !== JSON.stringify(this.state.lmV)) this.setState({ lmV: m }); }, 800); }
  lmVals() {
    const v = this.state.lmV || {}, md = v.mode || 'speak';
    const MIC = 'M12 3a3 3 0 0 0-3 3v6a3 3 0 0 0 6 0V6a3 3 0 0 0-3-3M5 11a7 7 0 0 0 14 0M12 18v3';
    const OFF = 'M3 3l18 18M9 9v3a3 3 0 0 0 5 2M15 9.3V6a3 3 0 0 0-6-.6M5 11a7 7 0 0 0 11 5.5M12 18v3';
    const SUB = { speak: 'م. سارة بتتكلم…', mine: 'إنت على المنصة · المايك مفتوح', muted: 'إنت على المنصة · المايك مقفول', hand: 'إيدك مرفوعة · مستني دورك' };
    return {
      lmOn: !!this.state.lmV, lmTitle: v.title || 'حصة لايف', lmSub: SUB[md] || SUB.speak,
      lmTalk: md === 'speak', lmAvCls: 'lm-av' + (md === 'speak' ? ' talk' : ''),
      lmShowMic: md === 'mine' || md === 'muted', lmMicCls: 'lm-btn lm-mic' + (md === 'muted' ? ' off' : ''),
      lmMicAria: md === 'muted' ? 'افتح المايك' : 'اقفل المايك', lmMicPath: md === 'muted' ? OFF : MIC,
      lmToggleMic: () => this.lmSet({ mode: md === 'muted' ? 'mine' : 'muted' }),
      lmShowHand: md === 'hand', lmLower: () => this.lmSet({ mode: 'speak' }),
      lmClose: () => this.lmClear()
    };
  }
'''

k = t.index('</style>'); t = t[:k] + CSS + t[k:]
x = t.index('</x-dc>'); r = t.rindex('</div>', 0, x)
t = t[:r] + MARK + t[r:]
if 'componentDidMount() {' in t:
    t = t.replace('componentDidMount() {', METHODS + '  componentDidMount() { this.lmStart();', 1)
else:
    t = t.replace('  componentWillUnmount() {', METHODS + '  componentDidMount() { this.lmStart(); }\n  componentWillUnmount() {', 1)
assert t.count('componentWillUnmount() {') == 1
t = t.replace('componentWillUnmount() {', 'componentWillUnmount() { clearInterval(this.lmT);', 1)
i = t.index('renderVals()'); m = re.search(r'\n    return \{\n', t[i:]); assert m
pos = i + m.end()
t = t[:pos] + '      ...this.lmVals(),\n' + t[pos:]
open(path, 'w', encoding='utf-8').write(t)
print('ok', path[-20:])
