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
	var rain := (load("res://insomnia_vfx/Rain.tscn") as PackedScene).instantiate() as Node2D
	rain.position = Vector2(320, 180)
	rain.set("area", Vector2(640, 360))
	rain.set("intensity", 0.35)
	rain.z_index = 8
	add_child(rain)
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
	# Match the fence, facades and tyre contact points to the painted street.
	_block([0,0, 640,0, 640,59, 349,194, 0,355])
	_block([543,105, 640,62, 640,292, 590,288, 543,260])
	_block([365,212, 433,179, 459,192, 391,226])
	_block([508,284, 515,280, 523,284, 515,288])

func _block(coords: Array) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i+1]))
	var body := StaticBody2D.new()
	var shape := CollisionPolygon2D.new()
	shape.polygon = points
	body.add_child(shape)
	var shade := LightOccluder2D.new()
	shade.occluder = OccluderPolygon2D.new()
	shade.occluder.polygon = points
	body.add_child(shade)
	add_child(body)

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	var shadow_occluder := LightOccluder2D.new()
	shadow_occluder.name = "WallShadowOccluder"
	var shadow_polygon := OccluderPolygon2D.new()
	var half := rect.size * 0.5
	shadow_polygon.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	shadow_occluder.occluder = shadow_polygon
	body.add_child(shadow_occluder)
	add_child(body)

func _build_player() -> void:
	player = PlayerIsometric.new()
	player.position = Vector2(254, 289)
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

func _build_metro() -> void:
	metro = InteractableObject.new()
	metro.interactable_id = "metro_entrance"
	metro.observation = "The metro stairs descend into a darkness that swallows the station lights."
	metro.one_shot = false
	metro.position = Vector2(591, 313)
	metro.evidence_id = ""
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 42.0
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
	trigger.position = Vector2(487, 263)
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
	for i in range(7):
		var x := float((i * 89 + 37) % 620 + 10)
		var y := fposmod(float((i * 47 + 23) % 360) + ambient_time * (42.0 + float(i % 4) * 6.0), 360.0)
		draw_line(Vector2(x, y), Vector2(x - 2, y + 5), PALETTE.shadow, 1.0, false)
	# Kai's brief appearance. The truck cuts across the sightline and hides him.
	if kai_flash > 0.0 and truck_pass <= 0.0:
		draw_rect(Rect2(488, 218, 7, 14), PALETTE.light)
		draw_rect(Rect2(489, 212, 6, 7), PALETTE.shadow)
	if truck_pass > 0.0:
		var truck_x := lerpf(-190.0, 660.0, 1.0 - truck_pass / 1.15)
		draw_rect(Rect2(truck_x, 198, 142, 34), PALETTE.deep)
		draw_rect(Rect2(truck_x + 16, 186, 94, 38), PALETTE.shadow)
		draw_rect(Rect2(truck_x + 110, 193, 32, 31), PALETTE.mid)
		draw_rect(Rect2(truck_x + 24, 226, 22, 6), PALETTE.deep)
		draw_rect(Rect2(truck_x + 104, 226, 22, 6), PALETTE.deep)
	draw_string(ThemeDB.fallback_font, Vector2(561, 333), "METRO", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
