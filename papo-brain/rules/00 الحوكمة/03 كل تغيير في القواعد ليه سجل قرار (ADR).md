---
name: سجل قرار لكل تغيير
old_code: GOV-03
title: كل تغيير في القواعد ليه سجل قرار (ADR)
area: 00. الحوكمة: إزاي القواعد تفضل متناسقة
evidence: 🟡
old_id: Z3
---

# سجل قرار لكل تغيير — كل تغيير في القواعد ليه سجل قرار (ADR)

- فولدر `papo-brain/decisions/` جنب `rules/`.
- كل قاعدة **بتتضاف أو بتتغير أو بتتلغي** = ملف ADR قصير: السياق، القرار، البدائل، النتيجة، و**القواعد اللي اتأثرت**.
- الـ ADR لما يتقبل ما يتفتحش تاني. لو القرار اتغير، ADR جديد بيحل محله.
- بيتحفظ جنب القواعد مش في wiki، لأن مكان الحفظ أثّر جامد على فايدة السجلات في دراسة 2024.

**الدليل:** 🟡
**المصدر:** `reports/أساسات Papo.md` · `research_notes/أساسات Papo/08_governance.md` · [1](https://www.martinfowler.com/bliki/ArchitectureDecisionRecord.html) · [2](https://www.thoughtworks.com/radar/techniques/lightweight-architecture-decision-records) · [3](https://rebekkaa.github.io/files/2024_ECSA.pdf)
