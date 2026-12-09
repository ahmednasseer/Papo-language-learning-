---
name: فحص الـ tokens في الـ CI
old_code: DSY-08
title: ملف الـ tokens المتولد بيتفحص في الـ CI - لو قديم أو فيه زوج ألوان واقع، الـ CI يوقع
area: 29. نظام التصميم في الكود
evidence: 🔵
old_id: —
---

# فحص الـ tokens في الـ CI — ملف الـ tokens المتولد بيتفحص في الـ CI - لو قديم أو فيه زوج ألوان واقع، الـ CI يوقع

- `python tool/gen_tokens.py --check` بيشتغل في كل PR («بوابة الـ CI»): بيوقّع لو `papo_tokens.g.dart` مش مطابق للـ JSON، أو لو أي زوج ألوان وقع في فحص التباين («ألوان الوضعين»).
- نفس الشيء لـ `tool/icons/build_icons.py --check` و`tool/icons/build_svga.py --check`.
- اختبار `test/ui/design_system_test.dart` بيتأكد من التباين في الوضعين، وأحجام الخط واللمس، وإن كل أيقونة ليها ملفها.

**الدليل:** 🔵
**المصدر:** `app/tool/gen_tokens.py` · `app/test/ui/design_system_test.dart`
