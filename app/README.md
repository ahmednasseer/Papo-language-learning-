# Papo — تطبيق Flutter

تطبيق لتعليم الألماني للعرب. القواعد الملزمة كلها في `../papo-brain/`، وقرارات الباك إند في `ADR-0006` و`ADR-0007`، وقرارات 2026-11-27 (الجواهر والهدايا، AI ببلاش، ZEGOCLOUD، المنهج من الباك إند، الحسابات) في `ADR-0009` لـ `ADR-0013` وملخصها في `../reports/قرارات 2026-11-27.md`.

> ⚠️ قرار صاحب المشروع: ما نبنيش APK ولا نشغّل على موبايل غير لما كل حاجة تخلص.

## الأوامر اليومية

```powershell
flutter pub get
```

```powershell
flutter analyze --fatal-infos
```

فحص الحاجات المش مستخدمة («امسح اللي مش مستخدم»)، من فولدر المشروع الرئيسي:

```powershell
python tools/cleanup/find_unused.py
```

```powershell
flutter test
```

التشغيل (نسخة واحدة، ADR-0033، «إعدادات مش سرية بس»):

```powershell
flutter run --dart-define-from-file=config/app.json
```

وفيه كمان `staging` و`prod` بنفس الطريقة. نسخة prod بتخفي المحتوى اللي حالته draft («المحتوى المعتمد بس يوصل»).

## إضافة نصوص

```powershell
python tool/arb_add.py <file>.json
```

ملف الـ JSON ده دفعة مؤقتة: بعد ما النصوص تدخل الـ ARB امسحه («امسح اللي مش مستخدم»).

```powershell
flutter gen-l10n
```

- الإعدادات والدفع والخصوصية والأخطاء وتعليمات التمارين بالفصحى البيضاء، وكلام Papo بالمصري وعليه `"x-register": "voice"` («طبقتين لغة»، «علامة نصوص الصوت»).
- لو ظهر تحذير عن حروف اتجاه مخفية في نص Dart:

```powershell
python tool/fix_bidi_literals.py <file>
```

## 0. الحسابات (ADR-0013)

كل الحسابات على حساب صاحب المشروع، وهو اللي بيسجّل دخوله بنفسه:

```powershell
gh auth login
```

```powershell
npm install -g firebase-tools; firebase login
```

```powershell
aws configure
```

قبل `git init` وأول commit وعمل الريبو وأي `cdk deploy`: لازم موافقة صاحب المشروع.

## 1. Firebase (الدخول بس، ومعاه Crashlytics)

1. اعمل مشروع على Firebase، وفعّل Google وApple وEmail link (passwordless) في Authentication.
2. سطّب الأداة وسجّل دخولك بنفسك:

```powershell
dart pub global activate flutterfire_cli
```

```powershell
flutterfire configure
```

الأمر ده بيكتب فوق `lib/firebase_options.dart`. ولحد ما يتعمل، التطبيق بيشتغل أوفلاين وزرار الدخول بيقول إنه مش متاح.

3. الدخول بـ Google أو Facebook بس (ADR-0032).

## 2. AWS (الملفات والصوت والباك إند) — `../backend`

1. سطّب AWS CLI وسجّل دخولك بنفسك:

```powershell
winget install Amazon.AWSCLI
```

```powershell
aws configure
```

2. في `../backend/cdk.json` حط `firebaseProjectId`. إيميل تنبيه الميزانية (1 و5 دولار، «تكلفة الباك إند») ما بيتكتبش في الريبو (ADR-0013):

```powershell
$env:PAPO_BUDGET_EMAIL = "<your-email>"
```

3. في Bedrock console (Frankfurt) فعّل **Amazon Nova Micro** من Model access (ADR-0010).
4. الأسرار في SSM Parameter Store بس (ADR-0011). القيم من ZEGO console وGoogle Play Console:

```powershell
aws ssm put-parameter --name /papo/dev/zego/app-id --type SecureString --value "<AppID>"
```

```powershell
aws ssm put-parameter --name /papo/dev/zego/server-secret --type SecureString --value "<ServerSecret>"
```

```powershell
aws ssm put-parameter --name /papo/dev/play/service-account --type SecureString --value file://play-service-account.json
```

ولو اخترت Groq بدل Bedrock (`"aiProvider": "groq"` في `cdk.json`):

```powershell
aws ssm put-parameter --name /papo/dev/ai/groq-key --type SecureString --value "<key>"
```

5. في Play Console اعمل المنتجات `papo_gems_100` و`papo_gems_500` و`papo_gems_1200` (ADR-0009).
6. الرفع:

```powershell
cd ../backend; npm install; npx cdk bootstrap
```

