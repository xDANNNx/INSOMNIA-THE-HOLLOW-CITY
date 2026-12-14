extends Control
## Wordless opening cinematic. All imagery is procedural and uses the game's four-colour palette.

const C_LIGHT := Color("#D8E2DC")
const C_MID := Color("#9DB4C0")
const C_SHADOW := Color("#5C6B73")
const C_DEEP := Color("#253237")
const C_BLACK := Color("#10191D")
const SHOT_LENGTHS := [5.0, 6.0, 6.0, 6.0, 7.0]
const TOTAL_LENGTH := 30.0

var elapsed := 0.0
var ending_timer := 0.0
var finishing := false
var title_label: Label
var hint_label: Label
var overlay: ColorRect
var _scene_changed := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_overlay_ui()
	queue_redraw()

func _build_overlay_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	title_label = Label.new()
	title_label.text = "INSOMNIA"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title_label.position = Vector2(-220, 66)
	title_label.size = Vector2(440, 54)
	title_label.add_theme_font_size_override("font_size", 34)
	title_label.add_theme_color_override("font_color", C_LIGHT)
	title_label.modulate.a = 0.0
	root.add_child(title_label)
	var subtitle := Label.new()
	subtitle.text = "THE HOLLOW CITY"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	subtitle.position = Vector2(-220, 112)
	subtitle.size = Vector2(440, 24)
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", C_MID)
	subtitle.modulate.a = 0.0
	root.add_child(subtitle)
	hint_label = Label.new()
	hint_label.text = "PRESS ANY KEY TO SKIP"
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.offset_top = -28
	hint_label.offset_bottom = -10
	hint_label.add_theme_font_size_override("font_size", 8)
	hint_label.add_theme_color_override("font_color", C_SHADOW)
	root.add_child(hint_label)
	var tween := create_tween()
	tween.tween_interval(24.0)
	tween.tween_property(hint_label, "modulate:a", 0.0, 0.5)

func _process(delta: float) -> void:
	if finishing:
		ending_timer += delta
		if ending_timer >= 0.55:
			_go_to_first_chapter()
		return
	elapsed += delta
	if elapsed >= TOTAL_LENGTH:
		finishing = true
		ending_timer = 0.0
		var fade := create_tween()
		fade.tween_property(title_label, "modulate:a", 0.0, 0.45)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if finishing:
		return
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventJoypadButton:
		if event.is_pressed():
			finishing = true
			ending_timer = 0.0
			get_viewport().set_input_as_handled()

func _go_to_first_chapter() -> void:
	if _scene_changed:
		return
	_scene_changed = true
	get_tree().change_scene_to_file("res://scenes/chapter_01_apartment.tscn")

func _shot_index() -> int:
	var cursor := 0.0
	for i in range(SHOT_LENGTHS.size()):
		cursor += float(SHOT_LENGTHS[i])
		if elapsed < cursor:
			return i
	return SHOT_LENGTHS.size() - 1

func _shot_progress(index: int) -> float:
	var start := 0.0
	for i in range(index):
		start += float(SHOT_LENGTHS[i])
	return clampf((elapsed - start) / float(SHOT_LENGTHS[index]), 0.0, 1.0)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), C_BLACK)
	var shot := _shot_index()
	var p := _shot_progress(shot)
	match shot:
		0: _draw_clock(p)
		1: _draw_apartment(p)
		2: _draw_mirror(p)
		3: _draw_metro(p)
		4: _draw_city(p)
	_draw_film_frame()
	var fade_in := clampf(elapsed / 1.1, 0.0, 1.0)
	var fade_out := clampf((TOTAL_LENGTH - elapsed) / 0.8, 0.0, 1.0)
	var alpha := 1.0 - minf(fade_in, fade_out)
	if finishing:
		alpha = maxf(alpha, clampf(ending_timer / 0.55, 0.0, 1.0))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, alpha))

