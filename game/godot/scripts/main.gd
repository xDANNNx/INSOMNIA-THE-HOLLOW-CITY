extends Node2D

const PALETTE := {
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237")
}

var player: PlayerController
var guard: GuardAI
var record: Interactable
var status_text := "WASD / Arrows · E Interact · Shift Sprint · Ctrl Crouch"
var _message_timer := 0.0

func _ready() -> void:
	_build_room()
	_build_player()
	_build_guard()
	_build_record()
	queue_redraw()

func _process(delta: float) -> void:
	_message_timer = maxf(0.0, _message_timer - delta)
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("case_file"):
		_show_message("CASE FILE  ·  Evidence collected: %d" % GameState.collected_evidence.size())
	if Input.is_action_just_pressed("pause"):
		_show_message("PAUSED  ·  F5 Save  ·  F9 Load")
	if Input.is_key_pressed(KEY_F5) and Input.is_key_pressed(KEY_CTRL):
		SaveManager.save_game()
		_show_message("Progress saved.")
	if Input.is_key_pressed(KEY_F9) and Input.is_key_pressed(KEY_CTRL):
		if SaveManager.load_game():
			_show_message("Progress restored.")
		else:
			_show_message("No compatible save found.")
	queue_redraw()

func _build_room() -> void:
	var bounds := Rect2(24, 24, 592, 312)
	_add_wall(Rect2(0, 0, 640, 24))
	_add_wall(Rect2(0, 336, 640, 24))
	_add_wall(Rect2(0, 0, 24, 360))
	_add_wall(Rect2(616, 0, 24, 360))
	_add_wall(Rect2(180, 68, 220, 18))
	_add_wall(Rect2(180, 68, 18, 118))
	_add_wall(Rect2(420, 68, 18, 118))
	_add_wall(Rect2(82, 206, 145, 16))
	_add_wall(Rect2(292, 222, 170, 16))
	_add_wall(Rect2(500, 108, 18, 130))

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	body.add_child(shape)
	add_child(body)

func _build_player() -> void:
	player = PlayerController.new()
	player.position = Vector2(74, 292)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	player.noise_emitted.connect(_on_player_noise)
	add_child(player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _build_guard() -> void:
	guard = GuardAI.new()
	guard.position = Vector2(325, 126)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	collision.shape = shape
	guard.add_child(collision)
	add_child(guard)
	guard.set_player(player)

func _build_record() -> void:
	record = Interactable.new()
	record.position = Vector2(548, 294)
	record.observation = "OmniCorp water-quality incident records. The sample reference and supervisor amendment do not agree."
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 28.0
	collision.shape = shape
	record.add_child(collision)
	record.activated.connect(func(_id: String): _show_message(record.observation))
	add_child(record)

func _on_player_noise(source: Vector2, radius: float) -> void:
	guard.hear_noise(source, radius)

func _try_interact() -> void:
	if record.can_interact():
		record.interact()
	else:
		_show_message("")

func _show_message(message: String) -> void:
	status_text = message
	_message_timer = 3.5

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	for y in range(34, 336, 24):
		draw_line(Vector2(30, y), Vector2(610, y), Color("#34454A"), 1.0)
	draw_rect(Rect2(26, 26, 588, 308), Color("#34454A"), false, 2.0)
	draw_rect(Rect2(112, 148, 52, 35), Color("#43565D"))
	draw_rect(Rect2(478, 270, 62, 35), Color("#43565D"))
	draw_rect(Rect2(254, 282, 52, 30), Color("#43565D"))
	draw_string(ThemeDB.fallback_font, Vector2(42, 48), "OMNICORP  /  RECORDS LEVEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(42, 62), "SUSPICION  %02d%%     ALERTS  %02d" % [roundi(guard.suspicion) if guard else 0, guard.alert_count if guard else 0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	if _message_timer > 0.0 and not status_text.is_empty():
		draw_rect(Rect2(18, 310, 604, 34), Color("#182326"))
		draw_rect(Rect2(18, 310, 604, 34), PALETTE.mid, false, 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(28, 331), status_text, HORIZONTAL_ALIGNMENT_LEFT, 580, 10, PALETTE.light)
