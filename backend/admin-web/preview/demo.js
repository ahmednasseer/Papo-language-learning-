/* Sample data for the local preview only (scripts/preview-admin-web.mjs); never served by AWS.
   ?state=empty shows every empty state, ?state=error the error state, ?state=slow the loading state. */
(function () {
  var mode = new URLSearchParams(location.search).get("state") || "full";
  var today = new Date();
  var iso = function (d) { return new Date(today.getTime() - d * 86400000).toISOString().slice(0, 10); };
  var seed = 7;
  var rnd = function () { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
  var id = function () { var c = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", s = ""; for (var i = 0; i < 28; i++) s += c[Math.floor(rnd() * c.length)]; return s; };
  var learners = [];
  for (var i = 0; i < 64; i++) {
    var last = Math.floor(rnd() * rnd() * 20), first = last + Math.floor(rnd() * 40);
    learners.push({ userId: id(), xp: Math.floor(rnd() * 4200), gems: Math.floor(rnd() * 600), gemsBought: rnd() > .8 ? 500 : 0, daysActive: Math.max(1, Math.floor((first - last) * rnd())),
      firstActive: iso(first), lastActive: iso(last), streak: last <= 1 ? Math.floor(rnd() * 30) : 0, plus: rnd() > .85 });
  }
  var apps = [
    { userId: id(), name: "سارة علي", levels: "A1–A2", kinds: "كلام", certificate: "Goethe C1", status: "pending", appliedAt: new Date(today - 86400000).toISOString() },
    { userId: id(), name: "Jonas Weber", levels: "B1", kinds: "قواعد", certificate: "Muttersprachler · DaF", status: "pending", appliedAt: new Date(today - 3 * 86400000).toISOString() },
    { userId: id(), name: "منة حسن", levels: "A1", kinds: "أطفال", certificate: "TestDaF 5", status: "approved", appliedAt: new Date(today - 9 * 86400000).toISOString() },
    { userId: id(), name: "كريم سامي", levels: "A2", kinds: "كلام", certificate: "Goethe B1", status: "rejected", appliedAt: new Date(today - 12 * 86400000).toISOString() }
  ];
  var byDay = []; for (var d = 13; d >= 0; d--) byDay.push({ day: iso(d), count: Math.floor(18 + 30 * rnd() + (13 - d) * 2) });
  var overview = {
    today: iso(0),
    learners: { total: learners.length, activeToday: 23, activeYesterday: 19, active7d: 41, active7dBefore: 35, new7d: 9 },
    lessons: { byDay: byDay, last7d: byDay.slice(7).reduce(function (t, x) { return t + x.count; }, 0), prev7d: byDay.slice(0, 7).reduce(function (t, x) { return t + x.count; }, 0) },
    aiTurns: { today: 312, yesterday: 287 }, gems: { bought: 3500, granted30d: 150, inWallets: 18250 },
    teachers: { pending: 2, approved: 1 }, classes: { upcoming: 3 }, reports: { last7d: 2 }, pendingTeachers: apps.filter(function (a) { return a.status === "pending"; })
  };
  var events = ["lesson_completed", "exercise_answered", "story_completed", "chest_opened", "gems_granted", "ai_day_unlocked", "class_booked", "gems_purchased"].map(function (t, i) {
    return { type: t, day: iso(i), receivedAt: new Date(today - i * 7200000).toISOString(), payload: t.indexOf("gems") === 0 ? { gems: 50, reason: "جايزة مسابقة" } : {} };
  });
  var pack = JSON.stringify({ packId: "a1_u1", level: "A1", unit: 1, titleAr: "أهلًا! أنا ...", titleDe: "Hallo! Ich bin ...", lessons: [{ id: "l1" }, { id: "l2" }, { id: "l3" }, { id: "l4" }, { id: "l5" }], words: new Array(36).fill({ de: "Hallo" }) }, null, 2);
  var files = [{ path: "packs/a1_u1.json", kind: "pack", bytes: 41223 }, { path: "packs/stories_a1.json", kind: "stories", bytes: 18300 }, { path: "packs/assessment_a1.json", kind: "assessment", bytes: 9100 }, { path: "images/apfel.svg", kind: "image", bytes: 900 }];
  var classes = [
    { id: "c1", titleAr: "اطلب أكلك في مطعم", titleDe: "Im Restaurant", level: "A1", startsAt: new Date(today.getTime() + 2 * 3600000).toISOString(), seatsMax: 6, priceGems: 0, learners: ["a", "b", "c"] },
    { id: "c2", titleAr: "اتكلم عن شغلك", titleDe: "Mein Beruf", level: "A2", startsAt: new Date(today.getTime() - 20 * 60000).toISOString(), seatsMax: 4, priceGems: 50, learners: ["a", "b", "c", "d"] },
    { id: "c3", titleAr: "مقابلة شغل", titleDe: "Das Vorstellungsgespräch", level: "B1", startsAt: new Date(today.getTime() - 3 * 86400000).toISOString(), seatsMax: 8, priceGems: 100, learners: ["a"], endedAt: "x" }
  ];
  var reports = [
    { at: new Date(today - 3600000).toISOString(), kind: "ai", text: "Papo قال إن «einen Kaffee» غلط", wrongCorrection: true },
    { at: new Date(today - 2 * 86400000).toISOString(), kind: "live", reason: "صوت عالي ومزعج في الحصة", classId: "c2" }
  ];
  var empty = mode === "empty";
  var R = {
    me: { admin: "admin" },
    overview: empty ? { today: iso(0), learners: { total: 0, activeToday: 0, active7d: 0, active7dBefore: 0, new7d: 0 }, lessons: { byDay: byDay.map(function (x) { return { day: x.day, count: 0 }; }), last7d: 0, prev7d: 0 }, aiTurns: { today: 0, yesterday: 0 }, gems: { bought: 0, granted30d: 0, inWallets: 0 }, teachers: { pending: 0, approved: 0 }, classes: { upcoming: 0 }, reports: { last7d: 0 }, pendingTeachers: [] } : overview,
    learners: { learners: empty ? [] : learners },
    applications: { applications: empty ? [] : apps },
    classes: { classes: empty ? [] : classes },
    reports: { reports: empty ? [] : reports },
    "content-list": { version: 1796899268, files: empty ? [] : files }
  };
  window.PAPO_ADMIN_DEMO = function (route, body) {
    return new Promise(function (resolve, reject) {
      setTimeout(function () {
        if (mode === "forbidden" && route !== "me") { resolve({ status: 403, body: { error: "forbidden" } }); return; }
        if (mode === "error" && route !== "me") { var e = new Error("offline"); e.offline = true; reject(e); return; }
        if (route === "learner") { var l = learners.filter(function (x) { return x.userId === body.userId; })[0]; resolve(l ? { status: 200, body: { learner: l, events: events } } : { status: 404, body: {} }); return; }
        if (route === "grant-gems" || route === "deduct-gems") { var t = learners.filter(function (x) { return x.userId === body.userId; })[0]; t.gems += route === "grant-gems" ? body.amount : -body.amount; resolve({ status: 200, body: { ok: true, gems: t.gems } }); return; }
        if (route === "decide") { resolve({ status: 200, body: { ok: true, status: body.approve ? "approved" : "rejected" } }); return; }
        if (route === "content-read") { resolve({ status: 200, body: { ok: true, version: 1796899268, text: pack } }); return; }
        if (route === "content-save") { resolve({ status: 200, body: { ok: true, version: 1796899300 } }); return; }
        resolve({ status: 200, body: R[route] });
      }, mode === "slow" && route !== "me" ? 600000 : 250);
    });
  };
})();
