---
name: user ID من التوكن
old_code: BAK-04
title: كل بيانات المتعلم مفتاحها الـ user ID من التوكن المتأكد منه، والموبايل ما يوصلش للداتابيز مباشرة
area: 27. الباك إند والسيرفر
evidence: 🟡
old_id: —
---

# user ID من التوكن — كل بيانات المتعلم مفتاحها الـ user ID من التوكن المتأكد منه، والموبايل ما يوصلش للداتابيز مباشرة

> اتعدلت 2026-11-26: الباك إند اتنقل من Supabase لـ AWS لأن مفيش ميزانية سيرفر · `decisions/ADR-0006-backend-on-aws-free-tier.md`

ده بديل RLS بتاع Postgres:
- الموبايل بيكلّم API Gateway بس، ومعاه ID token من Firebase Auth، والـ JWT authorizer في API Gateway بيتأكد منه (ADR-0007). مفيش مفاتيح AWS جوه التطبيق.
- الـ Lambda بتاخد الـ user ID من الـ claims المتأكد منها (`sub`)، **أبداً** من جسم الطلب.
- كل مفتاح في DynamoDB بيبدأ بالـ user ID (`PK = USER#<sub>`)، وكل query لازم فيها الـ PK ده.
- كل Lambda ليها IAM role بأقل صلاحيات: الجدول اللي محتاجاه والعمليات اللي محتاجاها بس.

**الدليل:** 🟡
**المصدر:** `decisions/ADR-0006-backend-on-aws-free-tier.md` · `reports/تقسيم الفرونت والباك على AWS.md` · `research_notes/جودة الكود وتجربة المستخدم Papo/02_offline_data_backend.md`
