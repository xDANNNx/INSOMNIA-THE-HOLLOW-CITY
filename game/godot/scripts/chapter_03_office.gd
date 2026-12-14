extends Node2D
## Chapter 03 — the office blackout that leads directly into the police pursuit.

const PALETTE := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
var player: PlayerController
var desk_position := Vector2(520, 190)
var blackout_started := false
var blackout_timer := 0.0
var status_label: Label
var prompt_label: Label

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 3
	GameState.set_value("CurrentChapter", 3)
	if entering_chapter:
		GameState.set_value("CurrentDayPhase", "day")
		GameState.set_value("Insomnia", maxf(70.0, float(GameState.values.get("Insomnia", 70.0))))
	QuestManager.start_quest("Q03_BLACKOUT_ESCAPE")
	player = PlayerIsometric.new()
	player.position = Vector2(78, 278)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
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
		blackout_timer = 1.35
		QuestManager.complete_objective("Q03_BLACKOUT_ESCAPE", "trigger_office_blackout")
		GameState.set_value("Insomnia", 70.0)
		status_label.text = "MEMORY GAP  /  SIGNAL LOST"
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	NoirWorldTreatment.draw_iso_floor(self, Rect2(18, 204, 604, 138), PALETTE.shadow, PALETTE.deep)
	for x in [72, 214, 356, 498]:
		draw_rect(Rect2(x, 34, 8, 284), Color("#0B131E"))
	draw_rect(Rect2(420, 132, 150, 76), Color("#0B131E"))
	draw_rect(Rect2(428, 138, 134, 62), PALETTE.shadow)
	draw_rect(Rect2(444, 148, 102, 8), PALETTE.mid)
	draw_rect(Rect2(466, 172, 52, 16), PALETTE.deep)
	draw_rect(Rect2(474, 176, 36, 3), PALETTE.light)
	draw_rect(Rect2(54, 74, 210, 86), Color("#0B131E"))
	draw_rect(Rect2(62, 82, 194, 70), PALETTE.shadow)
	for i in range(5):
		draw_line(Vector2(70 + i * 36, 84), Vector2(70 + i * 36, 150), Color("#1C3144"), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "RISK & INCIDENTS  /  FLOOR 09", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(430, 124), "ALEX'S DESK", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PALETTE.light)
	if blackout_started:
		draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
		draw_string(ThemeDB.fallback_font, Vector2(240, 184), "NO MEMORY  /  NO CONTROL", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, PALETTE.light)
