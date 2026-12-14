extends Node2D
## Chapter 01 — apartment morning routine. Canon story beats only.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E"),
	"floor": Color("#1C3144")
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
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	for i in range(8):
		dust_motes.append(Vector3(float((i * 7 + 29) % 52 + 424), float((i * 11 + 61) % 42 + 45), float(i) * 0.37))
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
	_add_prop_sprite("ApartmentDesk", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_office_desk.png", Vector2(142, 202), Vector2(0.40, 0.40), Vector2(44, 24))
	_add_prop_sprite("ApartmentChair", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_armchair.png", Vector2(194, 242), Vector2(0.38, 0.38), Vector2(25, 20))
	_add_prop_sprite("BedsideCabinet", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_filing_cabinet.png", Vector2(414, 151), Vector2(0.30, 0.30), Vector2(20, 18))
	var brick_window := Sprite2D.new()
	brick_window.name = "BrickWindowWallArt"
	brick_window.texture = load("res://insomnia_hollow_city_assets_godot48/assets/sprites/tilesets/wall_brick_window.png") as Texture2D
	brick_window.position = Vector2(438, 124)
	brick_window.scale = Vector2(0.52, 0.52)
	brick_window.z_index = 1
	add_child(brick_window)
	_add_hard_occluder(brick_window, Vector2(31.0, 10.0))

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	_add_hard_occluder(body, rect.size * 0.5)
	add_child(body)

func _add_hard_occluder(parent: Node2D, half_size: Vector2) -> void:
	var occluder := LightOccluder2D.new()
	occluder.name = "HardShadowOccluder"
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = PackedVector2Array([
		Vector2(-half_size.x, -half_size.y), Vector2(half_size.x, -half_size.y),
		Vector2(half_size.x, half_size.y), Vector2(-half_size.x, half_size.y)
	])
	occluder.occluder = polygon
	parent.add_child(occluder)

func _add_prop_sprite(prop_name: String, texture_path: String, at: Vector2, sprite_scale: Vector2, footprint: Vector2) -> void:
	var prop := StaticBody2D.new()
	prop.name = prop_name
	prop.position = at
	var sprite := Sprite2D.new()
	sprite.texture = load(texture_path) as Texture2D
	sprite.scale = sprite_scale
	sprite.position = Vector2(0.0, -10.0)
	prop.add_child(sprite)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = footprint
	collision.shape = shape
	prop.add_child(collision)
	_add_hard_occluder(prop, footprint * 0.5)
	add_child(prop)

func _build_player() -> void:
	player = PlayerIsometric.new()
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
	var item := InteractableObject.new()
	item.interactable_id = object_id
	item.observation = observation
	item.evidence_id = evidence_id
	item.one_shot = true
	var objective_id: String = str({"wash_face": "wash_face", "take_sleeping_pills": "take_sleeping_pills", "dress_for_work": "dress_for_work"}.get(object_id, ""))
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
	_add_interactable("wash_face", Vector2(89, 184), "The tap runs cold. Water beads on the porcelain.")
	_add_interactable("take_sleeping_pills", Vector2(415, 162), "The pill bottle is almost empty.")
	_add_interactable("dress_for_work", Vector2(544, 298), "The suit hangs neatly, untouched by the dust.")
	exit_door = _add_interactable("apartment_exit", Vector2(565, 146), "The apartment door waits in the quiet.")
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
	trigger.position = Vector2(88, 142)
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
	# Keep the tiled floor to the foreground so it cannot read as a grid over the room.
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	# A continuous rear wall gives the separate brick-window tile a believable anchor.
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 18), Vector2(622, 18), Vector2(622, 194), Vector2(18, 222)
	]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 18), Vector2(64, 36), Vector2(64, 216), Vector2(18, 222)
	]), PALETTE.deep)
	draw_line(Vector2(64, 36), Vector2(64, 216), PALETTE.mid, 2.0, false)
	for rib in range(5):
		var wall_x := 226.0 + float(rib) * 76.0
		draw_line(Vector2(wall_x, 38), Vector2(wall_x, 196), PALETTE.deep, 2.0, false)
	draw_line(Vector2(18, 222), Vector2(622, 194), PALETTE.deep, 3.0, false)
	NoirWorldTreatment.draw_iso_floor(self, Rect2(22, 208, 596, 118), PALETTE.shadow, PALETTE.deep, Vector2(128.0, 64.0))
	# Exterior walls and room partitions use hard stepped silhouettes.
	draw_rect(Rect2(18, 18, 604, 10), Color("#0B131E"))
	draw_rect(Rect2(18, 18, 604, 3), PALETTE.shadow)
	draw_rect(Rect2(18, 332, 604, 10), Color("#0B131E"))
	draw_rect(Rect2(18, 18, 10, 324), Color("#0B131E"))
	draw_rect(Rect2(612, 18, 10, 324), Color("#0B131E"))
	draw_rect(Rect2(212, 34, 12, 112), Color("#0B131E"))
	draw_rect(Rect2(212, 34, 180, 12), Color("#0B131E"))
	draw_rect(Rect2(392, 34, 12, 112), Color("#0B131E"))
	draw_rect(Rect2(30, 224, 138, 12), Color("#0B131E"))
	draw_rect(Rect2(472, 170, 12, 144), Color("#0B131E"))
	draw_rect(Rect2(472, 170, 110, 12), Color("#0B131E"))
	# Exit threshold and illuminated latch.
	draw_rect(Rect2(539,51,52,95), PALETTE.deep)
	draw_rect(Rect2(543,55,44,87), PALETTE.shadow)
	draw_rect(Rect2(546,58,38,3), PALETTE.mid)
	draw_rect(Rect2(577,99,6,3), PALETTE.light)
	draw_rect(Rect2(539,144,52,2), PALETTE.light)
	# Bed: raised frame, mattress, folded blanket and pillow.
	draw_colored_polygon(PackedVector2Array([Vector2(232,78),Vector2(370,78),Vector2(388,91),Vector2(250,91)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(250,91),Vector2(388,91),Vector2(388,157),Vector2(250,157)]), PALETTE.shadow)
	draw_rect(Rect2(260, 98, 46, 20), PALETTE.light)
	draw_rect(Rect2(312, 121, 66, 29), PALETTE.mid)
	draw_line(Vector2(312, 121), Vector2(378, 121), PALETTE.deep, 2.0, false)
	# Separate the wash basin from the work desk so their silhouettes remain clear.
	draw_rect(Rect2(62, 158, 54, 25), PALETTE.mid)
	draw_rect(Rect2(69, 163, 40, 14), PALETTE.deep)
	draw_rect(Rect2(85, 151, 8, 7), PALETTE.light)
	draw_line(Vector2(66, 190), Vector2(111, 190), PALETTE.deep, 2.0, false)
	# Wardrobe and hanging suit.
	draw_rect(Rect2(492, 186, 104, 124), Color("#0B131E"))
	draw_rect(Rect2(498, 192, 92, 112), Color("#1C3144"))
	draw_line(Vector2(544, 196), Vector2(544, 300), Color("#0B131E"), 2.0)
	draw_rect(Rect2(524, 210, 16, 62), Color("#0B131E"))
	draw_line(Vector2(532, 208), Vector2(548, 208), PALETTE.light, 2.0)
	# Medicine bottle on the bedside cabinet.
	draw_rect(Rect2(408, 119, 14, 23), PALETTE.light)
	draw_rect(Rect2(410, 115, 10, 5), PALETTE.mid)
	draw_rect(Rect2(410, 128, 10, 7), PALETTE.shadow)
	# Window: cold city light and slow rain streaks.
	draw_rect(Rect2(420, 40, 70, 58), PALETTE.deep)
	draw_rect(Rect2(424, 44, 62, 50), PALETTE.shadow)
	draw_line(Vector2(455, 44), Vector2(455, 94), PALETTE.deep, 2.0, false)
	draw_line(Vector2(424, 68), Vector2(486, 68), PALETTE.deep, 2.0, false)
	for i in range(7):
		var rx := 428.0 + float(i * 7)
		var ry := 46.0 + fposmod(ambient_time * (18.0 + float(i)), 43.0)
		draw_line(Vector2(rx, ry), Vector2(rx - 2.0, ry + 5.0), PALETTE.mid, 1.0, false)
	# Mirror apparition is a brief visual discontinuity, never a solution marker.
	draw_rect(Rect2(56, 108, 62, 7), PALETTE.shadow)
	draw_rect(Rect2(60, 115, 54, 34), PALETTE.deep)
	draw_rect(Rect2(64, 119, 46, 26), PALETTE.shadow, false, 1.0)
	if mirror_flash > 0.0:
		draw_rect(Rect2(80, 123, 12, 19), PALETTE.light)
		draw_rect(Rect2(77, 118, 18, 7), PALETTE.mid)
		for scan in range(4):
			draw_line(Vector2(64, 122 + scan * 6), Vector2(110, 122 + scan * 6), PALETTE.deep, 1.0, false)
	# Dust motes drift only in the window light, very low contrast.
	for mote in dust_motes:
		var mx := mote.x + sin(ambient_time * 0.55 + mote.z) * 3.0
		var my := 42.0 + fposmod(mote.y - 42.0 + ambient_time * (3.0 + fposmod(mote.z, 2.0)), 56.0)
		draw_rect(Rect2(mx, my, 1, 1), PALETTE.light)
	# Header and understated frame.
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "C-4  /  07:10", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "ALEX MERCER  ·  APARTMENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
