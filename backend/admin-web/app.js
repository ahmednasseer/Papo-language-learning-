/* Papo admin dashboard (ADR-0040). Every piece of text goes in through textContent; only the
   trusted Papo icon SVGs (built in from app/assets/icons) use innerHTML. */
(function () {
  "use strict";

  var CFG = window.PAPO_ADMIN_CONFIG || {};
  var ICONS = window.PAPO_ICONS || {};
  var DEMO = window.PAPO_ADMIN_DEMO || null;
  var NF = new Intl.NumberFormat("ar-EG");
  var PCT = new Intl.NumberFormat("ar-EG", { style: "percent", maximumFractionDigits: 0 });
  var DF = new Intl.DateTimeFormat("ar-EG", { day: "numeric", month: "short" });
  var DTF = new Intl.DateTimeFormat("ar-EG", { day: "numeric", month: "short", hour: "numeric", minute: "2-digit" });
  var TOKEN_KEY = "papoAdminToken";
  var state = { token: sessionStorage.getItem(TOKEN_KEY), admin: "", challenge: null, cache: {} };
  var root = document.getElementById("root");

  /* ---------- tiny DOM helpers ---------- */
  function h(tag, attrs, kids) {
    var el = document.createElement(tag);
    if (attrs) Object.keys(attrs).forEach(function (k) {
      var v = attrs[k];
      if (v == null || v === false) return;
      if (k === "class") el.className = v;
      // CSSOM, not the style attribute, so the strict CSP (no 'unsafe-inline') still allows it.
      else if (k === "style") el.style.cssText = v;
      else if (k === "text") el.textContent = v;
      else if (k.indexOf("on") === 0) el.addEventListener(k.slice(2), v);
      else el.setAttribute(k, v === true ? "" : v);
    });
    (Array.isArray(kids) ? kids : kids == null ? [] : [kids]).forEach(function (c) {
      if (c == null || c === false) return;
      el.appendChild(typeof c === "string" || typeof c === "number" ? document.createTextNode(String(c)) : c);
    });
    return el;
  }
  function icon(name, cls) {
    var s = h("span", { class: "icon " + (cls || ""), "aria-hidden": "true" });
    if (ICONS[name]) s.innerHTML = ICONS[name];
    return s;
  }
  function n(x) { return NF.format(Number(x) || 0); }
  function clear(el) { while (el.firstChild) el.removeChild(el.firstChild); return el; }
  function shortId(id) { return id.length > 10 ? id.slice(0, 6) + "…" + id.slice(-3) : id; }
  /** A Latin id inside an Arabic sentence, isolated so it never flips the punctuation («اتجاه الواجهة»). */
  function isoId(id) { return "\u2068" + shortId(id) + "\u2069"; }
  function hue(id) { var x = 0; for (var i = 0; i < id.length; i++) x = (x * 31 + id.charCodeAt(i)) % 360; return x; }
  function avatar(id) { return h("span", { class: "avatar av" + (hue(id) % 5), "aria-hidden": "true", text: id.slice(0, 2).toUpperCase() }); }
  function rid() { return (crypto.randomUUID ? crypto.randomUUID() : Date.now().toString(16) + Math.random().toString(16).slice(2)).replace(/[^A-Za-z0-9-]/g, ""); }
  function dayLabel(iso) { return iso ? DF.format(new Date(iso + "T12:00:00Z")) : "—"; }
  function relDay(iso, today) {
    if (!iso) return "ما اتعلمش لسه";
    var d = Math.round((Date.parse(today) - Date.parse(iso)) / 86400000);
    return d <= 0 ? "النهارده" : d === 1 ? "إمبارح" : "من " + n(d) + " يوم";
  }

  /* ---------- feedback: toast, dialog, celebration («رد في لحظتها»، «قمة ونهاية حلوة») ---------- */
  function toast(text, bad, action) {
    var t = h("div", { class: "toast" + (bad ? " bad" : "") }, [icon(bad ? "cross_circle" : "check_circle", "sm"), h("span", { style: "flex:1", text: text }),
      action ? h("button", { class: "toast-action", type: "button", onclick: function () { t.remove(); action.fn(); }, text: action.label }) : null]);
    document.getElementById("toasts").appendChild(t);
    // The timer pauses while the pointer or focus is on the toast, so «تراجع» is never missed.
    var life = action ? 10000 : 3600, timer = setTimeout(function () { t.remove(); }, life);
    var pause = function () { clearTimeout(timer); }, resume = function () { timer = setTimeout(function () { t.remove(); }, 4000); };
    t.addEventListener("mouseenter", pause); t.addEventListener("focusin", pause);
    t.addEventListener("mouseleave", resume); t.addEventListener("focusout", resume);
  }
  function celebrate() {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    var c = h("div", { class: "celebrate", "aria-hidden": "true" });
    var colors = ["var(--brand)", "var(--reward)", "var(--ok)", "var(--gem)", "var(--brand-ring)"];
    for (var i = 0; i < 36; i++) {
      c.appendChild(h("i", { style: "right:" + Math.random() * 100 + "%;background:" + colors[i % 5] + ";animation-delay:" + Math.random() * 300 + "ms" }));
    }
    document.body.appendChild(c);
    setTimeout(function () { c.remove(); }, 1600);
  }
  /** A confirm that says the exact impact; resolves true/false. */
  function confirmBox(o) {
    var dlg = document.getElementById("dialog");
    return new Promise(function (resolve) {
      var extra = o.body ? o.body() : null;
      clear(dlg).appendChild(h("form", { class: "dlg", method: "dialog" }, [
        h("div", { class: "art", style: "background:" + (o.danger ? "var(--bad-bg)" : "var(--brand-soft)") }, icon(o.icon || "help", "lg")),
        h("h3", { id: "dlgTitle", text: o.title }),
        o.text ? h("p", { text: o.text }) : null,
        o.impact ? h("div", { class: "impact", text: o.impact }) : null,
        extra,
        h("div", { class: "row" }, [
          h("button", { class: "btn ghost", value: "no", type: "submit", text: "رجوع" }),
          h("button", { class: "btn " + (o.danger ? "danger" : "primary"), value: "yes", type: "submit", text: o.ok })
        ])
      ]));
      var yes = dlg.querySelector("button[value=yes]");
      if (extra && extra.valid) { var sync = function () { yes.disabled = !extra.valid(); }; dlg.addEventListener("input", sync); sync(); }
      dlg.onclose = function () { resolve(dlg.returnValue === "yes" ? (extra && extra.value !== undefined ? { value: extra.value } : true) : false); };
      dlg.returnValue = "";
      dlg.showModal();
      // A dangerous action never sits behind one Enter: focus goes to the field, else to «رجوع».
      var first = dlg.querySelector("textarea,input") || dlg.querySelector(o.danger ? "button[value=no]" : "button[value=yes]");
      if (first) first.focus();
    });
  }
  function busy(btn, on) {
    if (!btn) return;
    btn.disabled = on;
    if (on) { btn.dataset.label = btn.textContent; clear(btn).appendChild(h("span", { class: "spin", "aria-hidden": "true" })); btn.appendChild(h("span", { class: "sr-only", text: "بيحمّل" })); }
    else if (btn.dataset.label) { btn.textContent = btn.dataset.label; }
  }

  /* ---------- auth: the dashboard's own Cognito pool (ADR-0038) ---------- */
  async function cognito(target, body) {
    var r = await fetch("https://cognito-idp." + CFG.region + ".amazonaws.com/", {
      method: "POST",
      headers: { "content-type": "application/x-amz-json-1.1", "x-amz-target": "AWSCognitoIdentityProviderService." + target },
      body: JSON.stringify(body)
    });
    var j = await r.json().catch(function () { return {}; });
    if (!r.ok) { var e = new Error(j.message || "login_failed"); e.type = j.__type || ""; throw e; }
    return j;
  }
  function tokenExpired(t) {
    try { return JSON.parse(atob(t.split(".")[1].replace(/-/g, "+").replace(/_/g, "/"))).exp * 1000 < Date.now() + 30000; } catch (e) { return true; }
  }
  function signedIn(res) {
    state.token = res.AuthenticationResult.IdToken;
    sessionStorage.setItem(TOKEN_KEY, state.token);
    location.hash = location.hash || "#/overview";
    boot();
  }
  function logout(msg) {
    state.token = null; sessionStorage.removeItem(TOKEN_KEY); state.cache = {};
    renderLogin(msg);
  }

  function authFrame(title, sub, form) {
    return h("main", { class: "auth" }, h("div", { class: "auth-card" }, [
      h("div", { class: "auth-logo" }, [h("span", { class: "bubble", "aria-hidden": "true" }, [h("i"), h("i")]), h("div", null, [h("h1", { text: title }), h("div", { class: "muted", text: sub })])]),
      form
    ]));
  }
  function renderLogin(msg) {
    var err = h("div", { class: "field-error", role: "alert", text: msg || "" });
    var user = h("input", { id: "user", autocomplete: "username", required: true, autocapitalize: "off", spellcheck: "false", class: "ltr" });
    var pass = h("input", { id: "pass", type: "password", autocomplete: "current-password", required: true, class: "ltr" });
    var btn = h("button", { class: "btn primary", type: "submit", text: "دخول" });
    var form = h("form", { onsubmit: async function (ev) {
      ev.preventDefault(); err.textContent = ""; busy(btn, true);
      try {
        if (DEMO) {
          if (location.search.indexOf("newpass") >= 0) { state.challenge = { user: "demo", session: "demo" }; renderNewPassword(); return; }
          signedIn({ AuthenticationResult: { IdToken: "demo" } }); return;
        }
        var r = await cognito("InitiateAuth", { AuthFlow: "USER_PASSWORD_AUTH", ClientId: CFG.clientId, AuthParameters: { USERNAME: user.value.trim(), PASSWORD: pass.value } });
        pass.value = "";
        if (r.ChallengeName === "NEW_PASSWORD_REQUIRED") { state.challenge = { user: user.value.trim(), session: r.Session }; renderNewPassword(); return; }
        if (!r.AuthenticationResult) throw new Error(r.ChallengeName || "login_failed");
        signedIn(r);
      } catch (e) {
        busy(btn, false);
        err.textContent = e instanceof TypeError ? "مفيش اتصال. اتأكد من النت وجرّب تاني." : e.type === "TooManyRequestsException" || e.type === "LimitExceededException" ? "محاولات كتير. استنى شوية وجرب تاني." : "الـ id أو الباسورد مش مظبوطين.";
        pass.focus();
      }
    } }, [h("label", { for: "user", text: "اسم الدخول" }), user, h("label", { for: "pass", text: "الباسورد" }), pass, err, btn]);
    clear(root).appendChild(authFrame("لوحة إدارة Papo", "للفريق بس", form));
    user.focus();
  }
  function renderNewPassword() {
    var rules = [
      { t: "12 حرف أو أكتر", f: function (v) { return v.length >= 12; } },
      { t: "حرف إنجليزي كبير", f: function (v) { return /[A-Z]/.test(v); } },
      { t: "حرف إنجليزي صغير", f: function (v) { return /[a-z]/.test(v); } },
      { t: "رقم", f: function (v) { return /[0-9]/.test(v); } },
      { t: "رمز زي ! أو @ أو مسافة", f: function (v) { return /[^A-Za-z0-9]/.test(v); } }
    ];
    var list = h("ul", { class: "pw-rules", "aria-label": "شروط الباسورد" }, rules.map(function (r) { return h("li", null, [h("span", { text: r.t }), h("span", { class: "sr-only", text: "، لسه" })]); }));
    var p1 = h("input", { id: "np1", type: "password", autocomplete: "new-password", required: true, class: "ltr", "aria-describedby": "pwr" });
    var p2 = h("input", { id: "np2", type: "password", autocomplete: "new-password", required: true, class: "ltr" });
    var err = h("div", { class: "field-error", role: "alert" });
    var btn = h("button", { class: "btn primary", type: "submit", text: "احفظ وادخل", disabled: true });
    function check() {
      var ok = true;
      rules.forEach(function (r, i) { var m = r.f(p1.value), li = list.children[i]; li.classList.toggle("met", m); li.lastChild.textContent = m ? "، اتحقق" : "، لسه"; ok = ok && m; });
      btn.disabled = !(ok && p1.value === p2.value);
      err.textContent = p2.value && p1.value !== p2.value ? "الباسوردين مش زي بعض." : "";
    }
    p1.addEventListener("input", check); p2.addEventListener("input", check);
    list.id = "pwr";
    var form = h("form", { onsubmit: async function (ev) {
      ev.preventDefault(); busy(btn, true);
      try {
        var r = DEMO ? { AuthenticationResult: { IdToken: "demo" } } : await cognito("RespondToAuthChallenge", { ChallengeName: "NEW_PASSWORD_REQUIRED", ClientId: CFG.clientId, Session: state.challenge.session, ChallengeResponses: { USERNAME: state.challenge.user, NEW_PASSWORD: p1.value } });
        p1.value = p2.value = "";
        celebrate(); signedIn(r);
      } catch (e) { busy(btn, false); err.textContent = "الباسورد ده مش مقبول. جرّب واحد تاني بنفس الشروط."; }
    } }, [h("label", { for: "np1", text: "الباسورد الجديد" }), p1, list, h("label", { for: "np2", text: "اكتبه تاني" }), p2, err, btn]);
    clear(root).appendChild(authFrame("اختار باسوردك", "أول دخول: الباسورد المؤقت لازم يتغير", form));
    p1.focus();
  }

  /* ---------- API ---------- */
  async function api(route, body) {
    var res = await call(route, body);
    if (res.status === 403) { var f = new Error("forbidden"); f.forbidden = true; throw f; }
    return res;
  }
  async function call(route, body) {
    if (DEMO) return DEMO(route, body || {});
    if (!state.token || tokenExpired(state.token)) { logout("الجلسة خلصت. ادخل تاني."); throw new Error("expired"); }
    var r;
    try {
      r = await fetch("/admin/" + route, { method: "POST", headers: { "content-type": "application/json", authorization: "Bearer " + state.token }, body: JSON.stringify(body || {}) });
    } catch (e) { var off = new Error("offline"); off.offline = true; throw off; }
    if (r.status === 401) { logout("الجلسة خلصت. ادخل تاني."); throw new Error("expired"); }
    var j = await r.json().catch(function () { return {}; });
    return { status: r.status, body: j };
  }

  /* ---------- shell and routing ---------- */
  var NAV = [
    { id: "overview", label: "النظرة العامة", icon: "home" },
    { id: "learners", label: "المتعلمين", icon: "me" },
    { id: "teachers", label: "المدرسين", icon: "teacher", badge: "pendingTeachers" },
    { id: "content", label: "المنهج", icon: "book" },
    { id: "classes", label: "حصص اللايف", icon: "live" },
    { id: "reports", label: "البلاغات", icon: "flag" }
  ];
  var shell = null;

  function buildShell() {
    var side = h("nav", { class: "side", "aria-label": "أقسام اللوحة" });
    side.appendChild(h("div", { class: "logo" }, [h("span", { class: "bubble", "aria-hidden": "true" }, [h("i"), h("i")]), "Papo Admin"]));
    NAV.forEach(function (item) {
      side.appendChild(h("a", { class: "nav-item", href: "#/" + item.id, "data-nav": item.id }, [icon(item.icon), h("span", { text: item.label }), h("span", { class: "badge brand", "data-badge": item.badge || "", hidden: true })]));
    });
    var themeBtn = h("button", { class: "nav-item", type: "button", onclick: function () { setTheme(document.documentElement.dataset.theme === "dark" ? "light" : "dark"); } }, [icon("sun"), h("span", { text: "الوضع الفاتح / الغامق" })]);
    side.appendChild(h("div", { class: "foot" }, [
      themeBtn,
      h("div", { class: "who" }, [avatar(state.admin || "ad"), h("span", { text: state.admin || "admin" }), h("span", { style: "flex:1" }),
        h("button", { class: "btn ghost", type: "button", onclick: function () { logout(); }, text: "خروج" })])
    ]));
    var title = h("h1", { id: "pageTitle" });
    var menu = h("button", { class: "btn icon-only ghost menu", type: "button", "aria-label": "القايمة", "aria-expanded": "false", onclick: function () { var o = side.classList.toggle("open"); menu.setAttribute("aria-expanded", String(o)); } }, h("span", { class: "burger", "aria-hidden": "true" }, [h("i"), h("i"), h("i")]));
    var refresh = h("button", { class: "btn ghost", type: "button", onclick: function () { state.cache = {}; route(); } }, [icon("replay", "sm"), "تحديث"]);
    var page = h("div", { class: "page", id: "page", tabindex: "-1" });
    var main = h("div", { class: "main" }, [h("header", { class: "top" }, [menu, title, h("span", { class: "spacer" }), refresh]), h("main", null, page)]);
    clear(root).appendChild(h("div", { class: "shell" }, [side, main]));
    shell = { side: side, title: title, page: page };
  }
  function setTheme(t) { document.documentElement.dataset.theme = t; localStorage.setItem("papoAdminTheme", t); }
  function setBadge(key, count) {
    var el = shell && shell.side.querySelector('[data-badge="' + key + '"]');
    if (!el) return;
    el.hidden = !count; el.textContent = n(count);
  }

  async function route() {
    if (!shell) return;
    var parts = (location.hash || "#/overview").slice(2).split("/");
    var id = parts[0] || "overview";
    var arg = decodeURIComponent(parts.slice(1).join("/"));
    var nav = NAV.filter(function (x) { return x.id === id; })[0] || NAV[0];
    shell.side.classList.remove("open");
    if (state.closeDrawer && !(nav.id === "learners" && arg)) state.closeDrawer();
    shell.side.querySelectorAll("[data-nav]").forEach(function (a) { a.setAttribute("aria-current", a.dataset.nav === nav.id ? "page" : "false"); });
    shell.title.textContent = nav.label;
    document.title = nav.label + " · Papo Admin";
    var page = clear(shell.page);
    page.appendChild(skeleton());
    try {
      await PAGES[nav.id](page, arg);
    } catch (e) {
      if (e.message === "expired") return;
      if (e.forbidden) { clear(page).appendChild(emptyState("lock", "مفيش صلاحية", "حسابك ما يقدرش يفتح الجزء ده. كلّم صاحب المشروع لو محتاجه.")); return; }
      clear(page).appendChild(emptyState(e.offline ? "cross_circle" : "help", e.offline ? "مفيش اتصال" : "حصلت مشكلة", e.offline ? "اتأكد من النت وجرّب تاني." : "ما قدرناش نجيب البيانات دلوقتي.", "جرّب تاني", route));
    }
    if (!state.closeDrawer) page.focus({ preventScroll: true });
  }
  function skeleton() {
    return h("div", { "aria-label": "بيحمّل", role: "progressbar" }, [
      h("div", { class: "sk", style: "height:140px;margin-bottom:24px" }),
      h("div", { class: "kpis" }, [0, 1, 2, 3].map(function () { return h("div", { class: "sk", style: "height:128px" }); }))
    ]);
  }
  function emptyState(ic, title, text, action, onAction) {
    return h("div", { class: "empty card" }, [h("div", { class: "art" }, icon(ic)), h("h3", { text: title }), h("p", { text: text }),
      action ? h("button", { class: "btn primary", type: "button", onclick: onAction, text: action }) : null]);
  }

  /* ---------- charts («الأرقام بتحكي») ---------- */
  var SVGNS = "http://www.w3.org/2000/svg";
  function s(tag, attrs) { var el = document.createElementNS(SVGNS, tag); Object.keys(attrs || {}).forEach(function (k) { el.setAttribute(k, attrs[k]); }); return el; }
  function spark(values) {
    var w = 96, hgt = 28, max = Math.max.apply(null, values.concat([1]));
    var pts = values.map(function (v, i) { return (w - (i / Math.max(1, values.length - 1)) * w).toFixed(1) + "," + (hgt - 3 - (v / max) * (hgt - 6)).toFixed(1); });
    var svg = s("svg", { class: "spark", viewBox: "0 0 96 28", "aria-hidden": "true" });
    svg.appendChild(s("polyline", { points: pts.join(" "), fill: "none", stroke: "var(--brand)", "stroke-width": "2.5", "stroke-linecap": "round", "stroke-linejoin": "round" }));
    return svg;
  }
  function areaChart(series, label) {
    var W = 720, H = 240, P = { t: 16, r: 44, b: 32, l: 16 };
    var max = Math.max.apply(null, series.map(function (d) { return d.count; }).concat([4]));
    max = Math.ceil(max / 4) * 4;
    var x = function (i) { return W - P.r - (i / (series.length - 1)) * (W - P.l - P.r); };
    var y = function (v) { return H - P.b - (v / max) * (H - P.t - P.b); };
    var wrap = h("div", { style: "position:relative" });
    var svg = s("svg", { class: "chart", viewBox: "0 0 " + W + " " + H, role: "img", "aria-label": label });
    var defs = s("defs"); var g = s("linearGradient", { id: "areaFill", x1: "0", x2: "0", y1: "0", y2: "1" });
    g.appendChild(s("stop", { offset: "0%", "stop-color": "var(--brand)", "stop-opacity": ".28" }));
    g.appendChild(s("stop", { offset: "100%", "stop-color": "var(--brand)", "stop-opacity": "0" }));
    defs.appendChild(g); svg.appendChild(defs);
    for (var k = 0; k <= 4; k++) {
      var v = (max / 4) * k;
      svg.appendChild(s("line", { class: "grid-line", x1: P.l, x2: W - P.r, y1: y(v), y2: y(v) }));
      var t = s("text", { class: "axis", x: W - 4, y: y(v) + 4, "text-anchor": "end" }); t.textContent = n(v); svg.appendChild(t);
    }
    var line = series.map(function (d, i) { return (i ? "L" : "M") + x(i).toFixed(1) + " " + y(d.count).toFixed(1); }).join(" ");
    svg.appendChild(s("path", { class: "area", d: line + " L" + x(series.length - 1) + " " + y(0) + " L" + x(0) + " " + y(0) + " Z" }));
    svg.appendChild(s("path", { class: "line", d: line }));
    var tip = h("div", { class: "chart-tip", hidden: true });
    series.forEach(function (d, i) {
      if ((series.length - 1 - i) % 2 === 0) { var lab = s("text", { class: "axis", x: x(i), y: H - 8, "text-anchor": "middle" }); lab.textContent = dayLabel(d.day); svg.appendChild(lab); }
      var dot = s("circle", { class: "dot", cx: x(i), cy: y(d.count), r: 4 });
      var hit = s("rect", { class: "hit", x: x(i) - 18, y: P.t, width: 36, height: H - P.t - P.b, tabindex: "0", role: "img", "aria-label": dayLabel(d.day) + ": " + n(d.count) + " درس" });
      function on() { dot.setAttribute("r", 7); tip.hidden = false; tip.textContent = dayLabel(d.day) + " · " + n(d.count) + " درس"; tip.style.left = (x(i) / W * 100) + "%"; tip.style.top = (y(d.count) / H * 100) + "%"; }
      function off() { dot.setAttribute("r", 4); tip.hidden = true; }
      hit.addEventListener("mouseenter", on); hit.addEventListener("focus", on); hit.addEventListener("mouseleave", off); hit.addEventListener("blur", off);
      svg.appendChild(dot); svg.appendChild(hit);
    });
    wrap.appendChild(svg); wrap.appendChild(tip);
    return wrap;
  }
  function trend(now, before, unit) {
    if (!before && !now) return h("span", { class: "trend flat", text: "زي الأسبوع اللي فات" });
    if (!before) return h("span", { class: "trend up" }, [icon("bolt", "sm"), "جديد" + (unit || "")]);
    var d = (now - before) / before;
    var cls = d > 0.02 ? "up" : d < -0.02 ? "down" : "flat";
    return h("span", { class: "trend " + cls }, [h("span", { "aria-hidden": "true", text: cls === "up" ? "▲" : cls === "down" ? "▼" : "■" }), PCT.format(Math.abs(d)) + (cls === "up" ? " أكتر" : cls === "down" ? " أقل" : "") + " من الأسبوع اللي فات"]);
  }
  function kpi(o) {
    return h(o.href ? "a" : "div", { class: "card kpi" + (o.href ? "" : " static"), href: o.href || null }, [
      h("div", { class: "head" }, [h("span", { class: "chip", style: "background:" + o.bg }, icon(o.icon)), h("span", { text: o.label })]),
      h("div", { class: "value-row" }, [h("div", { class: "value num", text: n(o.value) }), o.spark ? spark(o.spark) : null]),
      h("div", { class: "foot" }, [o.trend || h("span", { class: "muted", text: o.sub || "" })])
    ]);
  }

  /* ---------- pages ---------- */
  var PAGES = {};

  PAGES.overview = async function (page) {
    var r = await api("overview");
    var o = r.body;
    setBadge("pendingTeachers", o.teachers.pending);
    var todo = o.teachers.pending + o.reports.last7d;
    var hour = new Date().getHours();
    var hello = hour < 12 ? "صباح الخير" : hour < 18 ? "أهلًا" : "مساء الخير";
    var heroKids = [
      h("div", null, [
        h("h2", { text: hello + "، " + (state.admin || "") }),
        h("p", { text: todo ? "فيه " + n(todo) + " حاجة مستنياك النهارده." : "مفيش حاجة مستنياك. Papo شغال تمام." }),
        todo ? h("div", { class: "todo" }, [
          o.teachers.pending ? h("a", { class: "btn", href: "#/teachers" }, [icon("teacher", "sm"), n(o.teachers.pending) + " طلب مدرّس"]) : null,
          o.reports.last7d ? h("a", { class: "btn", href: "#/reports" }, [icon("flag", "sm"), n(o.reports.last7d) + " بلاغ الأسبوع ده"]) : null
        ]) : h("div", { class: "done" }, [icon("check_circle"), "كله متراجع"])
      ]),
      h("div", { style: "text-align:center;position:relative;z-index:1" }, [h("div", { class: "big num", text: n(o.learners.activeToday) }), h("div", { text: "متعلم اتعلم النهارده" }), h("div", { class: "hero-sub", text: "إمبارح " + n(o.learners.activeYesterday || 0) })])
    ];
    var spk = o.lessons.byDay.map(function (d) { return d.count; });
    clear(page).append(
      h("section", { class: "hero", "aria-label": "الملخص" }, heroKids),
      h("section", { class: "kpis", "aria-label": "أهم الأرقام" }, [
        kpi({ label: "كل المتعلمين", value: o.learners.total, icon: "me", bg: "var(--brand-soft)", href: "#/learners", sub: "+" + n(o.learners.new7d) + " جداد الأسبوع ده" }),
        kpi({ label: "نشطين آخر 7 أيام", value: o.learners.active7d, icon: "flame", bg: "var(--reward-soft)", href: "#/learners", trend: trend(o.learners.active7d, o.learners.active7dBefore) }),
        kpi({ label: "دروس خلصت آخر 7 أيام", value: o.lessons.last7d, icon: "book", bg: "var(--ok-bg)", trend: trend(o.lessons.last7d, o.lessons.prev7d), spark: spk.slice(7) }),
        kpi({ label: "جواهر في محافظ الناس", value: o.gems.inWallets, icon: "gem", bg: "var(--gem-soft)", href: "#/learners", sub: n(o.gems.bought) + " مشتراة · " + n(o.gems.granted30d) + " من الفريق" })
      ]),
      h("section", { class: "grid2" }, [
        h("div", { class: "card panel" }, [
          h("div", { class: "panel-head" }, [icon("calendar"), h("h3", { text: "الدروس اللي خلصت آخر 14 يوم" }), h("span", { class: "spacer" }), h("span", { class: "badge", text: n(o.lessons.last7d + o.lessons.prev7d) + " درس" })]),
          o.lessons.last7d + o.lessons.prev7d ? areaChart(o.lessons.byDay, "الدروس اللي خلصت كل يوم آخر 14 يوم") : emptyInline("chart", "لسه مفيش دروس اتسجلت.")
        ]),
        h("div", { class: "card panel" }, [
          h("div", { class: "panel-head" }, [icon("ai"), h("h3", { text: "Papo AI النهارده" })]),
          h("div", { class: "num", style: "font-size:34px", text: n(o.aiTurns.today) }),
          h("div", { class: "muted", text: "رد من " + n(2000) + " في اليوم (السقف)" }),
          h("div", { class: "meter", role: "meter", "aria-valuemin": "0", "aria-valuemax": "2000", "aria-valuenow": String(o.aiTurns.today), "aria-label": "استخدام Papo AI من السقف اليومي" }, h("span", { style: "width:" + Math.min(100, o.aiTurns.today / 20) + "%" })),
          h("div", { class: "stat-row" }, [h("span", { class: "label", text: "إمبارح" }), h("span", { class: "num", text: n(o.aiTurns.yesterday) })]),
          h("div", { class: "stat-row" }, [h("span", { class: "label", text: "حصص جاية" }), h("a", { class: "num link", href: "#/classes", text: n(o.classes.upcoming) })]),
          h("div", { class: "stat-row" }, [h("span", { class: "label", text: "مدرسين متوافق عليهم" }), h("a", { class: "num link", href: "#/teachers", text: n(o.teachers.approved) })])
        ])
      ]),
      o.pendingTeachers && o.pendingTeachers.length ? h("section", { class: "card panel" }, [
        h("div", { class: "panel-head" }, [icon("teacher"), h("h3", { text: "مدرسين مستنيين ردّك" }), h("span", { class: "spacer" }), h("a", { class: "btn ghost", href: "#/teachers", text: "كلهم" })]),
        h("div", null, o.pendingTeachers.map(function (a) {
          return h("a", { class: "stat-row", href: "#/teachers", style: "color:inherit;text-decoration:none" }, [avatar(a.userId), h("span", { class: "label" }, [h("strong", { text: a.name }), h("div", { class: "muted", text: (a.levels || "") + " · " + (a.certificate || "") })]), h("span", { class: "muted", text: relDay(a.appliedAt.slice(0, 10), o.today) })]);
        }))
      ]) : null
    );
  };
  function emptyInline(ic, text) { return h("div", { class: "empty", style: "padding:32px" }, [h("div", { class: "art" }, icon(ic === "chart" ? "calendar" : ic)), h("p", { text: text })]); }

  /* Learners: search, filters, sortable table, detail drawer */
  PAGES.learners = async function (page, arg) {
    var r = await api("learners");
    var all = r.body.learners || [];
    var today = new Date().toISOString().slice(0, 10);
    var ui = { q: "", f: "all", sort: "lastActive", dir: -1, pageN: 0 };
    var FILTERS = [
      { id: "all", label: "الكل", f: function () { return true; } },
      { id: "today", label: "اتعلموا النهارده", f: function (l) { return l.lastActive === today; } },
      { id: "new", label: "جداد الأسبوع ده", f: function (l) { return l.firstActive && Date.parse(today) - Date.parse(l.firstActive) < 7 * 86400000; } },
      { id: "plus", label: "Plus", f: function (l) { return l.plus; } },
      { id: "idle", label: "غايبين 7 أيام+", f: function (l) { return !l.lastActive || Date.parse(today) - Date.parse(l.lastActive) >= 7 * 86400000; } }
    ];
    var search = h("input", { type: "search", placeholder: "دوّر برقم المتعلم", "aria-label": "دوّر برقم المتعلم" });
    var chips = h("div", { class: "chips", role: "group", "aria-label": "فلتر" });
    var body = h("tbody");
    var pager = h("div", { class: "pager" });
    var COLS = [["userId", "المتعلم"], ["lastActive", "آخر مرة"], ["streak", "السلسلة"], ["xp", "XP"], ["gems", "الجواهر"], ["daysActive", "أيام التعلم"]];
    var head = h("tr", null, COLS.map(function (c) {
      return h("th", { scope: "col", "aria-sort": "none", "data-col": c[0] }, h("button", { type: "button", onclick: function () { ui.dir = ui.sort === c[0] ? -ui.dir : -1; ui.sort = c[0]; draw(); }, text: c[1] }));
    }));
    function rows() {
      var q = ui.q.trim();
      var f = FILTERS.filter(function (x) { return x.id === ui.f; })[0].f;
      return all.filter(function (l) { return f(l) && (!q || l.userId.indexOf(q) >= 0); }).sort(function (a, b) {
        var x = a[ui.sort], y = b[ui.sort];
        return (x == null ? -Infinity : x) > (y == null ? -Infinity : y) ? ui.dir : (x == null ? -Infinity : x) < (y == null ? -Infinity : y) ? -ui.dir : 0;
      });
    }
    function draw() {
      clear(chips);
      FILTERS.forEach(function (x) {
        var count = all.filter(x.f).length;
        chips.appendChild(h("button", { class: "chip-btn", type: "button", "aria-pressed": String(ui.f === x.id), onclick: function () { ui.f = x.id; ui.pageN = 0; draw(); } }, [x.label, h("span", { class: "badge", text: n(count) })]));
      });
      head.querySelectorAll("th").forEach(function (th) { th.setAttribute("aria-sort", th.dataset.col === ui.sort ? (ui.dir > 0 ? "ascending" : "descending") : "none"); });
      var list = rows(), per = 25, pages = Math.max(1, Math.ceil(list.length / per));
      ui.pageN = Math.min(ui.pageN, pages - 1);
      clear(body);
      if (!list.length) {
        body.appendChild(h("tr", null, h("td", { colspan: "6" }, emptyInline("search", all.length ? "مفيش متعلم بالبحث أو الفلتر ده." : "لسه مفيش متعلمين. أول ما حد يخلّص درس هيظهر هنا."))));
      }
      list.slice(ui.pageN * per, ui.pageN * per + per).forEach(function (l) {
        var tr = h("tr", { tabindex: "0", "aria-label": "افتح " + l.userId, onclick: function () { goLearner(l.userId, today); }, onkeydown: function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); goLearner(l.userId, today); } } }, [
          h("td", null, h("div", { class: "id-cell" }, [avatar(l.userId), h("span", { class: "mono", text: shortId(l.userId) }), l.plus ? h("span", { class: "badge brand", text: "Plus" }) : null])),
          h("td", { text: relDay(l.lastActive, today) }),
          h("td", null, l.streak ? h("span", { class: "badge reward" }, [icon("flame", "sm"), n(l.streak)]) : h("span", { class: "muted", text: "—" })),
          h("td", { class: "num", text: n(l.xp) }),
          h("td", null, h("span", { class: "badge gem" }, [icon("gem", "sm"), n(l.gems)])),
          h("td", { class: "num", text: n(l.daysActive) })
        ]);
        body.appendChild(tr);
      });
      clear(pager).append(
        h("span", { class: "muted", text: n(list.length) + " متعلم" }),
        h("div", { class: "chips" }, [
          h("button", { class: "btn", type: "button", disabled: ui.pageN === 0, onclick: function () { ui.pageN--; draw(); }, text: "السابق" }),
          h("span", { class: "badge", text: n(ui.pageN + 1) + " / " + n(pages) }),
          h("button", { class: "btn", type: "button", disabled: ui.pageN >= pages - 1, onclick: function () { ui.pageN++; draw(); }, text: "التالي" })
        ])
      );
    }
    var t;
    search.addEventListener("input", function () { clearTimeout(t); t = setTimeout(function () { ui.q = search.value; ui.pageN = 0; draw(); }, 120); });
    clear(page).append(
      h("div", { class: "toolbar" }, [h("div", { class: "search" }, [icon("search", "sm"), search]), chips]),
      h("div", { class: "card table-wrap" }, [h("table", null, [h("caption", { class: "sr-only", text: "المتعلمين" }), h("thead", null, head), body]), pager])
    );
    draw();
    if (arg) await openLearner(arg, today);
  };

  var EVENTS = {
    lesson_completed: ["خلّص درس", "book", "var(--ok-bg)"], exercise_answered: ["جاوب تمرين", "check", "var(--locked)"], story_completed: ["خلّص قصة", "stories", "var(--reward-soft)"],
    chest_opened: ["فتح صندوق", "chest_open", "var(--reward-soft)"], shop_purchase_requested: ["اشترى من المتجر", "gift", "var(--gem-soft)"], assessment_finished: ["خلّص اختبار المستوى", "goethe", "var(--ok-bg)"],
    gems_purchased: ["اشترى جواهر", "gem", "var(--gem-soft)"], gems_granted: ["الفريق ضاف جواهر", "plus", "var(--gem-soft)"], gems_deducted: ["الفريق خصم جواهر", "minus", "var(--bad-bg)"],
    gift_sent: ["بعت هدية في لايف", "gift", "var(--reward-soft)"], class_booked: ["حجز حصة", "live", "var(--brand-soft)"], class_cancelled: ["لغى حجز", "close", "var(--locked)"],
    ai_day_unlocked: ["فتح يوم كلام", "ai", "var(--brand-soft)"], plus_month_granted: ["اشترك Plus", "plus_badge", "var(--brand-soft)"], parent_consent_given: ["موافقة ولي أمر", "family", "var(--ok-bg)"]
  };
  /** Side panel: focus stays inside while open and goes back where it came from («فحص قبل التسليم»). */
  function openDrawer(id, label, title, onClose) {
    if (state.closeDrawer) state.closeDrawer();
    var back = document.activeElement;
    var scrim = h("div", { class: "scrim", onclick: close });
    var panel = h("aside", { class: "drawer", role: "dialog", "aria-modal": "true", "aria-label": label });
    var bodyEl = h("div", { class: "drawer-body" }, [h("div", { class: "sk", style: "height:120px" }), h("div", { class: "sk", style: "height:220px" })]);
    panel.append(h("div", { class: "drawer-head" }, [avatar(id), h("h3", { class: title ? "" : "mono", text: title || shortId(id) }),
      h("button", { class: "btn ghost", type: "button", onclick: function () { navigator.clipboard && navigator.clipboard.writeText(id).then(function () { toast("الرقم اتنسخ"); }); } }, [icon("export", "sm"), "انسخ الرقم"]),
      h("button", { class: "btn icon-only ghost", type: "button", "aria-label": "اقفل", onclick: close }, icon("close"))]), bodyEl);
    document.body.append(scrim, panel);
    function close() {
      scrim.remove(); panel.remove(); state.closeDrawer = null; document.removeEventListener("keydown", keys);
      if (onClose) onClose();
      if (back && document.contains(back)) back.focus();
    }
    function keys(e) {
      if (e.key === "Escape" && !document.getElementById("dialog").open) { close(); return; }
      if (e.key !== "Tab") return;
      var f = panel.querySelectorAll("button:not([disabled]),input,textarea,a[href],[tabindex='0']");
      if (!f.length) return;
      var first = f[0], last = f[f.length - 1];
      if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    }
    state.closeDrawer = close;
    document.addEventListener("keydown", keys);
    panel.querySelector("button").focus();
    return { body: bodyEl, close: close };
  }
  function goLearner(id, today) {
    // pushState keeps the table (search, filter, page) as it is behind the panel.
    history.pushState(null, "", "#/learners/" + encodeURIComponent(id)); lastHash = location.hash;
    openLearner(id, today);
  }
  async function openLearner(id, today) {
    var bodyEl = openDrawer(id, "تفاصيل المتعلم", null, function () {
      if (location.hash.indexOf("#/learners/") === 0) { history.replaceState(null, "", "#/learners"); lastHash = location.hash; }
    }).body;
    var r = await api("learner", { userId: id });
    if (r.status !== 200) { clear(bodyEl).appendChild(emptyInline("search", "مفيش متعلم بالرقم ده.")); return; }
    var l = r.body.learner;
    var gemsNum = h("span", { class: "num", text: n(l.gems) });
    var mode = "grant";
    var amount = h("input", { id: "amt", type: "number", min: "1", max: "1000", inputmode: "numeric", value: "50", class: "ltr" });
    var reason = h("input", { id: "why", maxlength: "200", placeholder: "مثلاً: تعويض عن مشكلة في الدفع" });
    var err = h("div", { class: "field-error", role: "alert" });
    var segG = h("button", { type: "button", "aria-pressed": "true", text: "إضافة" });
    var segD = h("button", { type: "button", "aria-pressed": "false", text: "خصم" });
    var go = h("button", { class: "btn primary", type: "submit", style: "width:100%" });
    function syncMode() { segG.setAttribute("aria-pressed", String(mode === "grant")); segD.setAttribute("aria-pressed", String(mode === "deduct")); go.textContent = mode === "grant" ? "ضيف الجواهر" : "اخصم الجواهر"; go.className = "btn " + (mode === "grant" ? "primary" : "danger"); go.style.width = "100%"; }
    segG.onclick = function () { mode = "grant"; syncMode(); }; segD.onclick = function () { mode = "deduct"; syncMode(); };
    syncMode();
    var requestId = rid();
    var form = h("form", { class: "card panel", onsubmit: async function (ev) {
      ev.preventDefault(); err.textContent = "";
      var a = Number(amount.value);
      if (!Number.isInteger(a) || a < 1 || a > 1000) { err.textContent = "العدد من ١ لـ ١٠٠٠."; amount.focus(); return; }
      if (reason.value.trim().length < 3) { err.textContent = "اكتب السبب، بيتسجل باسمك."; reason.focus(); return; }
      if (mode === "deduct" && a > l.gems) { err.textContent = "معاه " + n(l.gems) + " بس."; return; }
      var after = mode === "grant" ? l.gems + a : l.gems - a;
      var who = isoId(id);
      var ok = await confirmBox({ icon: "gem", title: (mode === "grant" ? "تضيف " + n(a) + " جوهرة لـ " : "تخصم " + n(a) + " جوهرة من ") + who + "؟", danger: mode === "deduct",
        impact: "المتعلم " + who + ": الرصيد هيبقى " + n(after) + " بدل " + n(l.gems), text: "السبب: " + reason.value.trim(), ok: mode === "grant" ? "أيوه، ضيف" : "أيوه، اخصم" });
      if (!ok) return;
      busy(go, true);
      var kind = mode, why = reason.value.trim();
      var res = await api(kind === "grant" ? "grant-gems" : "deduct-gems", { userId: id, amount: a, reason: why, requestId: requestId });
      busy(go, false);
      if (res.status === 200) {
        requestId = rid(); l.gems = res.body.gems; gemsNum.textContent = n(l.gems); reason.value = "";
        toast(kind === "grant" ? "اتضافت. رصيده " + n(l.gems) + " جوهرة" : "اتخصمت. رصيده " + n(l.gems) + " جوهرة", false, { label: "تراجع", fn: async function () {
          var u = await api(kind === "grant" ? "deduct-gems" : "grant-gems", { userId: id, amount: a, reason: "تراجع عن: " + why, requestId: rid() });
          if (u.status === 200) { l.gems = u.body.gems; gemsNum.textContent = n(l.gems); toast("اتراجعنا. رصيده " + n(l.gems) + " جوهرة"); }
          else toast(u.body.reason === "not_enough_gems" ? "ما ينفعش نتراجع: صرف الجواهر خلاص" : "التراجع ما اتسجلش", true);
        } });
      } else {
        var M = { not_enough_gems: "رصيده مش كفاية.", needs_reason: "اكتب السبب.", bad_amount: "العدد من ١ لـ ١٠٠٠.", not_found: "المتعلم مش موجود." };
        err.textContent = M[res.body.reason] || "ما اتسجلش. جرّب تاني."; toast("ما اتسجلش", true);
      }
    } }, [
      h("div", { class: "panel-head" }, [icon("gem"), h("h3", { text: "الجواهر" })]),
      h("div", { class: "seg", role: "group", "aria-label": "نوع العملية" }, [segG, segD]),
      h("label", { for: "amt", text: "العدد" }),
      h("div", { class: "quick" }, [10, 50, 100, 250].map(function (v) { return h("button", { class: "chip-btn", type: "button", onclick: function () { amount.value = v; }, text: n(v) }); })),
      amount,
      h("label", { for: "why", text: "السبب (بيتسجل باسمك)" }),
      h("div", { class: "quick", style: "margin-bottom:8px" }, ["تعويض عن مشكلة", "جايزة مسابقة", "غلطة في إضافة قبل كده"].map(function (v) { return h("button", { class: "chip-btn", type: "button", onclick: function () { reason.value = v; }, text: v }); })),
      reason, err, go
    ]);
    var evs = r.body.events || [];
    clear(bodyEl).append(
      h("div", { class: "mini-kpis" }, [
        h("div", { class: "mini" }, [icon("gem"), gemsNum, h("span", { class: "muted", text: "جوهرة" })]),
        h("div", { class: "mini" }, [icon("star"), h("span", { class: "num", text: n(l.xp) }), h("span", { class: "muted", text: "XP" })]),
        h("div", { class: "mini" }, [icon("flame"), h("span", { class: "num", text: n(l.streak) }), h("span", { class: "muted", text: "يوم سلسلة" })])
      ]),
      h("div", { class: "card panel" }, [
        h("div", { class: "stat-row" }, [h("span", { class: "label", text: "أول يوم اتعلم" }), h("span", { text: dayLabel(l.firstActive) })]),
        h("div", { class: "stat-row" }, [h("span", { class: "label", text: "آخر مرة" }), h("span", { text: relDay(l.lastActive, today) })]),
        h("div", { class: "stat-row" }, [h("span", { class: "label", text: "أيام التعلم" }), h("span", { class: "num", text: n(l.daysActive) })]),
        h("div", { class: "stat-row" }, [h("span", { class: "label", text: "جواهر اشتراها" }), h("span", { class: "num", text: n(l.gemsBought) })]),
        h("div", { class: "stat-row" }, [h("span", { class: "label", text: "Plus" }), l.plus ? h("span", { class: "badge brand", text: "مشترك" }) : h("span", { class: "muted", text: "لأ" })])
      ]),
      form,
      h("div", { class: "card panel" }, [
        h("div", { class: "panel-head" }, [icon("clock"), h("h3", { text: "آخر نشاط" })]),
        evs.length ? h("ul", { class: "timeline" }, evs.slice(0, 40).map(function (e) {
          var m = EVENTS[e.type] || [e.type, "help", "var(--locked)"];
          var extra = e.payload && (e.type.indexOf("gems_") === 0) ? " · " + n(e.payload.gems) + " جوهرة" + (e.payload.reason ? " · " + e.payload.reason : "") : "";
          return h("li", null, [h("span", { class: "dot", style: "background:" + m[2] }, icon(m[1], "sm")), h("span", { class: "what", text: m[0] + extra }), h("span", { class: "when", text: e.receivedAt ? DTF.format(new Date(e.receivedAt)) : "" })]);
        })) : emptyInline("clock", "مفيش نشاط لسه.")
      ])
    );
  }

  /* Teachers */
  PAGES.teachers = async function (page) {
    var r = await api("applications");
    var all = r.body.applications || [];
    var tab = "pending";
    var TABS = [["pending", "مستنيين"], ["approved", "متوافق عليهم"], ["rejected", "مرفوضين"]];
    var chips = h("div", { class: "chips", role: "group", "aria-label": "حالة الطلب" });
    var grid = h("div", { class: "cards" });
    function draw() {
      var pending = all.filter(function (a) { return a.status === "pending"; }).length;
      setBadge("pendingTeachers", pending);
      clear(chips);
      TABS.forEach(function (t) { chips.appendChild(h("button", { class: "chip-btn", type: "button", "aria-pressed": String(tab === t[0]), onclick: function () { tab = t[0]; draw(); } }, [t[1], h("span", { class: "badge", text: n(all.filter(function (a) { return a.status === t[0]; }).length) })])); });
      clear(grid);
      var list = all.filter(function (a) { return a.status === tab; });
      if (!list.length) {
        grid.appendChild(tab === "pending" ? emptyState("check_circle", "مفيش طلبات مستنية", "كل الطلبات اتراجعت. أي طلب جديد هيظهر هنا وهيطلع رقم جنب «المدرسين».") : emptyState("teacher", "مفيش هنا حد", "لما تراجع طلبات هتظهر هنا."));
        return;
      }
      list.forEach(function (a, i) {
        var card = h("article", { class: "card item", style: "animation-delay:" + i * 40 + "ms" }, [
          h("button", { class: "btn ghost card-more", type: "button", "aria-label": "تفاصيل " + a.name, onclick: function () { openTeacher(a); } }, [icon("chevron", "sm"), "التفاصيل"]),
          h("div", { class: "row" }, [avatar(a.userId), h("div", { style: "flex:1" }, [h("h4", { text: a.name }), h("div", { class: "muted", text: "قدّم " + relDay(a.appliedAt.slice(0, 10), new Date().toISOString().slice(0, 10)) })]),
            h("span", { class: "badge " + (a.status === "approved" ? "ok" : a.status === "rejected" ? "bad" : "reward"), text: a.status === "approved" ? "متوافق عليه" : a.status === "rejected" ? "مرفوض" : "مستني" })]),
          h("div", { class: "facts" }, [a.levels ? h("span", { class: "badge", text: a.levels }) : null, a.kinds ? h("span", { class: "badge", text: a.kinds }) : null]),
          h("div", { class: "cert" }, [icon("goethe"), h("span", { text: a.certificate || "من غير شهادة" })]),
          a.status === "pending" ? h("div", { class: "actions" }, [
            h("button", { class: "btn good", type: "button", onclick: function (ev) { decide(a, true, ev.currentTarget); } }, [icon("check", "sm"), "قبول"]),
            h("button", { class: "btn danger", type: "button", onclick: function (ev) { decide(a, false, ev.currentTarget); } }, [icon("close", "sm"), "رفض"])
          ]) : null
        ]);
        grid.appendChild(card);
      });
    }
    async function decide(a, approve, btn) {
      var note = h("textarea", { rows: "3", maxlength: "200", placeholder: approve ? "رسالة ترحيب (اختياري)" : "قول له السبب عشان يقدر يقدّم تاني" });
      var res = await confirmBox({ icon: approve ? "teacher" : "flag", danger: !approve, title: approve ? "توافق على " + a.name + "؟" : "ترفض طلب " + a.name + "؟",
        impact: approve ? "هيقدر يعمل حصص لايف من التطبيق على طول." : "هيشوف الرفض والملاحظة، ويقدر يقدّم تاني.",
        body: function () {
          var w = h("div", null, [h("label", { text: approve ? "ملاحظة للمدرّس (اختياري)" : "سبب الرفض (لازم، المدرّس هيشوفه)" }), note]);
          Object.defineProperty(w, "value", { get: function () { return note.value.trim(); } });
          if (!approve) w.valid = function () { return note.value.trim().length >= 3; };
          return w;
        },
        ok: approve ? "أيوه، وافق" : "أيوه، ارفض" });
      if (!res) return;
      busy(btn, true);
      var r2 = await api("decide", { userId: a.userId, approve: approve, note: res.value || "" });
      busy(btn, false);
      if (r2.status === 200) { a.status = r2.body.status; toast(approve ? a.name + " بقى مدرّس في Papo" : "اترفض واتبعتت الملاحظة"); if (approve) celebrate(); draw(); }
      else toast(r2.body.reason === "not_pending" ? "الطلب ده اتراجع قبل كده" : "ما اتسجلش. جرّب تاني.", true);
    }
    function openTeacher(a) {
      var d = openDrawer(a.userId, "تفاصيل المدرّس", a.name);
      var row = function (k, v) { return h("div", { class: "stat-row" }, [h("span", { class: "label", text: k }), h("span", { text: v || "—" })]); };
      clear(d.body).append(
        h("div", { class: "card panel" }, [
          row("الحالة", a.status === "approved" ? "متوافق عليه" : a.status === "rejected" ? "مرفوض" : "مستني"),
          row("قدّم", DTF.format(new Date(a.appliedAt))),
          row("المستويات", a.levels), row("نوع الحصص", a.kinds), row("الشهادة", a.certificate)
        ]),
        h("a", { class: "btn", href: "#/learners/" + encodeURIComponent(a.userId) }, [icon("me", "sm"), "شوف نشاطه كمتعلم"]),
        a.status === "pending" ? h("div", { class: "item actions" }, [
          h("button", { class: "btn good", type: "button", onclick: function (ev) { d.close(); decide(a, true, null); } }, [icon("check", "sm"), "قبول"]),
          h("button", { class: "btn danger", type: "button", onclick: function (ev) { d.close(); decide(a, false, null); } }, [icon("close", "sm"), "رفض"])
        ]) : null
      );
    }
    clear(page).append(h("div", { class: "toolbar" }, chips), grid);
    draw();
  };

  /* Curriculum («التعديل من السيرفر مش بنسخة») */
  PAGES.content = async function (page, arg) {
    if (arg) return editPack(page, arg);
    var r = await api("content-list");
    var files = r.body.files || [];
    var packs = files.filter(function (f) { return f.path.indexOf("packs/") === 0; });
    var other = files.length - packs.length;
    var nameIn = h("input", { placeholder: "a1_u2", class: "ltr", "aria-label": "اسم الباقة الجديدة", pattern: "[a-z0-9_]{1,40}", style: "max-width:220px" });
    var KIND = { pack: ["وحدة دروس", "book", ""], stories: ["قصص", "stories", "stories"], assessment: ["اختبار", "goethe", "assessment"] };
    clear(page).append(
      h("section", { class: "hero" }, [
        h("div", null, [h("h2", { text: "المنهج" }), h("p", { text: "أي تعديل هنا بيوصل لكل الموبايلات أول ما تفتح التطبيق، من غير نسخة جديدة." }),
          h("div", { class: "todo" }, [h("span", { class: "badge", style: "background:rgb(255 255 255 / .18);color:#fff", text: r.body.version ? "آخر نشر " + DTF.format(new Date(r.body.version * 1000)) : "لسه ما اتنشرش" })])]),
        h("div", { style: "text-align:center;position:relative;z-index:1" }, [h("div", { class: "big num", text: n(packs.length) }), h("div", { text: "باقة · " + n(other) + " ملف صور وصوت" })])
      ]),
      h("form", { class: "toolbar", onsubmit: function (ev) {
        ev.preventDefault();
        if (!/^[a-z0-9_]{1,40}$/.test(nameIn.value)) { toast("الاسم حروف إنجليزي صغيرة وأرقام و _ بس", true); nameIn.focus(); return; }
        location.hash = "#/content/" + encodeURIComponent("packs/" + nameIn.value + ".json") + "?new";
      } }, [nameIn, h("button", { class: "btn primary", type: "submit" }, [icon("plus", "sm"), "باقة جديدة"])]),
      packs.length ? h("div", { class: "cards" }, packs.map(function (f, i) {
        var k = KIND[f.kind] || KIND.pack;
        var name = f.path.slice(6, -5);
        var lvl = (name.match(/a1|a2|b1|b2/i) || [""])[0].toUpperCase();
        return h("a", { class: "card item", href: "#/content/" + encodeURIComponent(f.path), style: "text-decoration:none;color:inherit;animation-delay:" + i * 40 + "ms" }, [
          h("div", { class: "pack-art " + k[2] }, [lvl ? h("span", { class: "badge brand lvl", text: lvl }) : null, icon(k[1])]),
          h("div", { class: "row" }, [h("h4", { class: "ltr", text: name, style: "flex:1;text-align:right" }), h("span", { class: "badge", text: k[0] })]),
          h("div", { class: "muted", text: n(Math.round(f.bytes / 1024)) + " KB" })
        ]);
      })) : emptyState("book", "لسه مفيش منهج", "اعمل أول باقة من فوق، أو انشر المنهج بـ publish_content.py.")
    );
  };
  async function editPack(page, arg) {
    var isNew = arg.slice(-4) === "?new";
    var path = isNew ? arg.slice(0, -4) : arg;
    var text = "{\n}\n", version = 0;
    if (isNew) { version = (await api("content-list")).body.version; }
    else {
      var r = await api("content-read", { path: path });
      if (r.status !== 200) { clear(page).appendChild(emptyState("book", "الباقة دي مش موجودة", "ممكن تكون اتشالت أو الاسم غلط.", "ارجع للمنهج", function () { location.hash = "#/content"; })); return; }
      text = r.body.text; version = r.body.version;
    }
    var area = h("textarea", { class: "code", spellcheck: "false", "aria-label": "محتوى الباقة JSON" });
    area.value = text;
    var status = h("span", { class: "valid ok", role: "status" });
    var summary = h("div", { class: "facts" });
    var publish = h("button", { class: "btn primary", type: "button" }, [icon("send", "sm"), "انشر للناس"]);
    state.dirty = false;
    var published = isNew ? null : text;
    var need = path.indexOf("packs/stories") === 0 ? ["stories", "قصة"] : path.indexOf("packs/assessment") === 0 ? ["placement", "سؤال مستوى"] : ["lessons", "درس"];
    function validate() {
      try {
        var d = JSON.parse(area.value);
        if (!Array.isArray(d[need[0]]) || !d[need[0]].length) {
          status.className = "valid bad"; clear(status).append(icon("cross_circle", "sm"), "الباقة لازم يبقى فيها " + need[1] + " واحد على الأقل (" + need[0] + ")");
          clear(summary); publish.disabled = true; return false;
        }
        status.className = "valid ok"; clear(status).append(icon("check_circle", "sm"), "JSON سليم");
        clear(summary);
        [["lessons", "درس"], ["words", "كلمة"], ["stories", "قصة"], ["grammarCards", "كارت قواعد"], ["placement", "سؤال مستوى"]].forEach(function (k) {
          if (Array.isArray(d[k[0]])) summary.appendChild(h("span", { class: "badge brand", text: n(d[k[0]].length) + " " + k[1] }));
        });
        if (d.titleAr) summary.appendChild(h("span", { class: "badge", text: d.titleAr }));
        publish.disabled = !state.dirty && !isNew;
        return true;
      } catch (e) {
        status.className = "valid bad"; clear(status).append(icon("cross_circle", "sm"), "فيه غلط: " + e.message.slice(0, 80));
        publish.disabled = true; return false;
      }
    }
    var t;
    area.addEventListener("input", function () { state.dirty = true; clearTimeout(t); t = setTimeout(validate, 200); });
    window.onbeforeunload = function () { return state.dirty ? "" : undefined; };
    async function save(body, label) {
      var r2 = await api("content-save", { path: path, text: body, baseVersion: version });
      if (r2.status !== 200) return r2;
      version = r2.body.version; state.dirty = false; isNew = false; window.onbeforeunload = null;
      return r2;
    }
    publish.addEventListener("click", async function () {
      if (!validate()) return;
      busy(publish, true);
      var reach = ((await api("learners")).body.learners || []).length;
      busy(publish, false);
      var ok = await confirmBox({ icon: "send", title: "تنشر \u2068" + path.slice(6) + "\u2069؟", impact: "هتوصل لـ " + n(reach) + " متعلم أول ما يفتحوا التطبيق.", text: "الموبايل بينزّل النسخة الجديدة كلها الأول، وبعدين بيبدّل. والقديمة بتفضل شغالة لحد ما التنزيل يخلص.", ok: "أيوه، انشر" });
      if (!ok) return;
      busy(publish, true);
      var before = published, now = area.value;
      var r2 = await save(now);
      busy(publish, false);
      if (r2.status === 200) {
        published = now; celebrate(); validate();
        toast("اتنشر لـ " + n(reach) + " متعلم", false, before === null ? null : { label: "رجّع اللي قبلها", fn: async function () {
          var u = await save(before);
          if (u.status === 200) { published = before; area.value = before; validate(); toast("رجعت النسخة اللي قبلها"); }
          else toast("ما قدرناش نرجّعها. افتح الباقة تاني.", true);
        } });
      }
      else {
        var M = { stale_version: "حد تاني نشر تعديل. افتح الباقة تاني.", bad_json: "فيه غلط في الـ JSON.", bad_path: "اسم الباقة مش مقبول.", too_big: "الملف أكبر من 2MB.", missing_images: "صور مش موجودة: " + (r2.body.missingImages || []).join("، ") };
        toast(M[r2.body.reason] || "ما اتنشرش", true);
      }
    });
    clear(page).append(h("div", { class: "editor-shell" }, [
      h("div", { class: "editor-bar" }, [
        h("a", { class: "btn ghost", href: "#/content" }, [icon("back", "sm"), "المنهج"]),
        h("strong", { class: "mono", text: path }), isNew ? h("span", { class: "badge reward", text: "جديدة" }) : null,
        h("span", { class: "spacer" }), status,
        h("button", { class: "btn", type: "button", onclick: function () { try { area.value = JSON.stringify(JSON.parse(area.value), null, 2); state.dirty = true; validate(); } catch (e) { validate(); } } }, [icon("keyboard", "sm"), "رتّب"]),
        publish
      ]),
      summary, area
    ]));
    validate();
  }

  /* Live classes */
  PAGES.classes = async function (page) {
    var r = await api("classes");
    var list = r.body.classes || [];
    var now = Date.now();
    clear(page).appendChild(list.length ? h("div", { class: "cards" }, list.map(function (c, i) {
      var start = Date.parse(c.startsAt), live = !c.endedAt && start <= now && start + 3600000 > now, done = c.endedAt || start + 3600000 <= now;
      return h("article", { class: "card item", style: "animation-delay:" + i * 40 + "ms" }, [
        h("div", { class: "row" }, [h("span", { class: "badge " + (live ? "bad" : done ? "" : "ok"), text: live ? "لايف دلوقتي" : done ? "خلصت" : "جاية" }), h("span", { style: "flex:1" }), h("span", { class: "badge", text: c.level })]),
        h("h4", { text: c.titleAr }), h("div", { class: "muted ltr", style: "text-align:right", text: c.titleDe }),
        h("div", { class: "facts" }, [h("span", { class: "badge" }, [icon("calendar", "sm"), DTF.format(new Date(c.startsAt))]), h("span", { class: "badge" }, [icon("group", "sm"), n((c.learners || []).length) + " / " + n(c.seatsMax)]), h("span", { class: "badge gem" }, [icon("gem", "sm"), c.priceGems ? n(c.priceGems) : "مجانًا"])])
      ]);
    })) : emptyState("live", "مفيش حصص لسه", "لما المدرسين المتوافق عليهم يعملوا حصص هتظهر هنا."));
  };

  /* Reports */
  PAGES.reports = async function (page) {
    var r = await api("reports");
    var list = r.body.reports || [];
    clear(page).appendChild(list.length ? h("div", { class: "card panel" }, h("ul", { class: "timeline" }, list.map(function (x) {
      var ai = x.kind === "ai";
      return h("li", null, [h("span", { class: "dot", style: "background:" + (ai ? "var(--brand-soft)" : "var(--bad-bg)") }, icon(ai ? "ai" : "live", "sm")),
        h("div", { class: "what" }, [h("strong", { text: ai ? (x.wrongCorrection ? "Papo AI صحّح غلط" : "بلاغ على رد Papo AI") : "بلاغ في حصة لايف" }), h("div", { class: "muted", text: x.text || x.reason || "" })]),
        h("span", { class: "when", text: DTF.format(new Date(x.at)) })]);
    }))) : emptyState("check_circle", "مفيش بلاغات", "تمام كده. أي بلاغ من Papo AI أو حصص اللايف هيظهر هنا."));
  };

  /* ---------- boot ---------- */
  async function boot() {
    if (!state.token || (!DEMO && tokenExpired(state.token))) { renderLogin(); return; }
    try { var me = await api("me"); state.admin = (me.body && me.body.admin) || "admin"; } catch (e) { return; }
    buildShell();
    route();
  }
  setTheme(localStorage.getItem("papoAdminTheme") || (matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light"));
  var lastHash = location.hash;
  window.addEventListener("hashchange", async function () {
    if (!shell) return;
    if (state.dirty) {
      var target = location.hash;
      history.replaceState(null, "", lastHash);
      var leave = await confirmBox({ icon: "help", danger: true, title: "تسيب التعديلات من غير نشر؟", impact: "التعديلات اللي ما اتنشرتش هتضيع.", ok: "أيوه، سيبها" });
      if (!leave) return;
      state.dirty = false; window.onbeforeunload = null;
      history.replaceState(null, "", target);
    }
    lastHash = location.hash;
    route();
  });
  boot();
})();