func _draw_clock(p: float) -> void:
	var center := Vector2(320, 180)
	var radius := 91.0 + sin(p * PI) * 5.0
	draw_circle(center, radius + 9.0, C_DEEP)
	draw_arc(center, radius, 0.0, TAU, 96, C_MID, 2.0)
	for i in range(12):
		var angle := float(i) * TAU / 12.0
		var a := center + Vector2(cos(angle), sin(angle)) * (radius - 8.0)
		var b := center + Vector2(cos(angle), sin(angle)) * (radius - (18.0 if i % 3 == 0 else 12.0))
		draw_line(a, b, C_LIGHT if i % 3 == 0 else C_SHADOW, 2.0)
	var minute_angle := -PI / 2.0 + elapsed * 0.22
	var second_angle := -PI / 2.0 + elapsed * 2.1
	draw_line(center, center + Vector2(cos(minute_angle), sin(minute_angle)) * 58.0, C_LIGHT, 3.0)
	draw_line(center, center + Vector2(cos(second_angle), sin(second_angle)) * 76.0, C_MID, 1.0)
	draw_circle(center, 4.0, C_LIGHT)
	draw_string(ThemeDB.fallback_font, Vector2(286, 300), "03:17", HORIZONTAL_ALIGNMENT_CENTER, 68, 24, C_MID)
	if p > 0.55:
		draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, (p - 0.55) * 1.8))

func _draw_apartment(p: float) -> void:
	var shift := p * 22.0
	draw_rect(Rect2(40 - shift, 55, 560, 260), C_DEEP)
	draw_rect(Rect2(56 - shift, 72, 528, 226), C_SHADOW)
	draw_rect(Rect2(84 - shift, 88, 190, 7), C_BLACK)
	draw_rect(Rect2(84 - shift, 95, 7, 140), C_BLACK)
	draw_rect(Rect2(440 - shift, 88, 112, 170), C_BLACK)
	draw_rect(Rect2(450 - shift, 98, 92, 150), C_SHADOW)
	draw_rect(Rect2(470 - shift, 116, 50, 112), C_DEEP)
	draw_rect(Rect2(110 - shift, 230, 210, 24), C_DEEP)
	draw_rect(Rect2(126 - shift, 210, 176, 20), C_MID)
	draw_rect(Rect2(138 - shift, 196, 52, 14), C_LIGHT)
	draw_rect(Rect2(202 - shift, 218, 96, 10), C_SHADOW)
	# A narrow window slowly reveals the dead city outside.
	draw_rect(Rect2(344 - shift * 0.4, 92, 70, 118), C_BLACK)
	for i in range(5):
		var x := 350.0 - shift * 0.4 + float(i) * 14.0
		draw_rect(Rect2(x, 142.0 + float((i * 17) % 34), 7, 58), C_MID)
	_draw_caption("ALEX MERCER", 0.0, 0.0, C_MID)

func _draw_mirror(p: float) -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("#182326"))
	draw_rect(Rect2(202, 30, 236, 300), C_BLACK)
	draw_rect(Rect2(211, 39, 218, 282), C_SHADOW)
	draw_rect(Rect2(220, 48, 200, 264), C_DEEP)
	var pulse := absf(sin(elapsed * 5.0))
	# Alex's reflection is deliberately incomplete; Kai appears only in the mirror.
	draw_circle(Vector2(320, 124), 31, C_MID)
	draw_rect(Rect2(286, 155, 68, 112), C_SHADOW)
	draw_rect(Rect2(292, 104, 56, 15), C_DEEP)
	var kai_alpha := clampf((p - 0.32) * 2.8, 0.0, 1.0) * (0.72 + pulse * 0.18)
	draw_circle(Vector2(320, 122), 29, Color(C_BLACK, kai_alpha))
	draw_rect(Rect2(288, 116, 64, 11), Color(C_BLACK, kai_alpha))
	draw_rect(Rect2(296, 157, 48, 102), Color(C_BLACK, kai_alpha))
	draw_line(Vector2(320, 44), Vector2(320, 314), Color(C_MID, 0.35), 1.0)
	if p > 0.78:
		draw_rect(Rect2(0, 0, 640, 360), Color(C_LIGHT, (p - 0.78) * 0.35))

