---
name: باك إند قابل للنقل
old_code: BAK-02
title: الباك إند قابل للنقل - منطق السيرفر في موديولات عادية بعيد عن Lambda، والبيانات بتتصدّر JSON
area: 27. الباك إند والسيرفر
evidence: 🟡
old_id: —
---

# باك إند قابل للنقل — الباك إند قابل للنقل: منطق السيرفر في موديولات عادية بعيد عن Lambda، والبيانات بتتصدّر JSON

> اتعدلت 2026-11-26: الباك إند اتنقل من Supabase لـ AWS لأن مفيش ميزانية سيرفر · `decisions/ADR-0006-backend-on-aws-free-tier.md`

- حساب XP والسلسلة والاشتراك مكتوب كدوال TypeScript عادية من غير أي import من AWS، والـ Lambda handler بس هو اللي بيكلّم AWS. كده ننقل لـ Postgres أو سيرفر تاني من غير ما نعيد المنطق.
- الوصول لـ DynamoDB ورا interface واحد (repository) في الباك إند.
- سجل الأحداث JSON بنفس الشكل اللي الموبايل بيبعته، وبيتصدّر كله بأمر واحد.
- البنية كلها كود (AWS CDK أو SAM) جوه الريبو، مش بإيد في الكونسول.

**الدليل:** 🟡
**المصدر:** `decisions/ADR-0006-backend-on-aws-free-tier.md` · `reports/تقسيم الفرونت والباك على AWS.md` · `research_notes/جودة الكود وتجربة المستخدم Papo/02_offline_data_backend.md`
