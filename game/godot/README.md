# INSOMNIA: THE HOLLOW CITY — Godot 4.8

هذا هو مشروع اللعبة الأصلي. افتح `project.godot` في Godot 4.8-stable. يعمل المشروع بدقة مرجعية 640×360 وعلى Compatibility Renderer، وتبني CI نسخة Windows x64 باستخدام Godot 4.8.

## الحالة الحالية

- يحتوي المشروع على مسارات لعب للفصول الثمانية، وثلاثة شروط للنهاية، وشاشة عنوان وإعدادات وحفظ واستكمال. أضيف فهرس توسعة من 12 مستوى في `GameManager`؛ المستويات 9–12 تعيد استخدام مشاهد الحملة الحالية حتى تُنفذ خرائطها الخاصة.
- دُمجت حزمة Godot 4.8 المرفقة في `insomnia_hollow_city_assets_godot48/assets/`. يستخدم فصل الشارع لوحة Chapter 01 المرسومة من الحزمة وخلفية قصّها، وشخصية اللاعب وأصول الواجهة، مع تفاعل المترو ومصادمات الطريق.
- ملف `level_01_the_alley.png` داخل الحزمة يحمل فعلياً عنوان "Level 5: Industrial Yard"؛ لذلك يعتمد مشهد البداية لوحة "Chapter 1: The Hollow Entry" المطابقة للقصة بدلاً منه.
- الفصول تشترك في لوحة Pixel Noir الباردة ذات الدرجات الأربع (`#0B131E`, `#1C3144`, `#4A707A`, `#94B0B7`). تبقى بعض البيئات والشخصيات إجرائية وتنتظر أصولاً وتحريكاً إضافيين.
- يوجد فحص Headless لاستيراد المشروع واختبار الحفظ والحوار وفتح المشاهد. هذا الفحص لا يغطي لعب الحملة كاملاً أو توازنها.
- التسجيلات الصوتية النهائية، الموسيقى والمؤثرات، واختبار اللعب البشري على Windows ما زالت مطلوبة قبل اعتبار اللعبة مكتملة.

## التشغيل

1. افتح Godot 4.8 واستخدم **Import** لتحديد هذا المجلد أو `project.godot`.
2. شغّل مشهد العنوان `scenes/title_menu.tscn`.
3. شغّل التحقق الآلي من جذر المستودع: `python tools/validate_content_refs.py`، ثم استخدم `.github/workflows/godot-validation.yml` لفحوص Godot 4.8.

## الأنظمة والبيانات

- `scripts/player_controller.gd`: الحركة والركض والانحناء والصحة والتحمل.
- `scripts/guard_ai.gd`, `scripts/security_camera.gd`, `scripts/security_alarm.gd`: الرؤية والصوت والمطاردة والإنذار.
- `scripts/dialogue_manager.gd`, `scripts/quest_manager.gd`, `scripts/game_state.gd`: الحوار والاختيارات والمهام وحالة القصة.
- `scripts/save_manager.gd`: الحفظ والاستعادة والتحقق من بيانات التقدم.
- `scripts/noir_world_treatment.gd`: دوال رسم أرضيات 2:1 محدودة داخل مشاهد الفصول.
- `scripts/player_isometric.gd`, `scripts/game_manager.gd`, `scripts/dialogue_ui.gd`, `scripts/interactable_object.gd`: واجهات التشغيل الجديدة، الحركة المائلة، إدارة مستويات التوسعة، وربط الحوار والتفاعلات.
- `scenes/MainMenu.tscn`, `scenes/Player.tscn`, `scenes/HUD.tscn`, `scenes/Level_01_TheAlley.tscn`: مشاهد Godot 4.8 جاهزة للفتح والتجربة.
- `data/`: الحوارات والمهام والترجمة ومخططات الحفظ وبيان الصوت.
- `tests/`: اختبارات Headless للحفظ والحوار.
- `export_presets.cfg`: تصدير Windows x64. GitHub Actions يبني النسخة المحمولة والمُثبّت ويختبر التثبيت والتشغيل والإزالة.

## التحكم

- WASD أو الأسهم: حركة
- E أو Space أو Enter: تفاعل
- Shift: ركض — Ctrl: انحناء
- I: ملف القضية — Esc: إيقاف/إعدادات
- Ctrl+F5: حفظ يدوي — Ctrl+F9: تحميل

## اتجاه الفن

Pixel Noir مائل للـisometric، بأربع درجات باردة (`#0B131E`, `#1C3144`, `#4A707A`, `#94B0B7`)، حواف وظلال صلبة، هندسة معمارية مقروءة، وإضاءة ومؤثرات قليلة. اختصار المصباح اليدوي **F**. المرجع الكامل في [Art Bible](../../docs/ART_BIBLE.md)، وحالة النواقص في [Release Readiness](../../docs/RELEASE_READINESS.md) و[Godot 4.8 Audit](../../docs/GODOT_48_AUDIT.md).
