# خارطة التطوير — INSOMNIA: THE HOLLOW CITY

## المرحلة 1 — الرؤية والمحتوى
- [x] تثبيت Story Bible والشخصيات والفصول والنهايات.
- [x] إعداد Game Design وArt Bible وTechnical Specification.
- [x] إعداد بيانات الحوارات والمهام للفصول الثمانية.
- [x] تصميم الألغاز الثمانية وقواعد Discovery-first.
- [x] توثيق Windows-first ومتطلبات تعدد المنصات.

## المرحلة 2 — نماذج السلوك السابقة
- [x] نموذج HTML5 للفصل الأول مع أدلة واستنتاج وحفظ محلي.
- [x] نموذج الفصل الثاني: Seven Rules.
- [x] نموذج OmniCorp للتسلل والتغطية والحارس.
- [x] توثيق المشي والركض والانحناء وسماع الخطوات.
- [x] توثيق قاعدة FX التفاعل عند 28 وحدة.
- [x] حفظ النماذج كمرجع سلوكي وعدم حذفها أثناء النقل.

## المرحلة 3 — تأسيس Godot 4
- [x] إنشاء `game/godot/project.godot` ومشهد الإقلاع.
- [x] إعداد Desktop Forward+ مع OpenGL fallback وMobile Compatibility ودقة مرجعية 640×360.
- [x] إنشاء InputRouter للوحة المفاتيح وGamepad.
- [x] إنشاء GameState لمتغيرات القصة والأدلة والمهام.
- [x] إنشاء SaveManager بإصدار JSON و`user://`.
- [x] إنشاء PlayerController للمشي والركض والانحناء وأصوات الخطوات.
- [x] إنشاء GuardAI بحالات patrol/investigate/search/return.
- [x] إنشاء Interactable وقاعدة الاقتراب.
- [x] إنشاء غرفة اختبار أولية تربط الأنظمة.
- [x] إضافة ContentDatabase لتحميل ملفات JSON الأصلية داخل المشروع.
- [x] إضافة DialogueManager لتشغيل الحوارات والاختيارات وتطبيق آثارها من البيانات.
- [x] إضافة QuestManager لتتبع أهداف المهام وتقدمها وحفظها.
- [ ] فتح المشروع وتشغيله في Godot Editor والتحقق من أخطاء الاستيراد والـ scripts.
- [ ] تصحيح كل أخطاء التشغيل وتثبيت أول build داخلي.

## المرحلة 4 — Vertical Slice كامل
- [ ] إكمال غرفة OmniCorp: collision، cover، رؤية، صوت، بحث، chase، alerts وcheckpoint.
- [x] إنشاء مشهد الشقة للفصل الأول مع روتين الصباح وظهور المرآة والتفاعل القريب.
- [ ] إضافة واجهة HUD وCase File وقراءة المستندات.
- [ ] ربط أدلة Chapter 01 وChapter 02 بحفظ موحد.
- [ ] إضافة Touch UI وGamepad prompts دون تغيير منطق اللعب.
- [ ] إضافة Y-sorting والكاميرا وحدود المشهد.
- [ ] اختبار الأداء والحفظ والتحميل على Windows.

## المرحلة 5 — أنظمة اللعب المشتركة
- [ ] Dialogue runner مع الاختيارات والتبعات.
- [ ] Quest graph وتقدم الفصول من JSON.
- [ ] Puzzle framework للألغاز الثمانية دون Hints مباشرة.
- [ ] Combat وStamina وBoss encounters.
- [ ] Insomnia effects والهلوسات والصوت.
- [ ] Evidence journal مع ملاحظات اللاعب دون تقديم الحلول.
- [x] تأسيس SettingsManager وحفظ التفضيلات وإعدادات Display/Audio.
- [x] قائمة Settings بفئات Options / Gameplay / Display / Graphics / Audio / Mouse & Keyboard / Controller.
- [x] ملفات جودة Low / Medium / High / Ultra وإعادة تعيين مفاتيح لوحة المفاتيح.
- [x] ربط SettingsManager بعقد GPUParticles2D / CPUParticles2D / Light2D ومجموعات المؤثرات البيئية وPost-processing.
- [ ] إضافة المؤثرات الفنية الفعلية إلى مشاهد اللعبة وضبطها بصرياً لكل ملف جودة.
- [ ] اختبار إعدادات الدقة وVSync والصوت وإعادة التعيين على Windows.
- [ ] إعداد مشغّل/حزم منفصلة للتحكم بGraphics API عند بدء التشغيل.

## المرحلة 6 — محتوى الفصول
- [ ] الفصل الأول: Cadence of the Dead.
- [ ] الفصل الثاني: The Seven Rules.
- [ ] الفصل الثالث: Project Ash.
- [ ] الفصل الرابع: The Web of Lies.
- [ ] الفصل الخامس: Hunting Ghosts.
- [ ] الفصل السادس: Betrayal in the Pit.
- [ ] الفصل السابع: Ascending into Hell.
- [ ] الفصل الثامن: The Mirror Fracture.
- [ ] المهام الجانبية والنهايات الثلاث كما هي في Story Bible.

## المرحلة 7 — التصدير والاختبار
- [ ] اختبار Godot project على Windows 10/11.
- [ ] بناء نسخة Windows قابلة للتشغيل ثم Installer.
- [ ] اختبار Web export.
- [ ] اختبار Android وiOS على أجهزة فعلية.
- [ ] اختبار Gamepad وTouch وSave migration.
- [ ] تحسين الأداء والصوت والواجهة وإصلاح الأخطاء.

## الحالة الحالية
تم إنشاء هيكل مشروع Godot 4 وأنظمة اللعب المشتركة الأولية، وأضيف مشهد الشقة للفصل الأول كأول مقطع لعب مصغر. تم تحديث وثائق القرار التقني لتصبح Godot 4 مع الإبقاء على النماذج السابقة والبيانات والقصة. **لم يتم بعد تشغيل المشروع في Godot Editor أو اختبار المشهد على Windows**؛ لذلك تعتبر هذه مرحلة تأسيس مصدرية وليست Vertical Slice معتمدة أو إصداراً قابلاً للتوزيع.
