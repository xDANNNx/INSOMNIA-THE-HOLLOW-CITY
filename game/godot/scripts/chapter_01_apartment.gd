extends Node2D
## Chapter 01 — apartment morning routine. Canon story beats only.

const PALETTE := {
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237"),
	"floor": Color("#34454A")
}

var player: PlayerController
var interactables: Array[Interactable] = []
var mirror_flash := 0.0
var status_text := ""
var status_timer := 0.0
var hud_layer: CanvasLayer
var status_label: Label
var exit_door: Interactable
var settings_menu: Control
var ambient_time := 0.0
var dust_motes: Array[Vector3] = []

func _ready() -> void:
	for i in range(22):
		dust_motes.append(Vector3(float((i * 83 + 29) % 590 + 25), float((i * 47 + 61) % 300 + 30), float(i) * 0.37))
	GameState.set_value("CurrentChapter", 1)
	QuestManager.start_quest("Q01_APARTMENT_ROUTINE")
	_build_apartment()
	_build_player()
	_build_interactables()
	_build_mirror_flash()
	_build_touch_controls()
	_build_hud()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	mirror_flash = maxf(0.0, mirror_flash - delta)
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and (settings_menu == null or not is_instance_valid(settings_menu)):
		if not (event is InputEventKey and event.echo):
			_open_settings()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.ctrl_pressed:
		if event.keycode == KEY_F5:
			if SaveManager.save_game():
				_show_status("Progress saved.")
		elif event.keycode == KEY_F9:
			if SaveManager.load_game():
				_show_status("Progress restored.")

func _open_settings() -> void:
	settings_menu = load("res://scenes/settings_menu.tscn").instantiate()
	get_tree().root.add_child(settings_menu)
	get_tree().paused = true

func _build_apartment() -> void:
	_add_wall(Rect2(0, 0, 640, 22))
	_add_wall(Rect2(0, 338, 640, 22))
	_add_wall(Rect2(0, 0, 22, 360))
	_add_wall(Rect2(618, 0, 22, 360))
	_add_wall(Rect2(22, 22, 596, 12))
	_add_wall(Rect2(22, 326, 596, 12))
	_add_wall(Rect2(212, 34, 12, 112))
	_add_wall(Rect2(212, 34, 180, 12))
	_add_wall(Rect2(392, 34, 12, 112))
	_add_wall(Rect2(30, 224, 138, 12))
	_add_wall(Rect2(472, 170, 12, 144))
	_add_wall(Rect2(472, 170, 110, 12))

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_player() -> void:
	player = PlayerController.new()
	player.position = Vector2(110, 278)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _add_interactable(object_id: String, at: Vector2, observation: String, evidence_id: String = "") -> Interactable:
	var item := Interactable.new()
	item.interactable_id = object_id
	item.observation = observation
	item.evidence_id = evidence_id
	item.one_shot = true
	var objective_id := {"wash_face": "wash_face", "take_sleeping_pills": "take_sleeping_pills", "dress_for_work": "dress_for_work"}.get(object_id, "")
	if not objective_id.is_empty():
		var progress: Dictionary = GameState.active_quests.get("Q01_APARTMENT_ROUTINE", {})
		var objectives: Dictionary = progress.get("objectives", {})
		item.completed = bool(objectives.get(objective_id, false)) or GameState.completed_quests.has("Q01_APARTMENT_ROUTINE")
	item.position = at
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 36.0
	collision.shape = shape
	item.add_child(collision)
	item.activated.connect(_on_interactable_activated)
	add_child(item)
	interactables.append(item)
	return item

func _build_interactables() -> void:
	_add_interactable("wash_face", Vector2(116, 178), "The tap runs cold. Water beads on the porcelain.")
	_add_interactable("take_sleeping_pills", Vector2(334, 112), "The pill bottle is almost empty.")
	_add_interactable("dress_for_work", Vector2(548, 266), "The suit hangs neatly, untouched by the dust.")
	exit_door = _add_interactable("apartment_exit", Vector2(574, 74), "The apartment door waits in the quiet.")
	exit_door.one_shot = false

