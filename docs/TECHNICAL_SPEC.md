# المواصفات التقنية — Godot 4

## إعداد المشروع
- Godot 4 + GDScript.
- Compatibility Renderer (GL Compatibility) كبداية لاستهداف أجهزة متنوعة.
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

## معايير القبول
- لا تزيد سرعة الحركة القطرية.
- لا يرى الحارس اللاعب عبر الجدران.
- يتطابق نطاق FX والتفاعل مع 28 وحدة.
- الحفظ والاستعادة لا يفقدان الأدلة أو الاختيارات.
- لا تعلن منصة مدعومة قبل بناء واختبار نسخة فعلية عليها.
