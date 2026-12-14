# INSOMNIA — Godot 4.8 project

This is the new native game project. Open **this folder** in Godot 4.8-stable. The project and CI export target Godot 4.8. Desktop defaults to Forward+; mobile uses Compatibility as a fallback-oriented profile.

## First playable foundation
- Boot scene: `scenes/title_menu.tscn` (New Game / Continue / Settings / Quit); New Game starts `scenes/chapter_01_apartment.tscn`.
- Previous systems test room: `scenes/main.tscn`
- Chapter 01 implementation note: `../../docs/GODOT_MODULE_01_CHAPTER_01_APARTMENT.md`
- Unified keyboard/gamepad action map: `scripts/input_router.gd`
- Canonical JSON loader: `scripts/content_database.gd` and `data/`
- Data-driven dialogue and choices: `scripts/dialogue_manager.gd`
- JSON-driven quest objectives: `scripts/quest_manager.gd`
- Shared story state: `scripts/game_state.gd`
- Platform-neutral save API: `scripts/save_manager.gd`
- Player walk/sprint/crouch and emitted footstep noise.
- Guard patrol, hearing investigation, search, return and basic directional vision.
- Initial cover zones and a basic touch directional pad and interaction controls.
- Close-range interactions with the established 28-unit design radius.
- Chapter 01 apartment: morning routine quest, one-time mirror apparition, diegetic props and nearest-only interaction FX.
- Persistent settings service: `scripts/settings_manager.gd` (`user://insomnia_settings.cfg`).
- Settings menu: `scenes/settings_menu.tscn`, opened with Esc; categories include Options, Language, Gameplay, Display, Graphics, Audio, Mouse & Keyboard and Controller.
- Graphics presets Low / Medium / High / Ultra apply to 2D lights, shadows, CPU/GPU particles and effect groups (`insomnia_ambient_effects`, `insomnia_post_processing`).
- Display mode/resolution/VSync/FPS cap, dedicated Master/Music/SFX/Ambience/Dialogue audio buses and persistent keyboard rebinding.
- Typography: `scripts/typography_manager.gd` applies a restrained terminal-style UI font with script-specific fallbacks when bundled fonts are present. Run `../../tools/download_insomnia_fonts.ps1` from the repository root in PowerShell to download the licensed Noto font set into `fonts/`; keep `fonts/OFL.txt` with the assets. Missing font files safely fall back to Godot's default font.\n- Localization catalogue: `data/localization.json` with UI labels for English, Simplified Chinese, Spanish, French, German, Russian, Japanese, Korean and Arabic; Arabic UI switches to RTL layout.
- Localization and recording completion gates: `../../docs/LOCALIZATION_AND_VOICE_PLAN.md`.
- Independent interface, subtitle and voice language preferences are managed together in the single Language category. The voice selector accepts all nine supported languages; exact localized recordings play when installed, otherwise the voice manager falls back to English audio when available.
- Voice playback service: `scripts/voice_manager.gd`; recording manifest: `data/voice_manifest.json`. Current recorded-voice manifest targets Arabic and English: `audio/voice/{language}/{speaker}/{dialogue_id}_{line_number}.ogg`. Other voice languages are selectable but require their own recorded packs.
- The UI catalogue is localized; subtitle language is independent from voice language. Arabic and English are the only supported voice-over languages. Other subtitle locales remain separate text-localization work.ces are still outstanding. Missing translated lines retain their canonical source text, and missing recordings do not interrupt dialogue.

## Controls
- WASD / arrows: move
- E / Space / Enter: interact
- Shift: sprint
- Ctrl: crouch
- I: case-file status
- Esc: settings / pause menu
- Ctrl+F5: save; Ctrl+F9: load

## Important
This is the first migration foundation and a small systems test room, not the completed eight-chapter game. Existing HTML prototypes and canonical JSON/story documents remain in the repository as migration references. Graphics API selection is a startup/build-level preference, not a live renderer switch. Direct3D 12 is available to Forward+/Mobile on Godot 4.8+; Compatibility uses OpenGL, with Direct3D 11 translation only where an ANGLE-enabled build is provided. Several advanced graphics toggles are configuration hooks for effect systems still to be implemented. No final Windows/mobile export is claimed yet.

- Chapter 03 gameplay: `chapter_03_office.tscn` → `chapter_03_car_chase.tscn` → `chapter_03_metro.tscn` → `chapter_03_police_interview.tscn`. The chase uses its own driving controller; the interrogation loads canonical dialogue `D04_VANCE_INTERROGATION`.

