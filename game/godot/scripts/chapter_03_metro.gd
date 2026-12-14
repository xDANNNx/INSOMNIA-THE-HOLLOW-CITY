extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 03 — abandoned freight metro tunnel after the pursuit.

const PALETTE := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
var player: PlayerController
var exit_position := Vector2(560, 180)
var status_label: Label
var prompt_label: Label
var completed := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	GameState.set_value("CurrentChapter", 3)
	_build_world()
	player = PlayerIsometric.new()
	player.position = Vector2(76, 278)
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
	status_label.position = Vector2(20, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.text = "FREIGHT METRO  /  PURSUIT LOST"
	layer.add_child(status_label)
	prompt_label = Label.new()
	prompt_label.position = Vector2(20, 326)
	prompt_label.add_theme_font_size_override("font_size", 10)
	prompt_label.add_theme_color_override("font_color", PALETTE.mid)
	layer.add_child(prompt_label)
	queue_redraw()

func _build_world() -> void:
	for rect in [Rect2(0,0,640,18), Rect2(0,342,640,18), Rect2(0,0,18,360), Rect2(622,0,18,360), Rect2(170,74,300,12), Rect2(170,274,300,12)]:
		var body := StaticBody2D.new()
		body.position = rect.position + rect.size * 0.5
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)

func _process(_delta: float) -> void:
	var near_exit := player.global_position.distance_to(exit_position) <= 32.0
	prompt_label.text = "E / A  —  ENTER SERVICE PASSAGE" if near_exit else ""
	if near_exit and Input.is_action_just_pressed("interact") and not completed:
		completed = true
		QuestManager.complete_objective("Q03_BLACKOUT_ESCAPE", "reach_abandoned_metro_tunnel")
		GameState.set_value("Chapter03EscapeComplete", true)
		get_tree().change_scene_to_file("res://scenes/chapter_03_police_interview.tscn")
	queue_redraw()

func _draw() -> void:
	Art.room(self,11,177)
	Art.prop(self,"stairs",560,185,112)
	Art.sign_at(self,exit_position+Vector2(0,-92),"SERVICE")
	Art.prop(self,"boxes",213,245,89)
