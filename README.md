# INSOMNIA: THE HOLLOW CITY

**المحرك المعتمد: Godot 4**  
**المنصة الأساسية: Windows 10/11**  
**الحالة: نقل المشروع بدأ — نواة Godot أُنشئت، ولم تكتمل اللعبة بعد.**

لعبة تشويق نفسي وتسلل بمنظور 2D/2.5D Isometric، بأسلوب Pixel Art noir، تتبع Alex في مدينة تتداخل فيها الوقائع مع آثار الأرق.

## فتح المشروع
افتح Godot 4، ثم اختر **Import** وحدد الملف:
`game/godot/project.godot`

دليل المشروع: [game/godot/README.md](game/godot/README.md)  
تنفيذ الشقة: [docs/GODOT_MODULE_01_CHAPTER_01_APARTMENT.md](docs/GODOT_MODULE_01_CHAPTER_01_APARTMENT.md)  
خطة النقل: [docs/MIGRATION_TO_GODOT_4.md](docs/MIGRATION_TO_GODOT_4.md)

## ما أُنشئ في نواة Godot
- مشروع Godot 4 بإعداد Compatibility Renderer ودقة مرجعية 640×360.
- طبقة إدخال موحدة للوحة المفاتيح وGamepad.
- Player Controller: حركة walk / sprint / crouch وإصدار أصوات خطوات مجردة.
- Guard AI أولي: patrol / investigate / search / return، مع رؤية اتجاهية وLine of Sight.
- تفاعل قريب مع قاعدة 28 وحدة.
- مشهد الشقة في الفصل الأول: روتين الصباح، ظهور المرآة الخاطف، وعناصر تفاعل قريبة.
- ContentDatabase لتحميل ملفات JSON الأصلية داخل مشروع Godot.
- DialogueManager للحوارات والاختيارات وآثارها.
- QuestManager لتتبع الأهداف والتقدم وحفظه.
- GameState موحد لمتغيرات القصة والأدلة والمهام.
- SaveManager بحفظ JSON داخل `user://`.

## محتوى المشروع المحفوظ
- `docs/STORY_BIBLE.md` — المرجع السردي الأساسي.
- `data/` — الحوارات والمهام والألغاز ومخططات الحفظ.
- `prototype/` — نماذج HTML5 القديمة للاسترشاد السلوكي، وليست اللعبة النهائية.
- `docs/` — وثائق التصميم والتنفيذ وخطة النقل.

## اتجاه اللعبة
- ثمانية فصول وثلاث نهايات معتمدة في Story Bible.
- لا Waypoints أو أسهم أهداف أو Hints مباشرة أو Glow لحلول الألغاز.
- FX التفاعل يظهر فقط عند الاقتراب الشديد من أقرب عنصر صالح.
- قاعدة لعب واحدة لجميع المنصات؛ Windows أولاً، ثم Web وAndroid وiOS بعد التصدير والاختبار.

## الحالة والاختبارات
نواة Godot أُضيفت إلى المستودع، لكن لم يتم بعد فتحها وتشغيلها داخل Godot Editor أو بناء ملف Windows. لا تعتبر أي منصة مدعومة نهائياً قبل اختبار حزمة فعلية عليها. راجع [خارطة التطوير](docs/ROADMAP.md) لمعرفة ما اكتمل وما تبقى.
