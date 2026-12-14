# INSOMNIA: THE HOLLOW CITY — Godot 4.8

مشروع اللعبة الأصلي. افتح `project.godot` في Godot 4.8-stable. الدقة المرجعية 640×360 وCompatibility Renderer.

## التشغيل
1. افتح Godot 4.8 واختر Import ثم `game/godot/project.godot`.
2. شغّل `scenes/title_menu.tscn`.
3. التحكم: WASD/الأسهم للحركة، E للتفاعل، Shift للركض، Ctrl للانحناء، I لملف القضية، Esc للإيقاف، Ctrl+F5 للحفظ، Ctrl+F9 للتحميل.

## البنية
- `scripts/`: أنظمة اللعب، الذكاء الاصطناعي، الحوار، الحفظ، الفصول.
- `scenes/`: شاشة العنوان ومشاهد الفصول.
- `data/`: الحوارات والمهام والترجمة.
- `assets/iso/`: أطلس الأصول ومجموعة البيئة المشتركة لكل الفصول.
- `scripts/iso_world_kit.gd`: بناء زخارف البيئة 2.5D بحسب نوع الموقع في جميع الفصول.\n- `shaders/pixel_noir_4color.gdshader`: فرض لوحة الألوان على كامل المشهد.

## الحالة
المشروع يحتوي أنظمة ومشاهد لعب أولية، لكنه لا يزال يحتاج اختبار Runtime شامل وتدقيقاً بصرياً داخل Godot قبل وصفه بأنه إصدار نهائي. راجع `docs/GODOT_48_AUDIT.md` و`docs/RELEASE_READINESS.md`.

## الاتجاه الفني
2.5D Isometric Pixel Noir بإسقاط أرضي 2:1، أرضيات 64×32، Y-sort على مستوى القدم، وحواف حادة. اللوحة الوحيدة: `#0B131E`, `#1C3144`, `#4A707A`, `#94B0B7`. المرجع في `docs/ART_BIBLE.md`.
