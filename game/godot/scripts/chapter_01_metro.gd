extends Node2D
## Chapter 01 — New-Veron metro platform. The player boards the train for OmniCorp.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
var player: PlayerController
var train_door: Interactable
var ambience_time := 0.0
const DOOR := Vector2(552, 190)
var train_offset := -220.0
var status_label: Label
var status_timer := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	_build_platform()
	_build_player()
	_build_train_interaction()
	_build_hud()
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time += delta
	train_offset = minf(0.0, train_offset + delta * 42.0)
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	train_door.position = DOOR + Vector2(train_offset, 0)
	train_door.completed = train_offset < 0.0
	if Input.is_action_just_pressed("interact") and train_door and train_door.can_interact():
		train_door.interact()
	queue_redraw()

func _build_platform() -> void:
	_add_wall(Rect2(0, 0, 640, 18))
	_add_wall(Rect2(0, 342, 640, 18))
	_add_wall(Rect2(0, 0, 18, 360))
	_add_wall(Rect2(622, 0, 18, 360))
	_add_wall(Rect2(18, 18, 604, 172))
	_add_wall(Rect2(18, 322, 604, 20))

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
	player = PlayerIsometric.new()
	player.position = Vector2(125, 266)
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

func _build_train_interaction() -> void:
	train_door = InteractableObject.new()
	train_door.interactable_id = "board_metro_train"
	train_door.observation = "The train doors slide open. The city disappears behind the glass."
	train_door.one_shot = false
	train_door.position = DOOR + Vector2(train_offset, 0)
	train_door.evidence_id = ""
	train_door.completed = true
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 38.0
	collision.shape = shape
	train_door.add_child(collision)
	train_door.activated.connect(func(_id: String):
		get_tree().change_scene_to_file("res://scenes/chapter_01_omnicorp.tscn")
	)
	add_child(train_door)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(24, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.visible = false
	layer.add_child(status_label)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	NoirWorldTreatment.draw_iso_floor(self, Rect2(22, 38, 596, 254), PALETTE.shadow, PALETTE.deep)
	# Platform tiles and warning edge.
	draw_rect(Rect2(22, 292, 596, 8), PALETTE.mid)
	for x in range(24, 620, 16):
		draw_rect(Rect2(x, 292, 7, 2), PALETTE.deep)
	# Track bed and rails.
	draw_rect(Rect2(22, 58, 596, 92), Color("#0B131E"))
	draw_rect(Rect2(22, 74, 596, 4), PALETTE.shadow)
	draw_rect(Rect2(22, 132, 596, 4), PALETTE.shadow)
	for x in range(30, 620, 26):
		draw_rect(Rect2(x, 82, 5, 44), Color("#1C3144"))
	# Station columns and ceiling lights.
	for x in [84, 250, 416, 582]:
		draw_rect(Rect2(x, 38, 12, 112), Color("#0B131E"))
		draw_rect(Rect2(x + 2, 40, 3, 108), Color("#1C3144"))
	for x in [132, 300, 468]:
		draw_rect(Rect2(x, 24, 54, 4), PALETTE.light)
	# Train slowly enters and settles at the platform.
	var tx := 300.0 + train_offset
	draw_rect(Rect2(tx, 86, 300, 104), Color("#0B131E"))
	draw_rect(Rect2(tx + 8, 94, 284, 84), Color("#1C3144"))
	for i in range(3):
		draw_rect(Rect2(tx + 22 + i * 68, 104, 52, 46), Color("#0B131E"))
		draw_rect(Rect2(tx + 26 + i * 68, 108, 44, 38), PALETTE.mid)
	draw_rect(Rect2(tx + 8, 154, 284, 8), PALETTE.deep)
	# Riveted roof, rain reflections, sliding double door and boarding strip.
	draw_rect(Rect2(tx+4, 89, 292, 3), PALETTE.mid)
	for x in range(12, 290, 16):
		draw_rect(Rect2(tx+x, 91, 2, 1), PALETTE.light)
	for i in range(3):
		var left := tx + 26 + i * 68
		draw_rect(Rect2(left, 108, 44, 9), PALETTE.shadow)
		draw_rect(Rect2(left+21, 108, 2, 38), PALETTE.deep)
		for k in range(3):
			draw_line(Vector2(left+4+k*10,138), Vector2(left+12+k*10,122), PALETTE.shadow)
	var x_door := train_door.position.x
	draw_rect(Rect2(x_door-28, 98, 56, 92), PALETTE.deep)
	for side in [-1, 1]:
		var width := 24 if train_offset < 0 else 5
		var edge := x_door-25 if side < 0 else x_door+25-width
		draw_rect(Rect2(edge,101,width,85), PALETTE.mid)
		draw_rect(Rect2(edge+1,108,width-2,32), PALETTE.shadow)
	draw_rect(Rect2(x_door-23,187,46,3), PALETTE.light)
	draw_rect(Rect2(18,190,604,5), PALETTE.mid)
	for x in range(22,617,10):
		draw_rect(Rect2(x,191,4,2), PALETTE.deep)
	if train_offset == 0:
		draw_rect(Rect2(x_door-20,191,40,3), PALETTE.light)
	draw_rect(Rect2(302,38,246,25), PALETTE.deep)
	draw_string(ThemeDB.fallback_font, Vector2(312,55), "02   /   OMNICORP     " + ("BOARD" if train_offset == 0 else "ARRIVING"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, PALETTE.light)
