extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 03 — dedicated top-down driving escape. No GuardAI dependency.

const PALETTE := {"light": Color("#D8E2DC"), "mid": Color("#9DB4C0"), "shadow": Color("#5C6B73"), "deep": Color("#253237")}
var car_position := Vector2(320, 304)
var car_speed := 188.0
var distance_left := 275.0
var status_label: Label
var progress_label: Label
var touch_left: Button
var touch_right: Button
var touch_brake: Button
var steer_touch := 0.0
var braking := false
var braking_touch := false
var obstacles := [Rect2(238, 226, 58, 28), Rect2(360, 148, 54, 30), Rect2(250, 72, 62, 26)]
var police_positions := [Vector2(282, 338), Vector2(360, 354)]
var finished := false
var elapsed := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	GameState.set_value("CurrentChapter", 3)
	_build_hud()
	queue_redraw()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(20, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.text = "POLICE PURSUIT  /  REACH THE FREIGHT TUNNEL"
	layer.add_child(status_label)
	progress_label = Label.new()
	progress_label.position = Vector2(20, 30)
	progress_label.add_theme_font_size_override("font_size", 9)
	progress_label.add_theme_color_override("font_color", PALETTE.mid)
	layer.add_child(progress_label)
	if DisplayServer.is_touchscreen_available():
		touch_left = _touch_button(layer, "◀", Vector2(18, 274))
		touch_right = _touch_button(layer, "▶", Vector2(112, 274))
		touch_brake = _touch_button(layer, "BRAKE", Vector2(520, 274))
		touch_left.button_down.connect(func(): steer_touch = -1.0)
		touch_left.button_up.connect(func(): steer_touch = 0.0)
		touch_right.button_down.connect(func(): steer_touch = 1.0)
		touch_right.button_up.connect(func(): steer_touch = 0.0)
		touch_brake.button_down.connect(func(): braking_touch = true)
		touch_brake.button_up.connect(func(): braking_touch = false)

func _touch_button(layer: CanvasLayer, caption: String, at: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = Vector2(72, 54)
	button.add_theme_font_size_override("font_size", 12)
	layer.add_child(button)
	return button

func _process(delta: float) -> void:
	if finished:
		return
	elapsed += delta
	var input_x := Input.get_axis("move_left", "move_right")
	if absf(steer_touch) > 0.1:
		input_x = steer_touch
	braking = Input.is_action_pressed("crouch") or braking_touch
	var speed := 116.0 if braking else car_speed
	car_position.x = clampf(car_position.x + input_x * 210.0 * delta, 202.0, 438.0)
	car_position.y = maxf(38.0, car_position.y - speed * delta)
	for obstacle in obstacles:
		var expanded: Rect2 = obstacle.grow(17.0)
		if expanded.has_point(car_position):
			car_position.y = minf(320.0, car_position.y + 26.0)
			car_position.x = clampf(car_position.x + (-1.0 if car_position.x > obstacle.get_center().x else 1.0) * 38.0, 202.0, 438.0)
			status_label.text = "IMPACT  /  KEEP CONTROL"
	distance_left = maxf(0.0, car_position.y - 38.0)
	progress_label.text = "TUNNEL APPROACH  %03d%%" % roundi((1.0 - distance_left / 266.0) * 100.0)
	for i in range(police_positions.size()):
		var police: Vector2 = police_positions[i]
		police.y = minf(car_position.y + 78.0 + i * 16.0, police.y + delta * (speed * 0.82))
		police.x = lerpf(police.x, car_position.x + (i - 0.5) * 42.0, delta * 0.65)
		police_positions[i] = police
	if car_position.y <= 40.0:
		finished = true
		QuestManager.complete_objective("Q03_BLACKOUT_ESCAPE", "escape_police_pursuit")
		get_tree().change_scene_to_file("res://scenes/chapter_03_metro.tscn")
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(190, 0, 12, 360), Color("#5C6B73"))
	draw_rect(Rect2(438, 0, 12, 360), Color("#5C6B73"))
	NeoVironWorld.floor_region(self, Rect2(202, 0, 236, 360), "wet")
	for y in range(-20, 380, 54):
		draw_rect(Rect2(315, y + fposmod(elapsed * 130.0, 54.0), 10, 28), PALETTE.mid)
	for obstacle in obstacles:
		draw_rect(obstacle, PALETTE.mid)
		Art.prop(self,"boxes",obstacle.get_center().x,obstacle.end.y,obstacle.size.x)
	# Police units close behind, but the chase remains recoverable rather than a fail-state.
	for police in police_positions:
		_draw_car(police, Color("#5C6B73"), true)
	_draw_car(car_position, PALETTE.light, false)
	draw_rect(Rect2(190, 0, 260, 360), PALETTE.shadow, false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(214, 58), "FREIGHT LINE  /  EXIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.mid)

func _draw_car(at: Vector2, body_color: Color, police: bool) -> void:
	draw_rect(Rect2(at.x - 13, at.y - 20, 26, 40), Color("#253237"))
	draw_rect(Rect2(at.x - 10, at.y - 17, 20, 34), body_color)
	draw_rect(Rect2(at.x - 8, at.y - 11, 16, 10), PALETTE.deep)
	draw_rect(Rect2(at.x - 8, at.y + 5, 16, 7), PALETTE.shadow)
	for side in [-1,1]:
		var lamp := at + Vector2(side*8,-20)
		draw_rect(Rect2(lamp.x-2,lamp.y,5,2),PALETTE.light)
		draw_rect(Rect2(lamp.x-2,at.y+17,5,2),PALETTE.light if braking and not police else PALETTE.mid)
	if police:
		draw_rect(Rect2(at.x-8,at.y-1,16,3),PALETTE.deep)
		draw_rect(Rect2(at.x-8+9*(int(elapsed*6)%2),at.y-1,7,3),PALETTE.light)
		draw_rect(Rect2(at.x - 8, at.y - 19, 7, 3), Color("#9DB4C0"))
		draw_rect(Rect2(at.x + 1, at.y - 19, 7, 3), PALETTE.mid)
