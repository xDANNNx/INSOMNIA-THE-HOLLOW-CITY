extends Node2D
## Chapter 04 — Maya's safehouse. No dialogue is fabricated where the canon provides none.

const C := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
var player: PlayerController
var prompt: Label
var status: Label
var map_position := Vector2(500, 178)
var started := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "safehouse")
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 4
	GameState.set_value("CurrentChapter", 4)
	if entering_chapter:
		GameState.set_value("Insomnia", 85.0)
	QuestManager.start_quest("Q04_MAYA_SAFEHOUSE")
	QuestManager.complete_objective("Q04_MAYA_SAFEHOUSE", "escape_omnicorp")
	player = _make_player(Vector2(92, 282))
	var layer := CanvasLayer.new()
	add_child(layer)
	status = _label(layer, Vector2(20, 12), "MAYA'S SAFEHOUSE  /  NEW-VERON")
	prompt = _label(layer, Vector2(20, 326), "")
	queue_redraw()

func _make_player(at: Vector2) -> PlayerController:
	var p := PlayerController.new()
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
	var near_map := player.global_position.distance_to(map_position) <= 30.0
	if near_map and not started:
		prompt.text = "E / A  —  CHECK MAYA'S HOSPITAL FILE"
	else:
		prompt.text = ""
	if near_map and Input.is_action_just_pressed("interact") and not started:
		started = true
		QuestManager.complete_objective("Q04_MAYA_SAFEHOUSE", "reach_maya_safehouse")
		QuestManager.complete_objective("Q04_MAYA_SAFEHOUSE", "earn_mayas_help")
		GameState.set_value("MayaSafehouseUnlocked", true)
		status.text = "HOSPITAL LOCATION FOUND  /  FOLLOW THE SERVICE ROUTE"
		get_tree().change_scene_to_file("res://scenes/chapter_04_sewer_approach.tscn")
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360), C.deep)
	draw_rect(Rect2(18,18,604,324), Color("#1C3144"))
	draw_rect(Rect2(36,44,252,258), Color("#0B131E"))
	draw_rect(Rect2(46,54,232,238), C.shadow)
	for x in range(58,270,32):
		draw_line(Vector2(x,58),Vector2(x,288),Color("#1C3144"),1.0)
	draw_rect(Rect2(334,66,246,214), Color("#0B131E"))
	draw_rect(Rect2(352,84,210,176), C.deep)
	draw_rect(Rect2(382,150,132,58), C.shadow)
	draw_rect(Rect2(394,160,108,38), C.mid)
	draw_rect(Rect2(410,168,76,22), C.deep)
	draw_rect(Rect2(484,136,32,24), C.light)
	draw_string(ThemeDB.fallback_font,Vector2(364,112),"MAYA  /  CASE FILES",HORIZONTAL_ALIGNMENT_LEFT,-1,10,C.light)
	draw_string(ThemeDB.fallback_font,Vector2(404,184),"HOSPITAL",HORIZONTAL_ALIGNMENT_LEFT,-1,8,C.mid)
	draw_rect(Rect2(18,18,604,324),Color("#4A707A",0.55),false,1.0)
