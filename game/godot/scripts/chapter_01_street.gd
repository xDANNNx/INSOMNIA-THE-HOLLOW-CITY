extends Node2D
## Chapter 01 — exterior street. Canon beat: Kai is seen briefly, then obscured by a passing truck.

const PALETTE := {
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237")
}

var player: PlayerController
var metro: Interactable
var ambient_time := 0.0
var kai_flash := 0.0
var truck_pass := 0.0
var status_label: Label
var status_timer := 0.0
var kai_triggered := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	GameState.set_value("CurrentChapter", 1)
	_build_world()
	_build_player()
	_build_metro()
	_build_hud()
	_build_kai_event()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	kai_flash = maxf(0.0, kai_flash - delta)
	truck_pass = maxf(0.0, truck_pass - delta)
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact") and metro and metro.can_interact():
		metro.interact()
	queue_redraw()

func _build_world() -> void:
	_add_wall(Rect2(0, 0, 640, 18))
	_add_wall(Rect2(0, 342, 640, 18))
	_add_wall(Rect2(0, 0, 18, 360))
	_add_wall(Rect2(622, 0, 18, 360))
	# Building footprints and street furniture collision.
	_add_wall(Rect2(24, 24, 178, 86))
	_add_wall(Rect2(24, 110, 178, 12))
	_add_wall(Rect2(430, 24, 186, 72))
	_add_wall(Rect2(430, 96, 186, 12))
	_add_wall(Rect2(240, 24, 12, 58))
	_add_wall(Rect2(370, 24, 12, 58))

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
	player.position = Vector2(70, 270)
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

func _build_metro() -> void:
	metro = Interactable.new()
	metro.interactable_id = "metro_entrance"
	metro.observation = "The metro stairs descend into a darkness that swallows the station lights."
	metro.one_shot = false
	metro.position = Vector2(560, 150)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 36.0
	collision.shape = shape
	metro.add_child(collision)
	metro.activated.connect(_on_metro_interacted)
	add_child(metro)

func _on_metro_interacted(_id: String) -> void:
	get_tree().change_scene_to_file("res://scenes/chapter_01_metro.tscn")

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(20, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.visible = false
	layer.add_child(status_label)

func _show_status(message: String) -> void:
	status_label.text = message
	status_label.visible = true
	status_timer = 3.0

func _build_kai_event() -> void:
	var trigger := Area2D.new()
	trigger.position = Vector2(340, 205)
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 42.0
	collision.shape = shape
	trigger.add_child(collision)
	trigger.body_entered.connect(func(body: Node2D):
		if body == player and not kai_triggered:
			kai_triggered = true
			GameState.puzzle_flags["ch01_street_kai_sighting"] = true
			kai_flash = 2.2
			truck_pass = 1.15
	)
	add_child(trigger)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	# Sidewalk and asphalt bands, with a crisp 2:1 isometric tile grid.
	draw_rect(Rect2(18, 18, 604, 105), Color("#5C6B73"))
	draw_rect(Rect2(18, 124, 604, 218), Color("#253237"))
	for y in range(130, 342, 24):
		draw_line(Vector2(20, y), Vector2(620, y), Color("#34454A"), 1.0)
	for x in range(24, 620, 64):
		draw_line(Vector2(x, 124), Vector2(x + 26, 342), Color("#34454A", 0.75), 1.0)
	# Building façades and boarded storefront.
	draw_rect(Rect2(24, 24, 178, 86), Color("#253237"))
	draw_rect(Rect2(32, 32, 162, 70), Color("#5C6B73"))
	draw_rect(Rect2(42, 42, 54, 42), Color("#253237"))
	draw_rect(Rect2(104, 42, 78, 42), Color("#253237"))
	for i in range(5):
		draw_line(Vector2(44 + i * 10, 43), Vector2(44 + i * 10, 83), Color("#9DB4C0", 0.45), 2.0)
	draw_rect(Rect2(430, 24, 186, 72), Color("#253237"))
	draw_rect(Rect2(438, 32, 170, 56), Color("#5C6B73"))
	for i in range(4):
		draw_rect(Rect2(446 + i * 40, 40, 28, 34), Color("#253237"))
	# Streetlamp and telephone pole, overhead wire.
	draw_rect(Rect2(218, 46, 5, 80), PALETTE.deep)
	draw_rect(Rect2(210, 42, 22, 5), PALETTE.light)
	draw_rect(Rect2(398, 28, 5, 112), PALETTE.deep)
	draw_line(Vector2(400, 32), Vector2(318, 48), PALETTE.shadow, 1.0)
	draw_line(Vector2(400, 32), Vector2(482, 46), PALETTE.shadow, 1.0)
	# Drain, litter and crosswalk fragment.
	draw_rect(Rect2(286, 292, 36, 10), Color("#5C6B73"))
	for i in range(5):
		draw_line(Vector2(290 + i * 7, 294), Vector2(290 + i * 7, 300), PALETTE.deep, 1.0)
	for i in range(4):
		draw_rect(Rect2(470 + i * 28, 312, 15, 4), Color("#9DB4C0", 0.5))
	draw_rect(Rect2(246, 260, 8, 4), PALETTE.shadow)
	draw_rect(Rect2(262, 272, 6, 3), PALETTE.shadow)
	# Metro stairwell and railings.
	draw_rect(Rect2(520, 112, 84, 86), Color("#182326"))
	draw_rect(Rect2(528, 120, 68, 70), Color("#253237"))
	for i in range(5):
		draw_line(Vector2(534, 132 + i * 11), Vector2(590, 132 + i * 11), Color("#5C6B73"), 2.0)
	draw_line(Vector2(530, 118), Vector2(530, 188), PALETTE.light, 2.0)
	draw_line(Vector2(594, 118), Vector2(594, 188), PALETTE.light, 2.0)
	# Rain: short pixel streaks, deliberately sparse.
	for i in range(32):
		var x := float((i * 71 + 19) % 620 + 10)
		var y := fposmod(float((i * 53) % 360) + ambient_time * (38.0 + float(i % 7) * 4.0), 360.0)
		draw_line(Vector2(x, y), Vector2(x - 2, y + 5), Color("#9DB4C0", 0.22), 1.0)
	# Kai's brief appearance. The truck cuts across the sightline and hides him.
	if kai_flash > 0.0 and truck_pass <= 0.0:
		draw_rect(Rect2(332, 170, 16, 24), PALETTE.deep)
		draw_rect(Rect2(334, 158, 12, 13), PALETTE.shadow)
		draw_rect(Rect2(332, 155, 16, 4), PALETTE.deep)
	if truck_pass > 0.0:
		var truck_x := lerpf(-190.0, 660.0, 1.0 - truck_pass / 1.15)
		draw_rect(Rect2(truck_x, 150, 150, 64), Color("#182326"))
		draw_rect(Rect2(truck_x + 12, 158, 92, 34), Color("#5C6B73"))
		draw_rect(Rect2(truck_x + 106, 166, 34, 26), Color("#9DB4C0"))
		draw_rect(Rect2(truck_x + 18, 207, 24, 8), PALETTE.deep)
		draw_rect(Rect2(truck_x + 112, 207, 24, 8), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#9DB4C0", 0.55), false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "NEW-VERON  /  C-4 DISTRICT", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "07:24  ·  RAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