- Chapter 04 scene flow: `chapter_04_safehouse.tscn` → `chapter_04_sewer_approach.tscn` → `chapter_04_hospital_basement.tscn`. The hospital scene uses canonical dialogue `D05_CROSS_REVELATION` and records the explosives receipt as evidence.


- Chapter 05: scenes/chapter_05_hunting_ghosts.tscn — curfew investigation, canonical Kai metro hallucination, and the three CH05 primary-device sites. Entry is connected from the Chapter 04 hospital receipt sequence. The chapter records ZeroDayDisarmed and Chapter05Complete after all three sites.


- Chapter 06: `scenes/chapter_06_betrayal_pit.tscn` — basement return, storage-room access, canonical Marcus betrayal dialogue, two Hollow waves, Marcus fight, detonator code-case recovery and exit.


## آخر تحديث للتطوير — Chapter 07
أُضيف الفصل السابع **Ascending into Hell**: دخول برج OmniCorp بعد تشتيت Maya للشرطة، الصعود عبر سلالم الخدمة، مواجهة Vance الحوارية الأصلية في الطابق 20، ثم الوصول إلى مدخل غرفة التحكم في الطابق 40. تم ربط نهاية الفصل السادس ببداية السابع وتسجيل حالة اكتمال الفصل. لم يتم اختبار المشروع داخل Godot 4.4 أو إنتاج نسخة Windows بعد.


## آخر تحديث — اكتمال مسار الفصل الثامن
أُضيف الفصل الأخير **The Mirror Fracture**: مواجهة Kai، لغز إعادة بناء الحقيقة من الكاميرات والصوت والمرآة والأدلة، الحوار الأصلي D09_KAI_FINAL_TRUTH، وتقييم النهايات الثلاث وفق شروط القصة. تم ربط الفصل السابع بالثامن وتسجيل نتيجة النهاية في GameState. لم يتم اختبار المشروع داخل Godot 4.4 أو إنشاء Windows build.


## تحديث الأنظمة المشتركة
- `PauseManager` يعمل كـ Autoload لفتح قائمة الإعدادات من جميع الفصول باستخدام زر Pause/Escape أو زر Start في وحدة التحكم.
- `PlayerController` يستعيد Stamina من `GameState` بدلاً من إعادة ملئها عند كل انتقال مشهد، ويحفظ تغيراتها أثناء الاستعادة.
- قائمة الإعدادات تسجل نفسها لتجنب فتح نسخ مكررة.
- لم يتم تنفيذ اختبار Godot 4.4 Parser/Runtime بعد.


## التحقق الآلي
أُضيف `.github/workflows/godot-validation.yml` لتشغيل Godot 4.4 Headless: استيراد وتحليل المشروع، ثم smoke test للمشهد الابتدائي. راجع تبويب Actions لمعرفة نتيجة التنفيذ؛ لم تكن هناك نتيجة تشغيل متاحة وقت هذا التحديث.


## شاشة العنوان
نقطة بدء المشروع هي `res://scenes/title_menu.tscn`. تتضمن New Game وContinue وSettings وQuit. لا يتاح Continue إلا عند وجود ملف حفظ بصيغة متوافقة يحتوي على مشهد checkpoint صالح. يتم استرجاع المشهد وموضع اللاعب وHealth/Stamina من خلال SaveManager.


## نتيجة التحقق في Godot 4.4
نجح فحص GitHub Actions: تحليل واستيراد المشروع، اختبار تشغيل شاشة العنوان، ثم فتح جميع ملفات المشاهد الـ24 الموجودة في `scenes/` منفردة بوضع Headless. اختبار المشاهد لا يغطي بعد تفاعلات اللاعب أو الانتقالات الكاملة أو دورة الحفظ والتحميل أو Windows export.


## تدقيق الحفظ ومصادر البيانات — الدفعة 41
- يفحص SaveManager بنية ملف الحفظ وبيانات GameState وcheckpoint وموضع اللاعب وموارده قبل قبول Continue أو استيراد التقدم.
- لا يُكتب checkpoint إذا لم يكن هناك لاعب صالح في المشهد النشط.
- ContentDatabase لا يحمّل ملف `chapter_02_seven_rules.json` المؤقت؛ المهام والحوارات النشطة تأتي من `data/dialogue_and_quests.json`.
- لم يتم بعد اختبار الحفظ/التحميل التفاعلي أو اللعب الكامل داخل Godot 4.4، ولم يتم إنتاج Windows export.