func _on_interactable_activated(object_id: String) -> void:
	for item in interactables:
		if item.interactable_id == object_id and object_id != "apartment_exit":
			_show_status(item.observation)
			break
	match object_id:
		"wash_face":
			QuestManager.complete_objective("Q01_APARTMENT_ROUTINE", "wash_face")
		"take_sleeping_pills":
			QuestManager.complete_objective("Q01_APARTMENT_ROUTINE", "take_sleeping_pills")
		"dress_for_work":
			QuestManager.complete_objective("Q01_APARTMENT_ROUTINE", "dress_for_work")
		"apartment_exit":
			if GameState.completed_quests.has("Q01_APARTMENT_ROUTINE"):
				get_tree().change_scene_to_file("res://scenes/chapter_01_street.tscn")
			else:
				_show_status("The morning routine is not finished.")

func _build_mirror_flash() -> void:
	var trigger := Area2D.new()
	trigger.position = Vector2(300, 82)
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 54.0
	collision.shape = shape
	trigger.add_child(collision)
	trigger.body_entered.connect(func(body: Node2D):
		if body == player and not GameState.puzzle_flags.get("ch01_mirror_flash_seen", false):
			GameState.puzzle_flags["ch01_mirror_flash_seen"] = true
			mirror_flash = 0.28
			queue_redraw()
	)
	add_child(trigger)

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)
	status_label = Label.new()
	status_label.position = Vector2(20, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.visible = false
	root.add_child(status_label)

func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.visible = DisplayServer.is_touchscreen_available()
	layer.add_child(root)
	_add_touch_button(root, "←", "move_left", Vector2(12, 266), Vector2(42, 42))
	_add_touch_button(root, "→", "move_right", Vector2(104, 266), Vector2(42, 42))
	_add_touch_button(root, "↑", "move_up", Vector2(58, 220), Vector2(42, 42))
	_add_touch_button(root, "↓", "move_down", Vector2(58, 312), Vector2(42, 42))
	_add_touch_button(root, "E", "interact", Vector2(548, 280), Vector2(64, 64))

func _add_touch_button(root: Control, caption: String, action_name: String, at: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", PALETTE.light)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	root.add_child(button)

func _try_interact() -> void:
	var nearest: Interactable
	var nearest_distance := 29.0
	for item in interactables:
		if item.can_interact():
			var distance := player.global_position.distance_to(item.global_position)
			if distance < nearest_distance:
				nearest = item
				nearest_distance = distance
	if nearest:
		nearest.interact()

func _show_status(message: String) -> void:
	if message.strip_edges().is_empty():
		return
	status_label.text = message
	status_label.visible = true
	status_timer = 2.4

func _draw() -> void:
	# Cold, oblique apartment floor. 64x32 diamonds preserve the project's 2:1 tile convention.
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(22, 22, 596, 316), Color("#34454A"))
	for row in range(-2, 13):
		for col in range(-2, 15):
			var center := Vector2(float(col * 64 + (row % 2) * 32), float(row * 32 + 30))
			var diamond := PackedVector2Array([
				center + Vector2(32, 0), center + Vector2(64, 16),
				center + Vector2(32, 32), center + Vector2(0, 16)
			])
			var tile_color := Color("#3B4C52") if (row + col) % 3 == 0 else Color("#34454A")
			draw_colored_polygon(diamond, tile_color)
			draw_polyline(diamond + PackedVector2Array([diamond[0]]), Color("#253237", 0.55), 1.0)
	# Exterior walls and room partitions use hard stepped silhouettes.
	draw_rect(Rect2(18, 18, 604, 10), Color("#182326"))
	draw_rect(Rect2(18, 18, 604, 3), PALETTE.shadow)
	draw_rect(Rect2(18, 332, 604, 10), Color("#182326"))
	draw_rect(Rect2(18, 18, 10, 324), Color("#182326"))
	draw_rect(Rect2(612, 18, 10, 324), Color("#182326"))
	draw_rect(Rect2(212, 34, 12, 112), Color("#253237"))
	draw_rect(Rect2(212, 34, 180, 12), Color("#253237"))
	draw_rect(Rect2(392, 34, 12, 112), Color("#253237"))
	draw_rect(Rect2(30, 224, 138, 12), Color("#253237"))
	draw_rect(Rect2(472, 170, 12, 144), Color("#253237"))
	draw_rect(Rect2(472, 170, 110, 12), Color("#253237"))
	# Bed: raised frame, mattress, folded blanket and pillow.
	draw_colored_polygon(PackedVector2Array([Vector2(226,54),Vector2(376,54),Vector2(392,66),Vector2(242,66)]), Color("#253237"))
	draw_colored_polygon(PackedVector2Array([Vector2(242,66),Vector2(392,66),Vector2(392,128),Vector2(242,128)]), Color("#5C6B73"))
	draw_rect(Rect2(252, 72, 48, 20), Color("#D8E2DC"))
	draw_rect(Rect2(306, 94, 72, 30), Color("#9DB4C0"))
	draw_line(Vector2(306, 94), Vector2(378, 94), Color("#253237"), 2.0)
	# Desk and chair, with a paper stack and monitor.
	draw_colored_polygon(PackedVector2Array([Vector2(42,150),Vector2(170,150),Vector2(186,162),Vector2(58,162)]), Color("#253237"))
	draw_rect(Rect2(50, 162, 128, 45), Color("#5C6B73"))
	draw_rect(Rect2(68, 166, 48, 27), Color("#253237"))
	draw_rect(Rect2(72, 168, 40, 20), Color("#9DB4C0"))
	draw_rect(Rect2(132, 166, 28, 4), PALETTE.light)
	draw_rect(Rect2(132, 173, 22, 3), PALETTE.mid)
	draw_rect(Rect2(132, 180, 24, 3), PALETTE.mid)
	# Bathroom sink and mirror.
	draw_rect(Rect2(78, 166, 64, 30), Color("#9DB4C0"))
	draw_rect(Rect2(86, 171, 48, 20), Color("#253237"))
	draw_rect(Rect2(104, 160, 8, 7), PALETTE.light)
	# Wardrobe and hanging suit.
	draw_rect(Rect2(492, 186, 104, 124), Color("#253237"))
	draw_rect(Rect2(498, 192, 92, 112), Color("#5C6B73"))
	draw_line(Vector2(544, 196), Vector2(544, 300), Color("#253237"), 2.0)
	draw_rect(Rect2(524, 210, 16, 62), Color("#253237"))
	draw_line(Vector2(532, 208), Vector2(548, 208), PALETTE.light, 2.0)
	# Medicine bottle on the bedside table.
	draw_rect(Rect2(326, 96, 16, 26), PALETTE.light)
	draw_rect(Rect2(328, 92, 12, 5), PALETTE.mid)
	draw_rect(Rect2(330, 105, 8, 8), Color("#5C6B73"))
	# Window: cold city light and slow rain streaks.
	draw_rect(Rect2(270, 42, 62, 50), Color("#182326"))
	draw_rect(Rect2(274, 46, 54, 42), Color("#5C6B73"))
	draw_line(Vector2(301, 46), Vector2(301, 88), Color("#253237"), 2.0)
	draw_line(Vector2(274, 67), Vector2(328, 67), Color("#253237"), 2.0)
	for i in range(7):
		var rx := 278.0 + float(i * 7)
		var ry := 48.0 + fposmod(ambient_time * (18.0 + float(i)), 35.0)
		draw_line(Vector2(rx, ry), Vector2(rx - 2.0, ry + 5.0), Color("#9DB4C0", 0.55), 1.0)
	# Mirror apparition is a brief visual discontinuity, never a solution marker.
	draw_rect(Rect2(270, 98, 62, 7), PALETTE.shadow)
	draw_rect(Rect2(274, 105, 54, 34), Color("#182326"))
	draw_rect(Rect2(278, 109, 46, 26), Color("#5C6B73"), false, 1.0)
	if mirror_flash > 0.0:
		var flicker := 0.65 + 0.35 * absf(sin(ambient_time * 79.0))
		draw_rect(Rect2(294, 113, 12, 19), Color("#D8E2DC", flicker))
		draw_rect(Rect2(291, 108, 18, 7), Color("#9DB4C0", flicker))
		for scan in range(4):
			draw_line(Vector2(278, 112 + scan * 6), Vector2(324, 112 + scan * 6), Color("#253237", 0.7), 1.0)
	# Dust motes drift only in the window light, very low contrast.
	for mote in dust_motes:
		var mx := mote.x + sin(ambient_time * 0.55 + mote.z) * 3.0
		var my := 42.0 + fposmod(mote.y - 42.0 + ambient_time * (3.0 + fposmod(mote.z, 2.0)), 92.0)
		draw_rect(Rect2(mx, my, 1, 1), Color("#D8E2DC", 0.20))
	# Header and understated frame.
	draw_rect(Rect2(22, 22, 596, 316), Color("#9DB4C0", 0.55), false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "C-4  /  07:10", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "ALEX MERCER  ·  APARTMENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