```powershell
cd ../backend; npm run deploy:dev
```

7. انسخ `ApiUrl` و`CdnUrl` من نتيجة الرفع لـ `PAPO_API_URL` و`PAPO_CDN_URL` في `config/app.json`.
8. ارفع المنهج (ADR-0012) على الـ `PacksBucket` اللي طلع من الرفع:

```powershell
cd ..; python -I tools/content/publish_content.py --bucket <PacksBucket> --dry-run
```

```powershell
cd ..; python -I tools/content/publish_content.py --bucket <PacksBucket>
```

لو الـ bundling اشتكى من esbuild:

```powershell
cd ../backend; npm install-scripts approve esbuild
```

اختبارات الباك إند:

```powershell
cd ../backend; npx tsc --noEmit; npx vitest run; npx cdk synth --quiet
```

## 3. الأصوات (Azure TTS المجاني)

1. ffmpeg (لو مش موجود في `C:\ffmpeg`):

```powershell
winget install Gyan.FFmpeg
```

2. اعمل Speech resource على Azure بالباقة المجانية F0، وحط المفتاح والمنطقة في `../tools/tts/.env` زي `.env.example`. الملف ده مش بيترفع على الريبو.
3. من فولدر المشروع الرئيسي:

```powershell
python -I tools/tts/generate_audio.py --dry-run
```

```powershell
python -I tools/tts/generate_audio.py
```

النتيجة في `../content/audio/*.m4a` (AAC mono، «صيغة AAC mono») وبترفع مع المنهج. أصوات الأزرار (`fx_*`) جوه التطبيق في `assets/audio/` ومتولدة من `python tool/sounds/build_fx.py` (من غير Azure). المحتوى الحالي حوالي 207 مقطع و3,000 حرف بس.

## 4. المنهج من الباك إند (ADR-0012)

- المصدر: `../content/packs` (الدروس والقصص والامتحان)، و`../content/audio`، و`../content/images`.
- التطبيق بينزّل `content/manifest.json` من CloudFront، وبيتأكد من sha256 لكل ملف، وبيبدّل النسخة مرة واحدة في الآخر («باقات المحتوى بـ hash»).
- التنزيل على الواي فاي لوحده، وعلى باقة الموبايل بعد سؤال فيه الحجم («التعلم أوفلاين»). وبعد أول تنزيل الدروس بتشتغل من غير نت.
- **أول فتحة محتاجة نت** علشان الوحدة الأولى («أول درس قبل الحساب» اتعدلت).

## 5. قبل أول build («قياس حجم أي package»، «محاذاة 16KB»)

`zego_express_engine` و`connectivity_plus` و`in_app_purchase_android` دخلوا من غير قياس، لأن ما فيش build دلوقتي. أول build لازم:

```powershell
flutter build appbundle --dart-define-from-file=config/app.json --analyze-size --target-platform android-arm64
```

وتتأكد من محاذاة 16KB لكل `.so` في الـ AAB قبل الرفع على Play (ADR-0011).

## تجربة نسخة release على موبايلك

```powershell
flutter build apk --release --dart-define-from-file=config/app.json --target-platform android-arm,android-arm64
```

الملف: `build/app/outputs/flutter-apk/app-release.apk`. بيتمضي بمفتاح التجربة لحد ما تعمل مفتاحك (`android/key.properties`، مش بيترفع على الريبو)، وده ينفع للموبايل بس مش لـ Google Play. الدروس بتنزل من الـ CDN بعد ما الباك إند يترفع.

## شكل الكود

- `lib/domain`: محرك التعلم بـ Dart صافي (FSRS، Elo، التصحيح، المراجعة، الإشعارات، الامتحانات) («domain لمحرك التعلم»).
- `lib/data`: drift وoutbox والـ repositories والـ services («طبقتين في الكود»).
- `lib/ui`: الشاشات والـ ViewModels بـ Riverpod 3 («Riverpod 3»).
- `lib/app/providers.dart`: المكان الوحيد اللي بيوصّل الاعتماديات ببعض («الاعتماديات من الـ constructor»).
- `testing/`: الـ fakes والـ pump helper («interface وfake لكل Repository»).
- `../content/`: المحتوى كبيانات مش كود («المحتوى المعتمد بس يوصل»)، وبيتنزل من الباك إند (ADR-0012).
- `lib/data/services/zego/`: ZEGOCLOUD ورا `LiveRoomConnection` (ADR-0011).
- `lib/data/repositories/gem_shop_repository.dart`: باقات الجواهر؛ الشرا بيخلص بعد ما السيرفر يضيفها بس (ADR-0009).
