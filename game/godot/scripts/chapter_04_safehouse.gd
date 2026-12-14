extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 04 — Maya's safehouse. No dialogue is fabricated where the canon provides none.

const C := {"light": Color("#D8E2DC"), "mid": Color("#9DB4C0"), "shadow": Color("#5C6B73"), "deep": Color("#253237")}
var player: PlayerController
var prompt: Label
var status: Label
const KIT := Vector2(286,246)
var map_position := Vector2(500, 178)
var started := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 4
	GameState.set_value("CurrentChapter", 4)
	if entering_chapter:
		GameState.set_value("Insomnia", 85.0)
	QuestManager.start_quest("Q04_MAYA_SAFEHOUSE")
	QuestManager.complete_objective("Q04_MAYA_SAFEHOUSE", "escape_omnicorp")
	NeoVironWorld.prop_sprite(self, "Chair", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_armchair.png", Vector2(160, 230), 54, Vector2(38, 19))
	NeoVironWorld.prop_sprite(self, "MapDesk", "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_office_desk.png", Vector2(490, 188), 92, Vector2(74, 22))
	NeoVironWorld.prop_sprite(self, "Locker", "res://neo_viron/props/Locker0.png", Vector2(570, 158), 36, Vector2(30, 14))
	player = _make_player(Vector2(92, 282))
	add_child(preload("res://scripts/city_echoes.gd").new())
	var layer := CanvasLayer.new()
	add_child(layer)
	status = _label(layer, Vector2(20, 12), "MAYA'S SAFEHOUSE  /  NEW-VERON")
	prompt = _label(layer, Vector2(20, 326), "")
	queue_redraw()

func _make_player(at: Vector2) -> PlayerController:
	var p := PlayerIsometric.new()
	p.position = at
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	p.add_child(collision)
	add_child(p)
	var camera := Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	p.add_child(camera)
	return p

func _label(layer: CanvasLayer, at: Vector2, value: String) -> Label:
	var l := Label.new()
	l.position = at
	l.text = value
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", C.light if at.y < 40 else C.mid)
	layer.add_child(l)
	return l

func _process(_delta: float) -> void:
	player.position = player.position.clamp(Vector2(16,134),Vector2(624,318))
	var near_map := player.global_position.distance_to(map_position) <= 30.0
	if near_map and not started:
		prompt.text = "E / A  —  CHECK MAYA'S HOSPITAL FILE"
	else:
		prompt.text = ""
	if not GameState.puzzle_flags.has("safehouse_kit") and player.position.distance_to(KIT) < 40:
		if Input.is_action_just_pressed("interact") and player.health < player.MAX_HEALTH and not player.is_defeated:
			player.restore_health(35)
			GameState.puzzle_flags["safehouse_kit"] = true
	if near_map and Input.is_action_just_pressed("interact") and not started:
		started = true
		QuestManager.complete_objective("Q04_MAYA_SAFEHOUSE", "reach_maya_safehouse")
		QuestManager.complete_objective("Q04_MAYA_SAFEHOUSE", "earn_mayas_help")
		GameState.set_value("MayaSafehouseUnlocked", true)
		status.text = "HOSPITAL LOCATION FOUND  /  FOLLOW THE SERVICE ROUTE"
		get_tree().change_scene_to_file("res://scenes/chapter_04_sewer_approach.tscn")
	queue_redraw()

func _draw() -> void:
	Art.room(self,7,121)
	var used := GameState.puzzle_flags.has("safehouse_kit")
	var kit_texture := NeoVironWorld.texture("res://neo_viron/props/Medkit1.png" if used else "res://neo_viron/props/Medkit0.png")
	if kit_texture != null:
		draw_texture_rect(kit_texture, Rect2(KIT - Vector2(32, 62), Vector2(64, 64)), false)
	if not used and player.position.distance_to(KIT)<40:
		Art.sign_at(self,KIT+Vector2(0,-31),"E   +35 HP" if player.health < player.MAX_HEALTH else "FULL HP")
	Art.person(self,Vector2(411,195),"Maya")
	Art.asset_prop(self,"Dossier",map_position+Vector2(6,-32),26)
	if player.position.distance_to(map_position)<=30:
		Art.sign_at(self,map_position+Vector2(0,-103),"E   /   MAP")
