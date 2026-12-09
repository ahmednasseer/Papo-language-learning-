---
id: ADR-0007
title: الدخول بـ Firebase Auth، والملفات والباك إند على AWS، والأصوات بـ Azure TTS
date: 2026-11-26
status: مقبول
---

# ADR-0007 — الدخول بـ Firebase Auth، والملفات والباك إند على AWS، والأصوات بـ Azure TTS

## السياق
ADR-0006 كان مختار Cognito للدخول. صاحب المشروع قرر يوم 2026-11-26: «Firebase هيبقى لتسجيل الدخول، وAWS هيبقى لرفع الصور والملفات والصوتيات والباك إند والسيرفر»، والأصوات الألماني تتولد بـ Azure TTS المجاني.

## القرار
- **الدخول:** Firebase Auth (Google وApple ولينك على الإيميل، والدخول من غير باسورد يتحفظ في الدماغ، «دخول من غير باسورد»). Firebase Auth ببلاش في حدود الطبقة المجانية بتاعته.
- **Firebase كمان:** Crashlytics للأعطال («رفع الـ symbols») وFCM للإشعارات (NTF)، لأنهم ببلاش وفي نفس المشروع.
- **AWS:** S3 + CloudFront للصور والملفات وباقات الصوت، وAPI Gateway HTTP API + Lambda + DynamoDB للباك إند.
- **الربط:** الـ JWT authorizer في API Gateway بيثق في توكن Firebase (issuer `https://securetoken.google.com/<project-id>`، audience = project-id). الـ user ID هو `sub` بتاع Firebase.
- **الأصوات:** Azure Speech (الطبقة المجانية F0) بأصوات ألماني neural، وبيتحوّلوا لـ AAC `.m4a` mono («صيغة AAC mono»). المفتاح في ملف `.env` على جهاز صاحب المشروع ومش في الريبو.

## القواعد اللي اتغيرت
- **«الباك إند على AWS»:** Cognito اتشال من جدول الخدمات، والدخول بقى Firebase Auth.
- **«user ID من التوكن»:** التوكن المتأكد منه بقى توكن Firebase.

## التبعات
- التطبيق مش لازم يعمل حساب علشان يبدأ: أول درس من غير حساب («أول درس قبل الحساب»)، والحساب بييجي بعدين علشان المزامنة.
- البيانات الشخصية عند Google (Firebase) وAWS؛ ⚖️ شرط ترخيص النقل من مصر («الباك إند على AWS») بيشمل الاتنين.
- الرفع الحقيقي على AWS وFirebase بيتعمل بعد ما صاحب المشروع يسجّل دخوله بنفسه (`aws configure`، `flutterfire configure`).
