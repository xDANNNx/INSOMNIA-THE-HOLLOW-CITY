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

func _ready() -> void:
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
				_show_status("The morning routine is complete.")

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
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(24, 24, 592, 312), PALETTE.floor)
	for x in range(32, 616, 32):
		draw_line(Vector2(x, 28), Vector2(x, 332), Color("#3B4C52"), 1.0)
	for y in range(28, 336, 24):
		draw_line(Vector2(26, y), Vector2(614, y), Color("#3B4C52"), 1.0)
	# Bedroom / kitchenette / entry partitions and furniture silhouettes.
	draw_rect(Rect2(224, 48, 164, 88), Color("#253237"))
	draw_rect(Rect2(232, 56, 148, 72), Color("#5C6B73"))
	draw_rect(Rect2(240, 62, 54, 58), Color("#9DB4C0"))
	draw_rect(Rect2(44, 150, 142, 64), Color("#253237"))
	draw_rect(Rect2(50, 156, 130, 52), Color("#5C6B73"))
	draw_rect(Rect2(492, 186, 104, 124), Color("#253237"))
	draw_rect(Rect2(498, 192, 92, 112), Color("#5C6B73"))
	# Fixed environmental props; interaction zones have no floating icons.
	draw_rect(Rect2(82, 164, 62, 34), Color("#9DB4C0"))
	draw_rect(Rect2(88, 170, 50, 22), Color("#253237"))
	draw_rect(Rect2(326, 96, 16, 26), Color("#D8E2DC"))
	draw_rect(Rect2(328, 92, 12, 5), Color("#9DB4C0"))
	draw_rect(Rect2(530, 206, 14, 74), Color("#D8E2DC"))
	draw_line(Vector2(537, 207), Vector2(537, 280), Color("#253237"), 1.0)
	draw_rect(Rect2(560, 48, 28, 50), Color("#5C6B73"))
	draw_line(Vector2(581, 72), Vector2(584, 72), Color("#D8E2DC"), 2.0)
	# Mirror: no glow, no marker. The figure is a brief visual discontinuity.
	draw_rect(Rect2(270, 42, 62, 8), PALETTE.shadow)
	draw_rect(Rect2(274, 50, 54, 42), Color("#182326"))
	draw_rect(Rect2(278, 54, 46, 34), Color("#5C6B73"), false, 1.0)
	if mirror_flash > 0.0:
		draw_rect(Rect2(294, 58, 12, 25), Color("#D8E2DC", 0.88))
		draw_circle(Vector2(300, 54), 6.0, Color("#D8E2DC", 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "C-4  /  07:10", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "ALEX MERCER  ·  APARTMENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	draw_rect(Rect2(22, 22, 596, 316), Color("#9DB4C0"), false, 2.0)
