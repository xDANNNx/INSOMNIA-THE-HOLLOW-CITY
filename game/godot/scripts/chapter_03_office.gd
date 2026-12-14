extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 03 — the office blackout that leads directly into the police pursuit.

const PALETTE := {"light": Color("#D8E2DC"), "mid": Color("#9DB4C0"), "shadow": Color("#5C6B73"), "deep": Color("#253237")}
var player: PlayerController
var desk_position := Vector2(520, 190)
var blackout_started := false
var blackout_timer := 0.0
var status_label: Label
var prompt_label: Label
var furniture: Array[Node2D] = []

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 3
	GameState.set_value("CurrentChapter", 3)
	if entering_chapter:
		GameState.set_value("CurrentDayPhase", "day")
		GameState.set_value("Insomnia", maxf(70.0, float(GameState.values.get("Insomnia", 70.0))))
	QuestManager.start_quest("Q03_BLACKOUT_ESCAPE")
	for x in [112, 241, 370, 520]:
		furniture.append(NeoVironWorld.prop_sprite(self, "Desk%d" % x, "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_office_desk.png", Vector2(x, 190), 112, Vector2(80, 22)))
		furniture.append(NeoVironWorld.prop_sprite(self, "Chair%d" % (x-44), "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_armchair.png", Vector2(x-44, 220), 49, Vector2(28, 16)))
	player = PlayerIsometric.new()
	player.position = Vector2(78, 278)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	add_child(preload("res://scripts/city_echoes.gd").new())
	var camera := Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(22, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.text = "OMNICORP  /  LATE SHIFT"
	layer.add_child(status_label)
	prompt_label = Label.new()
	prompt_label.position = Vector2(22, 326)
	prompt_label.add_theme_font_size_override("font_size", 10)
	prompt_label.add_theme_color_override("font_color", PALETTE.mid)
	layer.add_child(prompt_label)
	queue_redraw()

func _process(delta: float) -> void:
	if blackout_started:
		blackout_timer -= delta
		if blackout_timer <= 0.0:
			get_tree().change_scene_to_file("res://scenes/chapter_03_car_chase.tscn")
		return
	var near_desk := player.global_position.distance_to(desk_position) <= 30.0
	prompt_label.text = "E / A  —  CHECK THE DESK" if near_desk else ""
	if near_desk and Input.is_action_just_pressed("interact"):
		blackout_started = true
		for prop in furniture:
			if is_instance_valid(prop):
				prop.hide()
				if prop is StaticBody2D:
					prop.set_deferred("collision_layer", 0)
					prop.set_deferred("collision_mask", 0)
		blackout_timer = 1.35
		QuestManager.complete_objective("Q03_BLACKOUT_ESCAPE", "trigger_office_blackout")
		GameState.set_value("Insomnia", 70.0)
		status_label.text = "MEMORY GAP  /  SIGNAL LOST"
	queue_redraw()

func _draw() -> void:
	Art.room(self,6,150)
	Art.sign_at(self,desk_position+Vector2(0,-85),"ALEX MERCER")
	if blackout_started:
		draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
		draw_string(ThemeDB.fallback_font, Vector2(240, 184), "NO MEMORY  /  NO CONTROL", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, PALETTE.light)
