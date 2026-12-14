extends Node2D
## Chapter 01 — apartment morning routine. Canon story beats only.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E"),
	"floor": Color("#1C3144")
}
const ISO_ATLAS: Texture2D = preload("res://assets/iso/iso_asset_atlas.svg")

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
	IsoWorldKit.install(self, "apartment")
	for i in range(22):
		dust_motes.append(Vector3(float((i * 83 + 29) % 590 + 25), float((i * 47 + 61) % 300 + 30), float(i) * 0.37))
	GameState.set_value("CurrentChapter", 1)
	QuestManager.start_quest("Q01_APARTMENT_ROUTINE")
	_build_apartment()
	_build_player()
	_build_iso_wall_sprites()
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
	# Apartment interior rebuilt as a 2:1 isometric room.
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	for row in range(-1, 12):
		for col in range(-1, 13):
			var center := Vector2(float(col * 64 + (row % 2) * 32), float(row * 32 + 16))
			if center.x < 24.0 or center.x > 616.0 or center.y < 30.0 or center.y > 332.0:
				continue
			draw_texture_rect_region(ISO_ATLAS, Rect2(center - Vector2(32, 16), Vector2(64, 32)), Rect2(0, 0, 64, 32))

	# Back and side walls are separate planes; the floor remains visible beneath them.
	draw_colored_polygon(PackedVector2Array([Vector2(24, 34), Vector2(320, 16), Vector2(616, 34), Vector2(616, 78), Vector2(320, 60), Vector2(24, 78)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(24, 34), Vector2(320, 60), Vector2(320, 94), Vector2(24, 68)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(320, 60), Vector2(616, 34), Vector2(616, 68), Vector2(320, 94)]), PALETTE.deep)
	draw_line(Vector2(24, 78), Vector2(320, 96), PALETTE.mid, 2.0)
	draw_line(Vector2(320, 96), Vector2(616, 78), PALETTE.mid, 2.0)

	# Window and mirror are mounted to the rear wall.
	draw_colored_polygon(PackedVector2Array([Vector2(275, 92), Vector2(324, 67), Vector2(348, 79), Vector2(299, 104)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(299, 104), Vector2(348, 79), Vector2(348, 121), Vector2(299, 146)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(282, 94), Vector2(324, 73), Vector2(340, 81), Vector2(298, 102)]), PALETTE.mid)
	if mirror_flash > 0.0:
		var flicker := 0.65 + 0.35 * absf(sin(ambient_time * 79.0))
		draw_colored_polygon(PackedVector2Array([Vector2(302, 91), Vector2(318, 83), Vector2(326, 87), Vector2(310, 95)]), Color(PALETTE.light, flicker))
		draw_line(Vector2(294, 98), Vector2(334, 78), PALETTE.light, 1.0)

	# Bed: raised base, mattress plane, folded blanket and pillow.
	draw_colored_polygon(PackedVector2Array([Vector2(250, 112), Vector2(332, 153), Vector2(332, 173), Vector2(250, 132)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(332, 153), Vector2(390, 124), Vector2(390, 144), Vector2(332, 173)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(250, 112), Vector2(308, 83), Vector2(390, 124), Vector2(332, 153)]), PALETTE.mid)
	draw_colored_polygon(PackedVector2Array([Vector2(263, 111), Vector2(309, 88), Vector2(331, 99), Vector2(285, 122)]), PALETTE.light)
	draw_colored_polygon(PackedVector2Array([Vector2(285, 122), Vector2(331, 99), Vector2(378, 123), Vector2(332, 147)]), PALETTE.shadow)
	draw_line(Vector2(286, 123), Vector2(332, 147), PALETTE.deep, 2.0)
	# Pill bottle on the bedside table, positioned near its original interaction anchor.
	draw_colored_polygon(PackedVector2Array([Vector2(335, 100), Vector2(347, 94), Vector2(355, 98), Vector2(343, 104)]), PALETTE.light)
	draw_rect(Rect2(340, 86, 7, 13), PALETTE.mid)
	draw_rect(Rect2(341, 83, 5, 4), PALETTE.light)

	# Desk and sink block on the left side of the room.
	draw_colored_polygon(PackedVector2Array([Vector2(52, 154), Vector2(116, 122), Vector2(174, 151), Vector2(110, 184)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(52, 154), Vector2(110, 184), Vector2(110, 207), Vector2(52, 177)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(110, 184), Vector2(174, 151), Vector2(174, 174), Vector2(110, 207)]), PALETTE.mid)
	draw_colored_polygon(PackedVector2Array([Vector2(67, 154), Vector2(116, 130), Vector2(159, 151), Vector2(110, 176)]), PALETTE.mid)
	draw_colored_polygon(PackedVector2Array([Vector2(87, 153), Vector2(116, 139), Vector2(139, 150), Vector2(110, 165)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(94, 151), Vector2(116, 141), Vector2(130, 148), Vector2(108, 159)]), PALETTE.light)

	# Wardrobe is a tall extruded volume with a recessed door and hanging coat.
	draw_colored_polygon(PackedVector2Array([Vector2(478, 175), Vector2(542, 143), Vector2(594, 169), Vector2(530, 201)]), PALETTE.mid)
	draw_colored_polygon(PackedVector2Array([Vector2(478, 175), Vector2(530, 201), Vector2(530, 310), Vector2(478, 284)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(530, 201), Vector2(594, 169), Vector2(594, 278), Vector2(530, 310)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(488, 181), Vector2(525, 200), Vector2(525, 289), Vector2(488, 270)]), PALETTE.mid)
	draw_colored_polygon(PackedVector2Array([Vector2(493, 194), Vector2(516, 206), Vector2(516, 252), Vector2(493, 240)]), PALETTE.deep)
	draw_line(Vector2(507, 205), Vector2(507, 246), PALETTE.light, 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(536, 207), Vector2(575, 188), Vector2(575, 254), Vector2(536, 273)]), PALETTE.shadow)
	# Apartment exit door is a separate vertical module on the back-right wall.

	# Sparse rain at the window and floating dust in the cold beam.
	for i in range(7):
		var rx := 272.0 + float(i * 7)
		var ry := 28.0 + fposmod(ambient_time * (18.0 + float(i)), 34.0)
		draw_line(Vector2(rx, ry), Vector2(rx - 2.0, ry + 5.0), PALETTE.light, 1.0)
	for mote in dust_motes:
		var mx := mote.x + sin(ambient_time * 0.55 + mote.z) * 3.0
		var my := 42.0 + fposmod(mote.y - 42.0 + ambient_time * (3.0 + fposmod(mote.z, 2.0)), 92.0)
		draw_rect(Rect2(mx, my, 1, 1), PALETTE.light)

func _build_iso_wall_sprites() -> void:
	_add_iso_sprite(Rect2(64, 128, 64, 64), Vector2(298, 80))
	_add_iso_sprite(Rect2(0, 128, 64, 112), Vector2(575, 128))

func _add_iso_sprite(region: Rect2, foot_anchor: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = ISO_ATLAS
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.centered = false
	sprite.offset = Vector2(-region.size.x * 0.5, -region.size.y)
	sprite.position = foot_anchor
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
