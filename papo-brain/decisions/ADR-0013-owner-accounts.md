---
id: ADR-0013
title: GitHub وFirebase وAWS على حساب صاحب المشروع الشخصي
date: 2026-11-27
status: مقبول
---

# ADR-0013 — الحسابات على حساب صاحب المشروع الشخصي

## القرار
- GitHub وFirebase وAWS بيتعملوا على حساب صاحب المشروع الشخصي.
- الإيميل بتاعه بيتحط **كإيميل تنبيه الميزانية بس**، ومن متغير بيئة (`PAPO_BUDGET_EMAIL`) أو `backend/cdk.context.local.json` اللي مش بيترفع على الريبو. عمره ما يدخل كود ولا لينك ولا سجل.
- Claude ما بيسجّلش دخول بدل صاحب المشروع: صاحب المشروع بيعمل `gh auth login` و`firebase login` و`flutterfire configure` و`aws configure` بنفسه.
- قبل `git init`، وأول commit، وعمل الريبو على GitHub، وأي `cdk deploy`: لازم نسأل صاحب المشروع.

## القواعد اللي اتغيرت
- مفيش. القرار ده عن الحسابات مش عن قواعد المنتج.
