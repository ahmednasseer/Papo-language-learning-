---
name: الباك إند على AWS
old_code: BAK-01
title: الباك إند على AWS serverless جوه الطبقة المجانية، في Frankfurt لحد ما قانون يطلب تخزين في المنطقة
area: 27. الباك إند والسيرفر
evidence: 🟡 ⚖️ 🔵
old_id: —
---

# الباك إند على AWS — الباك إند على AWS serverless جوه الطبقة المجانية، في Frankfurt لحد ما قانون يطلب تخزين في المنطقة

> اتعدلت 2026-11-27: الحصص اللايف بـ ZEGOCLOUD، وPapo AI بـ Amazon Bedrock · `decisions/ADR-0011-live-video-zegocloud.md` · `decisions/ADR-0010-free-papo-ai-daily-budget.md`

> اتعدلت 2026-11-26: الدخول بقى Firebase Auth · `decisions/ADR-0007-firebase-auth-aws-backend.md`

> اتعدلت 2026-11-26: الباك إند اتنقل من Supabase لـ AWS لأن مفيش ميزانية سيرفر · `decisions/ADR-0006-backend-on-aws-free-tier.md`

الباك إند على AWS، بخدمات serverless بس اللي ليها حصة «Always Free» ومش مربوطة بالـ credits:

| الشغلانة | الخدمة |
|---|---|
| تسجيل الدخول | Firebase Auth (ADR-0007) |
| استقبال الأحداث وحساب XP والسلسلة | API Gateway (HTTP API) + AWS Lambda (TypeScript) |
| التخزين | DynamoDB (on-demand) |
| باقات المحتوى والصوت | S3 + CloudFront |
| السجلات والتنبيهات | CloudWatch + AWS Budgets |
| أسرار السيرفر (مفتاح ZEGO) | SSM Parameter Store (SecureString) |
| Papo AI | Amazon Bedrock (Nova Micro، مناطق EU) ورا `AiProvider` (ADR-0010) |
| الحصص اللايف (صوت وفيديو) | ZEGOCLOUD (ADR-0011) ⚖️ مكان المعالجة وDPA لسه محتاجين تأكيد |

- **ممنوع** EC2 وRDS وNAT Gateway وأي حاجة بتشتغل 24 ساعة، لأنها بتتدفع من الـ credits وبتخلص بعد 6 شهور.
- المنطقة **eu-central-1 (Frankfurt)** **بشرط** ترخيص النقل من مركز حماية البيانات المصري. البديل لو اتطلب تخزين أقرب: me-central-1 (الإمارات).
- الأرقام المجانية (Lambda مليون طلب في الشهر، DynamoDB حوالي 25GB، Firebase Auth في حدود طبقته المجانية) 🔵 لازم تتراجع على صفحات الأسعار الرسمية قبل الإطلاق.

**⚖️ محتاج مراجعة محامي قبل الإطلاق.**

**الدليل:** 🟡 ⚖️ 🔵
**المصدر:** `decisions/ADR-0006-backend-on-aws-free-tier.md` · `reports/تقسيم الفرونت والباك على AWS.md` · `research_notes/جودة الكود وتجربة المستخدم Papo/02_offline_data_backend.md`
