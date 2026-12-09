---
name: الكود على GitHub
old_code: OPS-10
title: الكود كله محفوظ على GitHub، وكل تغيير بيتعمل في commit صغير ليه رسالة واضحة
area: 33. الـ CI/CD والإصدار والمراقبة
evidence: 🟢
old_id: —
---

# الكود على GitHub — الكود كله محفوظ على GitHub، وكل تغيير بيتعمل في commit صغير ليه رسالة واضحة

Papo نسخة واحدة (`app.papo`)، والأمان من الأخطاء بييجي من تاريخ الكود على GitHub مش من نسخ كتير من التطبيق.

- المشروع كله (`app/` و`backend/` و`content/` و`papo-brain/` و`tools/`) في repository خاص (private) على GitHub باسم حساب Papo.
- كل تغيير في commit صغير، ورسالته بتقول التغيير عمل إيه، فلو حاجة اتكسرت نرجع لآخر نسخة سليمة.
- الشغل الجديد بيتعمل في branch، وبيدخل `main` بـ pull request بعد ما «بوابة الـ CI» تعدّي.
- ممنوع على GitHub: المفاتيح والأسرار (`.env`، `android/key.properties`، `cdk.context.local.json`)، وملفات البناء (`build/`، `node_modules/`، `cdk.out/`). `.gitignore` بيمنعهم.
- قبل أي إصدار بنعمل tag برقم النسخة (`v1.0.0`)، فنعرف بالظبط إيه اللي نزل للطلبة.

**الدليل:** 🟢 (ممارسة هندسية معروفة)
**المصدر:** قرار صاحب المشروع 2026-12-09 · `decisions/ADR-0033-one-app-and-github.md`
