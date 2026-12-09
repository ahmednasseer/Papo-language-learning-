---
name: أسماء الأحداث
old_code: MSR-08
title: كل حدث اسمه object_action، ومن غير بيانات شخصية
area: 21. القياس والتجارب
evidence: 🟡
old_id: Y7
---

# أسماء الأحداث — كل حدث اسمه object_action، ومن غير بيانات شخصية

- كل حدث اسمه **object_action** بـ snake_case: `lesson_completed`، `item_answered`، `checkpoint_test_completed` (وفيه `predicted_pass_prob`)، `exam_result_reported`، `experiment_exposed`.
- خطة التتبّع ملف واحد ليه نسخ وصاحب، وبتتفحص في CI.
- نفس الكائن ليه نفس الخصائص في كل الأحداث.
- **مفيش بيانات شخصية في التحليلات:** user ID مش بيدل على الشخص، ومفيش IP، والتخزين في أوروبا أو عندنا.
- مفيش أي خاصية لحاجات Papo ما فيهوش (زي `hearts_lost`، لأن «مفيش طاقة ولا قلوب»).

**الدليل:** 🟡
**المصدر:** `reports/أساسات Papo.md` · `research_notes/أساسات Papo/06_metrics_experiments.md` · [1](https://segment.com/academy/collecting-data/naming-conventions-for-clean-data/) · [2](https://amplitude.com/docs/data/data-planning-playbook)