## Save data validation — Batch 42
Save import now validates values, quest/evidence arrays, evidence records, puzzle flags, and active quest/objective structures before applying any restored state. Continue validation rejects incomplete envelopes using the same active-quest structure check. Headless CI is pending for this change; interactive save/restore and Windows export remain unverified.

- Headless save-state test: `tests/save_state_validation.gd` covers valid import, malformed active quest rejection, atomic state preservation, and invalid evidence-record rejection. It is now part of the Godot CI workflow; check the latest Actions run for its result.

## Canonical story reference validation — Batch 43
The Chapter 05 Kai metro dialogue call now uses the canonical `D06_KAI_METRO_HALLUCINATION` ID from `data/dialogue_and_quests.json`. `../../tools/validate_content_refs.py` checks literal quest, objective, and dialogue references in chapter scripts; GitHub Actions runs it before Godot import/smoke tests. Dynamically assembled IDs are outside this static check. Interactive gameplay and Windows export remain unverified.

## Checkpoint restoration — Batch 44
Chapter initialization no longer overwrites restored story values when loading a checkpoint in Chapters 03–08. Local progress snapshots are stored in `GameState.puzzle_flags` for Chapters 05–08: Zero Day sites, Chapter 06 waves/boss/case, Chapter 07 floor progression and Vance dialogue gate, and Chapter 08 boss/countdown/cutscene/ending state. The save format remains unchanged. Headless CI validates parsing and scene startup; interactive Continue/reload behavior still needs in-game verification, and no Windows export is claimed.

## Story graph and nested checkpoint tests — Batch 45
The static validator now requires every `chapter_01`–`chapter_08` scene file to be reachable from the configured New Game scene. The save-state test also round-trips nested progress snapshots for Chapters 05–08, including serialized enemy-wave entries. Workflow runs 44 and 45 both passed validation, parsing, startup, save-state tests and all scene smoke tests. Interactive Continue and Windows export remain unverified.

## Windows x86_64 export and installer
- Preset: `export_presets.cfg` → `Windows Desktop`.
- Workflow: `../../.github/workflows/godot-windows-export.yml` exports the Godot 4.4 release, builds a portable EXE + PCK package, and creates an Inno Setup installer.
- The installer is per-user (no administrator prompt), installs under LocalAppData, adds a Start Menu shortcut, offers an optional Desktop shortcut, and includes an uninstaller.
- Successful Windows CI run: [Windows Export + Installer Test](https://github.com/xDANNNx/INSOMNIA-THE-HOLLOW-CITY/actions/runs/49275522654).
- CI verifies the portable executable, compiles the installer, silently installs it, checks the EXE/PCK files, launches the installed game Headless with no Godot runtime errors, uninstalls it, and verifies that the installation directory is removed.
- Artifacts: `INSOMNIA-Windows-Installer-x64` and `INSOMNIA-Windows-x86_64`, retained for 90 days (until 14 March 2027).
- This is an automated Headless startup check, not interactive playtesting. Code signing is still outstanding; the game is not a final release.


## Opening cinematic — implementation update
- The opening sequence is now a 90-second, eight-shot procedural cinematic: clock, New-Veron skyline, Alex's apartment, mirror apparition, personal-object inserts, subway, surveillance wall, and title reveal.
- The sequence preserves the four-colour pixel-noir direction, supports keyboard/mouse/touch/gamepad skip input, and transitions into the Chapter 01 apartment.
- The opening tagline and skip prompt now read from the global localization catalogue in all nine UI languages.
- The content-reference validator checks that the eight shot durations sum to the declared total and that every locale contains both opening strings.
- CI validation for this latest source update is pending. This is source implementation, not a claim of new runtime certification. The latest previously recorded Windows installer workflow passed its export, launch, installation and uninstall checks, but does not constitute interactive campaign playtesting.


## Godot 4.8 migration and local editor refresh
- Required editor: Godot 4.8-stable (standard Windows x86_64 build; this project uses GDScript, not C#).
- The project feature version is pinned to 4.8 and both CI validation and Windows export use Godot 4.8.0.
- Do not copy an older `.godot/` cache into a new checkout. Close the editor, extract a fresh repository ZIP into a new folder, then import `game/godot/project.godot`.
- The save manager intentionally does not use `SceneTree.scene_changed`. It observes root child entry and defers checkpoint capture until Godot assigns `current_scene`.
- If an editor still shows a source line using `get_tree().scene_changed`, it is not reading the current `main` branch file. Verify the project path shown by Project Manager and open `game/godot/project.godot` from the freshly extracted checkout.
- Passing CI import and scene smoke tests verifies parser/runtime startup only; it does not certify the complete campaign or all gameplay branches.
