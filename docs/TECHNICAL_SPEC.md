# المواصفات التقنية — Godot 4

## إعداد المشروع
- Godot 4.8-stable + typed GDScript 2.0.
- Windows desktop: Compatibility renderer (OpenGL) للإصدار الحالي.
- يمكن تقييم Forward+ بعد اختبار الأجهزة ودعم RenderingDevice؛ إعداد الإصدار الحالي يطابق Compatibility renderer.
- Mobile profile: Compatibility كبداية، ويُعاد تقييمه بعد اختبار أجهزة فعلية.
- Direct3D 11 ليس Backend أصلياً في Godot 4؛ يمكن أن يظهر عبر ANGLE فقط إذا تم تضمينه في build خاص.
- Canvas مرجعي 640×360 مع Stretch Mode مناسب للحفاظ على نسبة العرض.
- Pixel Art nearest-neighbor وتجنب antialiasing.
- Windows 10/11 هو هدف التطوير والاختبار الأول.
- المشاهد والبيانات والأنظمة مشتركة بين المنصات.

## البنية الحالية
| المسار | المسؤولية |
|---|---|
| `game/godot/project.godot` | إعدادات المشروع والمشهد الرئيسي وAutoloads |
| `scripts/input_router.gd` | ربط Keyboard وGamepad بأفعال موحدة |
| `scripts/game_state.gd` | متغيرات القصة والأدلة والمهام والألغاز |
| `scripts/save_manager.gd` | حفظ واستعادة JSON عبر user:// |
| `scripts/player_controller.gd` | حركة اللاعب وأوضاع الحركة وإصدار الضوضاء |
| `scripts/guard_ai.gd` | حالات الحارس والرؤية والاستماع |
| `scripts/interactable.gd` | عناصر التفاعل وقاعدة المسافة |
| `scripts/main.gd` | غرفة اختبار الأنظمة الأولية |
| `scripts/settings_manager.gd` | إعدادات المستخدم الدائمة وتطبيق العرض والصوت |
| `scripts/settings_menu.gd` | واجهة إعدادات الفئات وإعادة تعيين لوحة المفاتيح |

## متغيرات القصة
Insomnia، Trust_Maya، Influence_Kai، Suspicion_Vance، Clues_Collected، Alerts، CurrentChapter، CurrentDayPhase، Health، Stamina، ApartmentReportChoice، وحالات تقدم القصة كما وردت في JSON.

## عقد الإدخال
تقرأ أنظمة اللعب أفعالاً مثل `move_left` و`move_right` و`interact` و`sprint` و`crouch`. لا تضع فحص مفاتيح أو أحداث لمس مباشرة داخل منطق القصة. يجب أن تستدعي Touch UI الأفعال نفسها.

## الذكاء الاصطناعي والتسلل
- حالات الحارس: patrol، investigate، search، return؛ تضاف chase عند اكتمال تصميمها واختبارها.
- الرؤية اتجاهية ومحدودة بالمسافة وخط النظر.
- الضوضاء مجرد أحداث لعب ذات نطاقات مختلفة، وليست محاكاة صوتية واقعية.
- حركة الحارس الحالية Steering أولي؛ يلزم Pathfinding واعٍ بالعوائق قبل اعتماد مشاهد كبيرة.

## الحفظ
- Save JSON بإصدار schema.
- يشمل متغيرات القصة، الفصل، المهام المكتملة، الأدلة، وعلامات الألغاز.
- يستخدم Godot `user://` لتكييف مسار التخزين حسب المنصة.
- يجب إضافة ترحيل Schema عند تغيير بنية الحفظ.

## نظام اللغات والصوت
- `LocalizationManager` يحمّل `data/localization.json` ويقدم واجهة قابلة للتوسعة لتسع لغات: en, zh_CN, es, fr, de, ru, ja, ko, ar.
- لغة الواجهة مستقلة عن لغة الترجمة النصية، والعربية تحول اتجاه واجهة الإعدادات إلى RTL.
- لغة أصوات الشخصيات منفصلة ومحصورة حالياً بالإنجليزية والعربية، وتُحمّل ملفات OGG بحسب معرف الحوار والمتحدث ورقم السطر.
- `VoiceManager` يتعامل بأمان مع غياب التسجيلات، لكن ملفات التسجيلات الفعلية غير موجودة بعد. كما أن جداول ترجمة الحوارات السردية للغات التسع لم تُستكمل؛ النص الأصلي يبقى ظاهراً عند غياب الترجمة.

## إعدادات المستخدم
- تحفظ منفصلة عن Save Game في `user://insomnia_settings.cfg`.
- الفئات: Options، Gameplay، Display، Graphics، Audio، Mouse & Keyboard، Controller.
- ملفات Low/Medium/High/Ultra تتحكم بقيم جودة الإضاءة والظلال والمؤثرات والجسيمات.
- Resolution، Window Mode، VSync، FPS cap، ومستويات الصوت تطبق عبر خدمات Godot.
- Graphics API/Renderer اختيار بدء تشغيل/build؛ لا يمكن تبديله أثناء التشغيل.
- SettingsManager يطبق ملفات الجودة على `GPUParticles2D` و`CPUParticles2D` و`Light2D`، وعلى مجموعات `insomnia_ambient_effects` و`insomnia_post_processing`.
- لا تزال المشاهد الحالية تفتقر إلى معظم مؤثرات الإضاءة والجسيمات النهائية؛ ربط العقد لا يعني أن المؤثرات الفنية نفسها اكتملت.

## معايير القبول
- لا تزيد سرعة الحركة القطرية.
- لا يرى الحارس اللاعب عبر الجدران.
- يتطابق نطاق FX والتفاعل مع 28 وحدة.
- الحفظ والاستعادة لا يفقدان الأدلة أو الاختيارات.
- لا تعلن منصة مدعومة قبل بناء واختبار نسخة فعلية عليها.
