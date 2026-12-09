---
name: الإصدار ARM بس ومقاس
old_code: PRF-11
title: الإصدار بيشيل ARM بس، والـ native libs متضغطة في الـ APK اللي بيتنزل برا Play، والحجم بيتقاس لكل ABI في كل إصدار
area: 32. الأداء على الموبايلات الضعيفة
evidence: 🟢 (قياس 2026-11-27: 31MB من x86_64 جوه APK الإصدار)
old_id: —
---

# الإصدار ARM بس ومقاس — الإصدار بيشيل ARM بس، والـ native libs متضغطة في الـ APK اللي بيتنزل برا Play، والحجم بيتقاس لكل ABI في كل إصدار

> اتضافت 2026-11-27 · `decisions/ADR-0022-release-size.md`

- نسخ الـ release فيها `arm64-v8a` و`armeabi-v7a` بس. الـ x86 للإيموليتر في debug بس (`android/app/build.gradle.kts`).
- الـ APK اللي بيتنزل برا Play (flavor dev) بيتبني `--split-per-abi` والـ `.so` فيه متضغطة. نسخة Play بتطلع AAB، وPlay بيقسمها ويضغط التنزيل.
- كل إصدار بيتقاس حجمه لكل ABI ويتكتب في `AUDIT.md`، قصاد ميزانية «السرعة والحجم» (30–40MB تنزيل). أكبر حاجة دلوقتي ZEGO (~20MB لكل ABI، «قياس حجم أي package»).

**الدليل:** 🟢 (قياس 2026-11-27)
**المصدر:** `decisions/ADR-0022-release-size.md`
