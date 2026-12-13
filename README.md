# INSOMNIA: THE HOLLOW CITY

**حالة المشروع:** نموذجان HTML5 أوليان مستقلان للفصلين الأول والثاني، مع وثائق تصميم وأنظمة معتمدة. الفصل الأول يتضمن لغز الأدلة والحفظ وملف القضية؛ والفصل الثاني يتضمن لغز القواعد السبع وإعادة تركيب القصاصات وحوار Marcus الاختياري. كلاهما نماذج أولية، وليس مشروع Construct 3 نهائياً. لا يحتوي المستودع بعد على نسخة لعبة مكتملة أو ملف Construct 3 صالح للتشغيل.

لعبة تشويق نفسي وتسلل ثنائية الأبعاد بمنظور علوي مائل، تدور حول Alex في مدينة كئيبة تتغير مع تصاعد الأرق.

## المواصفات الأساسية
- **المحرك:** Construct 3
- **المنصة الأساسية:** Windows 10/11
- **منصات المشروع:** Windows وWeb وAndroid وiOS، من قاعدة لعب واحدة؛ دعم كل منصة نهائياً مشروط ببناء واختبار حزمة فعلية.
- **أسلوب اللعب:** استكشاف، تخفٍ، مواجهات قريبة، حوارات واختيارات.
- **الدقة المرجعية:** 640×360
- **الأسلوب البصري:** Pixel art noir بأربعة ألوان محددة.

## هيكل المستودع
- `docs/` — وثائق التصميم والمواصفات وخطة التطوير.
- `prototype/chapter-01/` — نموذج HTML5 أولي للفصل الأول.
- `prototype/chapter-02/` — نموذج HTML5 للفصل الثاني: القواعد السبع ومشهد تسلل OmniCorp التجريبي.
- `project/construct3/` — تعليمات وملفات مشروع Construct 3 عند إنشائها واختبارها.

## تنبيه
لن تُضاف ملفات مشروع أو إصدارات تنفيذية على أنها جاهزة قبل إنشائها واختبار فتحها وتشغيلها فعلياً. كما لن تُخترع أحداث القصة أو الحوارات أو النهايات غير الموثقة.


## تجربة الفصل الأول

يوجد نموذج متصفح أولي قابل للتجربة للفصل الأول:
- [فتح نموذج Chapter 01](prototype/chapter-01/index.html)
- [تفاصيل Module 4](docs/MODULE_04_CHAPTER_01_VERTICAL_SLICE.md)
- [Module 5 — الاستكشاف والغموض دون Hints](docs/MODULE_05_DISCOVERY_FIRST_GAMEPLAY.md)
- [Module 6 — الحوارات والاختيارات والألغاز](docs/MODULE_06_PUZZLES_DIALOGUE_AND_CHOICES.md)
- [Module 7 — تنفيذ لغز الفصل الأول وتبعات الاختيارات](docs/MODULE_07_CH01_PUZZLE_IMPLEMENTATION.md)
- [Module 8 — نظام الحفظ والاستعادة](docs/MODULE_08_SAVE_SYSTEM.md)
- [Module 9 — ملف الأدلة وفحص المستندات](docs/MODULE_09_EVIDENCE_CASE_FILE.md)
- [تأثير التفاعل عند الاقتراب الشديد](docs/INTERACTION_PROXIMITY_FX.md)
- [Module 10 — تصميم الفصل الثاني: القواعد السبع والاستثناء](docs/MODULE_10_CHAPTER_02_SEVEN_RULES.md)
- [Module 11 — تنفيذ النموذج الأولي للفصل الثاني](docs/MODULE_11_CHAPTER_02_PROTOTYPE.md)
- [فتح نموذج Chapter 02 — القواعد السبع](prototype/chapter-02/index.html)\n- [فتح تسلل OmniCorp التجريبي](prototype/chapter-02/omnicorp-infiltration.html)\n- [Module 12 — نموذج التسلل](docs/MODULE_12_OMNICORP_INFILTRATION.md)
- [بيانات لغز القواعد السبع](data/chapter_02_seven_rules.json)
- [Save Schema v1](data/save_schema_v1.json)
- [استراتيجية المنصات — Windows-first](docs/PLATFORM_STRATEGY.md)
- [تصميم الألغاز والحوارات (JSON)](data/puzzles_and_dialogue_design.json)

> هذا النموذج معاينة HTML5 مستقلة، وليس مشروع Construct 3 بصيغة .c3p ولا يمثل اللعبة المكتملة.
