---
name: Rive للشخصية وSVGA للأيقونات
old_code: PRF-07
title: Rive للشخصية بس وSVGA متجه لحركة الأيقونات، ومن غير Lottie ولا أي runtime تالت
area: 32. الأداء على الموبايلات الضعيفة
evidence: 🟡
old_id: —
---

# Rive للشخصية وSVGA للأيقونات — Rive للشخصية بس وSVGA متجه لحركة الأيقونات، ومن غير Lottie ولا أي runtime تالت

- **Rive (0.14 أو أحدث)** لـ Papo نفسه وأي حركة ليها حالات (state machine): مزاج Papo، الكلام، الاحتفال.
- **SVGA** لحركة الأيقونات الصغيرة اللي بتلف بهدوء: النار، نقطة LIVE، لمعة الجوهرة، مايك التسجيل. بشروط:
  - القارئ جوه التطبيق بـ Dart صافي (`lib/ui/core/widgets/svga/`)، من غير باكدج native ولا مشغل صوت تاني («just_audio وplayer للأصوات»، «محاذاة 16KB»).
  - الملف **متجه بس**: مفيش صور bitmap ولا صوت؛ القارئ بيرفضهم.
  - الملفات بتتولد من `app/tool/icons/build_svga.py` على شبكة الأيقونات، واللوب من 1 لـ 2 ثانية («مدد الحركة»).
  - مع «تقليل الحركة» أو لو الملف ما اتقراش، بتظهر الأيقونة الثابتة.
- **ممنوع:** Lottie، أو أي runtime حركة تالت، أو SVGA للاحتفالات الكبيرة أو للشخصية.

**بتغيّر:** «السرعة والحجم» (اتقرر في `decisions/ADR-0005-engineering-and-ux-rules.md`، واتعدلت في `decisions/ADR-0016-svga-icon-motion.md`).

**الدليل:** 🟡
**المصدر:** `reports/جودة الكود وتجربة المستخدم Papo.md` (ملحق القواعد) · `research_notes/جودة الكود وتجربة المستخدم Papo/04_performance_ops_security.md` · `papo-brain/decisions/ADR-0016-svga-icon-motion.md`
