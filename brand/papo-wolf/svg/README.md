# SVG لـ Papo

اتعملوا على الجهاز ببلاش ومن غير علامة مائية، بأداة مفتوحة المصدر [vtracer](https://github.com/visioncortex/vtracer) (رخصة MIT).

**إعادة التوليد** (من أول المشروع):
```
python tools/brand/vectorize_parts.py
```
محتاج: `pip install vtracer opencv-python numpy pillow`

## فيه إيه
- `00-master.svg` لـ `04-parts.svg`: كل صورة مرجعية كاملة كـ SVG.
- `parts/`: كل قطعة في ملف لوحدها، باسمها في مواصفات Rive (لوحة 5). L وR يعني شمال ويمين **على الشاشة**.

| القطعة | الملف |
|---|---|
| الراس والخصلة | `Head.svg` · `Tuft.svg` |
| الودان | `EarL.svg` · `EarR.svg` |
| العيون والجفون والحواجب | `EyeL.svg` · `EyeR.svg` · `LidL.svg` · `LidR.svg` · `BrowL.svg` · `BrowR.svg` |
| الأنف والبق | `Nose.svg` · `MouthOpen.svg` · `MouthClosed.svg` |
| الجسم | `Hoodie.svg` · `ChestFluff.svg` · `ArmL.svg` · `ArmR.svg` · `LegL.svg` · `LegR.svg` · `Tail.svg` |

## إزاي اتنضفوا
- كل قطعة اتتبعت بحجم 3 أضعاف، فالحواف ناعمة.
- كل قطعة اتلمّت على ألوانها الحقيقية بس (2–6 ألوان)، علشان مفيش حلقة باهتة حوالين الحواف.
- بياض العين اتبنى من جديد، لأنه كان لازق في الورقة البيضا.

## ناقص بسيط
- خطوط الصوابع اختفت في `LegL` وفي الكفين (`ArmL` و`ArmR`). موجودة في `LegR`. بترسمها خطين في Rive.
