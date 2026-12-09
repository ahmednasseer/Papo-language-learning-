---
id: ADR-0022
title: الإصدار ARM بس، والـ APK برا Play مضغوط ومقسوم لكل ABI
date: 2026-11-27
status: مقبول
---

# ADR-0022 — «الإصدار ARM بس ومقاس»

## السياق
الـ APK اللي صاحب المشروع جربه كان 127.6MB، والميزانية في «السرعة والحجم» 30–40MB. القياس (2026-11-27):
| الملف | arm64 | armeabi-v7a | x86_64 |
|---|---|---|---|
| libZegoExpressEngine.so | 20.5MB | 15.9MB | 22.6MB |
| libflutter.so | 11.8MB | 8.6MB | — |
| libapp.so (كود Dart) | 10.7MB | 11.8MB | — |
| librive_native.so | 7.7MB | 6.7MB | 8.1MB |
| libsqlite3.so | 1.7MB | 1.7MB | — |

يعني ~31MB من x86_64 ما حدش بيستخدمها على موبايل حقيقي، وكل الـ `.so` كانت متخزنة من غير ضغط.

## القرار
- release بيشيل `lib/x86*` (`androidComponents.onVariants` في `android/app/build.gradle.kts`).
- flavor dev (اللي بيتنزل على الموبايل برا Play): الـ `.so` متضغطة (`useLegacyPackaging`)، والبناء `--split-per-abi`، و`--obfuscate --split-debug-info` بيصغّر كود Dart.
- prod: AAB، وPlay بيقسم ويضغط.
- قاعدة جديدة «الإصدار ARM بس ومقاس» (PRF-11).

## اللي فاضل
- ZEGO لوحده ~20MB لكل ABI. لو حجم التنزيل على Play فضل فوق 40MB، الاختيار التالي: نسخة ZEGO صوت بس، أو تنزيل اللايف كـ feature module لما المتعلم يفتح اللايف أول مرة. ده قرار لصاحب المشروع.
