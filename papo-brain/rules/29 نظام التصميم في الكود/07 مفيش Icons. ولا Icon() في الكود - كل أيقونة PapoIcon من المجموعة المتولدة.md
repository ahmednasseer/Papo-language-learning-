---
name: PapoIcon بس
old_code: DSY-07
title: مفيش Icons. ولا Icon() في الكود - كل أيقونة PapoIcon من المجموعة المتولدة
area: 29. نظام التصميم في الكود
evidence: 🔵
old_id: —
---

# PapoIcon بس — مفيش Icons. ولا Icon() في الكود - كل أيقونة PapoIcon من المجموعة المتولدة

- `Icons.*` و`Icon(` ممنوعين في `lib/`، والأيقونة بتتكتب `PapoIcon(PapoIcons.x)` بس («أيقونات Papo»).
- `PapoIcon` بياخد الحجم واللون من `IconTheme` لو ما اتحددوش، وبيعكس اللي `mirrorInRtl`، وبيستخبى عن قارئ الشاشة لو مفيش `semanticLabel`.
- فحص في الـ CI (`python tool/icons/build_icons.py --check` + grep على `Icons.`) بيوقّع أي أيقونة برا المجموعة أو أي ملف SVG متولد اتعدل باليد.

**الدليل:** 🔵
**المصدر:** `app/lib/ui/core/widgets/papo_icon.dart`