func _draw_metro(p: float) -> void:
	draw_rect(Rect2(0, 0, 640, 360), C_DEEP)
	var squeeze := p * 36.0
	var tunnel := PackedVector2Array([Vector2(30 + squeeze, 0), Vector2(610 - squeeze, 0), Vector2(420, 360), Vector2(220, 360)])
	draw_colored_polygon(tunnel, C_SHADOW)
	draw_polyline(PackedVector2Array([tunnel[0], tunnel[1], tunnel[2], tunnel[3], tunnel[0]]), C_MID, 3.0)
	for i in range(7):
		var y := 35.0 + float(i) * 43.0
		var half := 35.0 + y * 0.42
		draw_line(Vector2(320 - half, y), Vector2(320 + half, y), C_DEEP, 3.0)
	var light_x := lerpf(560.0, 320.0, p)
	draw_circle(Vector2(light_x, 180), 17.0 + p * 28.0, C_LIGHT)
	draw_circle(Vector2(light_x, 180), 31.0 + p * 40.0, Color(C_MID, 0.12))
	draw_rect(Rect2(0, 276, 640, 84), C_BLACK)
	draw_line(Vector2(0, 292), Vector2(640, 292), C_MID, 2.0)
	draw_line(Vector2(0, 326), Vector2(640, 326), C_SHADOW, 2.0)
	_draw_caption("KAI", 0.0, 0.0, C_LIGHT)

func _draw_city(p: float) -> void:
	draw_rect(Rect2(0, 0, 640, 360), C_BLACK)
	for i in range(14):
		var x := float(i) * 49.0 - 18.0
		var h := 70.0 + float((i * 37) % 150)
		draw_rect(Rect2(x, 270.0 - h, 36, h), C_DEEP)
		for w in range(3):
			for hrow in range(5):
				if (i + w + hrow) % 3 != 0:
					draw_rect(Rect2(x + 6.0 + float(w) * 10.0, 278.0 - h + float(hrow) * 20.0, 4, 7), C_SHADOW)
	# The OmniCorp tower is the only lit structure.
	draw_rect(Rect2(276, 38, 88, 232), C_SHADOW)
	draw_rect(Rect2(288, 25, 64, 13), C_MID)
	draw_rect(Rect2(315, 8, 10, 17), C_LIGHT)
	for y in range(56, 248, 24):
		draw_line(Vector2(284, y), Vector2(356, y), C_DEEP, 2.0)
	draw_rect(Rect2(0, 278, 640, 82), C_BLACK)
	var title_alpha := clampf((p - 0.25) * 3.2, 0.0, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(320, 166), "INSOMNIA", HORIZONTAL_ALIGNMENT_CENTER, 420, 38, Color(C_LIGHT, title_alpha))
	draw_string(ThemeDB.fallback_font, Vector2(320, 190), "THE HOLLOW CITY", HORIZONTAL_ALIGNMENT_CENTER, 420, 13, Color(C_MID, title_alpha))
	draw_line(Vector2(236, 207), Vector2(404, 207), Color(C_SHADOW, title_alpha), 1.0)

func _draw_caption(value: String, _x: float, _y: float, tint: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(320, 322), value, HORIZONTAL_ALIGNMENT_CENTER, 220, 10, tint)

func _draw_film_frame() -> void:
	draw_rect(Rect2(0, 0, 640, 14), C_BLACK)
	draw_rect(Rect2(0, 346, 640, 14), C_BLACK)
	draw_line(Vector2(16, 18), Vector2(624, 18), Color(C_SHADOW, 0.5), 1.0)
	draw_line(Vector2(16, 342), Vector2(624, 342), Color(C_SHADOW, 0.5), 1.0)
	for i in range(24):
		var x := float((i * 73 + int(elapsed * 31.0)) % 640)
		var y := float((i * 47 + int(elapsed * 19.0)) % 360)
		draw_rect(Rect2(x, y, 1, 1), Color(C_LIGHT, 0.13))
