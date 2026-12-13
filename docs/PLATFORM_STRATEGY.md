# استراتيجية المنصات — Godot 4 / Windows-first

## القرار
مشروع واحد متعدد المنصات باستخدام Godot 4، مع Windows 10/11 هدفاً أساسياً. Web وAndroid وiOS أهداف لاحقة تخضع لاختبارات التصدير والتشغيل.

## ترتيب الأولوية
1. Windows 10/11 — تجربة كاملة بلوحة المفاتيح والماوس وGamepad.
2. Web — نسخة تجريبية بعد التحقق من قيود Godot Web.
3. Android وiOS — واجهة لمس اختيارية؛ iOS يتطلب سلسلة أدوات Apple المناسبة.
4. منصات إضافية — تدرس بعد التحقق من الدعم الفعلي.

## بنية الإدخال
يفصل المشروع بين Gameplay Actions ومصادر الإدخال. طبقة `InputRouter` تحول Keyboard وGamepad وTouch إلى الأفعال نفسها. الأنظمة لا تعرف أي جهاز أرسل الفعل.

| الفعل | Windows | Gamepad | Touch |
|---|---|---|---|
| Move | WASD / Arrows | Left stick / D-pad | Virtual joystick |
| Interact | E / Space / Enter | South button | Interact button / tap |
| Sprint | Shift | قابل لإعادة التعيين | زر اختياري |
| Crouch | Ctrl | قابل لإعادة التعيين | زر اختياري |
| Pause | Esc | Menu | Pause button |

## Rendering / GPU compatibility
- Desktop target: Godot 4.4+ Forward+; Vulkan is preferred where supported, with Godot's Direct3D 12 fallback path on Windows.
- Compatibility renderer uses OpenGL and is the broad-compatibility fallback; Windows Direct3D 11 translation requires an ANGLE-enabled build and is not a native Godot 4 renderer.
- NVIDIA and AMD GPUs are supported through the graphics APIs their drivers expose; Intel integrated GPUs are eligible when they meet the renderer requirements.
- Intel Core and AMD Ryzen CPUs use the same x86-64 build; no vendor-specific CPU branch is required.
- Never expose an API as a live in-game switch unless the exported launcher/build can actually start with that driver.

## Windows UX
- نافذة قابلة لتغيير الحجم، مع Fullscreen عند التصدير.
- نسبة 16:9 مرجعية ودقة منطقية 640×360.
- Keyboard focus للقوائم ودعم الماوس وGamepad.
- عدم إظهار Touch controls على الكمبيوتر.
- إعدادات للصوت وحجم النص وإعادة تعيين المفاتيح.
- قوائم Options / Gameplay / Display / Graphics / Audio / Mouse & Keyboard / Controller.

## الهاتف والويب
- إظهار Touch UI عند اكتشاف اللمس أو اختياره يدوياً.
- عناصر التحكم ضمن safe areas ولا تغطي التفاعلات أو النصوص.
- Landscape هو اتجاه اللعب الأساسي.
- اختبار الأداء والذاكرة والحفظ والصوت على كل منصة.
- Web export قد يختلف عن سطح المكتب في دعم الخيوط والملفات والوسائط؛ يجب اختبار build فعلي.

## بوابة قبول المنصة
لا تعتبر اللعبة متعددة المنصات لمجرد أن المشروع يمكن تصديره نظرياً. يلزم بناء نسخة فعلية، اختبار المشاهد والحفظ والتحكم والأداء على المنصة، ثم توثيق النتيجة.
