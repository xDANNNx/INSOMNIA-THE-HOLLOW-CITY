extends Node2D
const Art = preload("res://scripts/noir_art.gd")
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
var medicine: Interactable
var running_tap := 0.0
var mirror_flash := 0.0
var status_text := ""
var status_timer := 0.0
var hud_layer: CanvasLayer
var status_label: Label
var exit_door: Interactable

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
	running_tap = maxf(0,running_tap-delta)
	mirror_flash = maxf(0.0, mirror_flash - delta)
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	queue_redraw()

func _build_apartment() -> void:
	_add_wall(Rect2(0, 0, 640, 22))
	_add_wall(Rect2(0, 338, 640, 22))
	_add_wall(Rect2(0, 0, 22, 360))
	_add_wall(Rect2(618, 0, 22, 360))
	_add_wall(Rect2(22, 22, 596, 12))
	_add_wall(Rect2(22, 326, 596, 12))
	_add_wall(Rect2(22, 22, 596, 112))
	_add_wall(Rect2(235, 134, 120, 46))
	_add_wall(Rect2(50,134,72,32))
	_add_wall(Rect2(485,204,105,64))
	_add_prop_sprite("ApartmentDesk", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_office_desk.png", Vector2(158, 227), Vector2(0.40, 0.40), Vector2(44, 24))
	_add_prop_sprite("ApartmentChair", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_armchair.png", Vector2(211, 262), Vector2(0.38, 0.38), Vector2(25, 20))
	_add_prop_sprite("BedsideCabinet", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_filing_cabinet.png", Vector2(411, 152), Vector2(0.30, 0.30), Vector2(20, 18))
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
	add_child(preload("res://scripts/city_echoes.gd").new())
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
	medicine = _add_interactable("take_sleeping_pills", Vector2(411, 173), "The pill bottle is almost empty.")
	_add_interactable("dress_for_work", Vector2(539, 282), "The suit hangs neatly, untouched by the dust.")
	exit_door = _add_interactable("apartment_exit", Vector2(565, 155), "The apartment door waits in the quiet.")
	exit_door.one_shot = false

func _on_interactable_activated(object_id: String) -> void:
	for item in interactables:
		if item.interactable_id == object_id and object_id != "apartment_exit":
			_show_status(item.observation)
			break
	match object_id:
		"wash_face":
			running_tap = 3.0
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
	Art.room(self, 6, 129)
	Art.sign_at(self,Vector2(91,50),"C–4    /    07:10")
	# Walnut bed frame and folded quilt.
	draw_rect(Rect2(227,95,132,83),PALETTE.deep)
	for i in range(8):
		draw_rect(Rect2(231+i*16,99,14,22),PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(229,125),Vector2(344,125),Vector2(370,163),Vector2(255,163)]),PALETTE.mid)
	draw_rect(Rect2(255,163,115,13),PALETTE.shadow)
	draw_rect(Rect2(242,129,38,14),PALETTE.light)
	for i in range(6):
		draw_line(Vector2(293+i*9,127),Vector2(316+i*9,162),PALETTE.shadow,3)
	# Recessed medicine cabinet and porcelain basin.
	draw_rect(Rect2(54,77,68,89),PALETTE.deep)
	draw_rect(Rect2(59,81,58,47),PALETTE.mid)
	for i in [0,5,8]:
		draw_line(Vector2(72+i,122),Vector2(94+i,86),PALETTE.light,2)
	draw_rect(Rect2(48,136,80,11),PALETTE.light)
	draw_rect(Rect2(57,137,62,6),PALETTE.shadow)
	draw_rect(Rect2(87,130,4,10),PALETTE.mid)
	if running_tap>0:
		draw_rect(Rect2(90,132,2,11),Art.L)
		for i in 6:
			var u := fmod(ambient_time*4+i*0.23,1.0)
			draw_rect(Rect2(91+(i-3)*u*6,142-5*sin(u*PI),2,1),Art.L)
	if medicine and not medicine.completed:
		draw_rect(Rect2(405,113,11,17),PALETTE.light)
		draw_rect(Rect2(406,108,9,5),PALETTE.deep)
		draw_rect(Rect2(406,119,9,5),PALETTE.shadow)
	# A double-door armoire. Local x runs down the face at 2:1.
	draw_colored_polygon(PackedVector2Array([Vector2(485,145),Vector2(521,127),Vector2(589,161),Vector2(553,179)]),Art.M)
	draw_colored_polygon(PackedVector2Array([Vector2(553,179),Vector2(589,161),Vector2(589,250),Vector2(553,268)]),Art.D)
	draw_set_transform_matrix(Transform2D(Vector2(1,0.5), Vector2.DOWN, Vector2(485,145)))
	draw_rect(Rect2(0,0,68,89),Art.D)
	for x in [3,35]:
		draw_rect(Rect2(x,4,30,79),Art.S)
		draw_rect(Rect2(x+3,9,24,49),Art.D,false)
		draw_rect(Rect2(x+3,63,24,16),Art.D,false)
		for y in range(14,36,4):
			draw_rect(Rect2(x+7,y,16,1),Art.M)
		draw_rect(Rect2(x+1,5,1,76),Art.M)
	for x in [28,38]:
		draw_rect(Rect2(x,43,2,8),Art.L)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	Art.sign_at(self,Vector2(491,124),"WARDROBE")
	draw_rect(Rect2(538,49,54,87),PALETTE.deep)
	draw_rect(Rect2(543,53,44,79),PALETTE.shadow)
	draw_rect(Rect2(575,98,8,3),PALETTE.light)
	draw_rect(Rect2(539,134,52,2),PALETTE.light)
	Art.sign_at(self,Vector2(566,77),"EXIT")

	# Mirror apparition is a brief visual discontinuity, never a solution marker.
	draw_rect(Rect2(56, 108, 62, 7), PALETTE.shadow)
	if mirror_flash > 0.0:
		draw_rect(Rect2(80, 99, 12, 19), PALETTE.light)
		draw_rect(Rect2(77, 94, 18, 7), PALETTE.mid)
		for scan in range(4):
			draw_line(Vector2(64, 98 + scan * 6), Vector2(110, 98 + scan * 6), PALETTE.deep, 1.0, false)
	# Dust motes drift only in the window light, very low contrast.
	for mote in dust_motes:
		var mx := mote.x + sin(ambient_time * 0.55 + mote.z) * 3.0
		var my := 42.0 + fposmod(mote.y - 42.0 + ambient_time * (3.0 + fposmod(mote.z, 2.0)), 56.0)
		draw_rect(Rect2(mx, my, 1, 1), PALETTE.light)
