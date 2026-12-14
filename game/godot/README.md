# INSOMNIA: THE HOLLOW CITY — Godot 4.8

هذا هو مشروع اللعبة الأصلي. افتح `project.godot` في Godot 4.8-stable. يعمل المشروع بدقة مرجعية 640×360 وعلى Compatibility Renderer، وتبني CI نسخة Windows x64 باستخدام Godot 4.8.

## الحالة الحالية

- يحتوي المشروع على مسارات لعب للفصول الثمانية، وثلاثة شروط للنهاية، وشاشة عنوان وإعدادات وحفظ واستكمال.
- الفصول تشترك في لوحة Pixel Noir باردة من أربعة ألوان فقط، ومعالجة أرضية isometric خفيفة. تبقى الرسوم الحالية إجرائية وجزء من الشخصيات والبيئات ينتظر الأصول النهائية والتحريك.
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
- `scripts/noir_world_treatment.gd`: الأرضية المائلة واللمسات البصرية المشتركة للفصول.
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

Pixel Noir مائل للـisometric، بأربع درجات باردة (`#D8E2DC`, `#9DB4C0`, `#5C6B73`, `#253237`)، حواف وظلال صلبة، هندسة معمارية مقروءة، وإضاءة ومؤثرات قليلة. المرجع الكامل في [Art Bible](../../docs/ART_BIBLE.md)، وحالة النواقص في [Release Readiness](../../docs/RELEASE_READINESS.md) و[Godot 4.8 Audit](../../docs/GODOT_48_AUDIT.md).
