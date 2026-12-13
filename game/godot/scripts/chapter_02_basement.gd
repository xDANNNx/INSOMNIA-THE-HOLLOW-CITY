extends Node2D
## Chapter 02 opening environment shell. Uses no invented dialogue; the authored briefing remains data-driven.

const PALETTE := {
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237")
}
var player: PlayerController
var ambient_time := 0.0
var status_label: Label
var status_timer := 0.0

func _ready() -> void:
	GameState.set_value("CurrentChapter", 2)
	QuestManager.start_quest("Q02_BASEMENT_INTRO")
	QuestManager.complete_objective("Q02_BASEMENT_INTRO", "wake_in_basement")
	_build_player()
	_build_world()
	_build_hud()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	queue_redraw()

func _build_player() -> void:
	player = PlayerController.new()
	player.position = Vector2(300, 266)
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

func _build_world() -> void:
	for rect in [Rect2(0,0,640,18),Rect2(0,342,640,18),Rect2(0,0,18,360),Rect2(622,0,18,360)]:
		var body := StaticBody2D.new()
		body.position = rect.position + rect.size / 2.0
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(22, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.text = "THE BASEMENT  /  CHAPTER 02"
	layer.add_child(status_label)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#253237"))
	# Low ceiling beams and damp concrete floor.
	for y in range(34, 330, 36):
		draw_line(Vector2(24, y), Vector2(616, y), Color("#34454A"), 1.0)
	for x in [72, 216, 360, 504]:
		draw_rect(Rect2(x, 28, 8, 300), Color("#182326"))
		draw_rect(Rect2(x + 2, 28, 2, 300), PALETTE.shadow)
	# Central gathering table and scattered chairs.
	draw_rect(Rect2(236, 154, 168, 62), Color("#182326"))
	draw_rect(Rect2(242, 150, 156, 54), Color("#5C6B73"))
	draw_rect(Rect2(260, 164, 34, 20), Color("#253237"))
	draw_rect(Rect2(302, 164, 82, 4), PALETTE.mid)
	for pos in [Vector2(220,160),Vector2(412,160),Vector2(260,226),Vector2(368,226)]:
		draw_rect(Rect2(pos.x, pos.y, 18, 22), Color("#253237"))
		draw_rect(Rect2(pos.x + 3, pos.y + 3, 12, 14), PALETTE.shadow)
	# Pipework, breaker cabinet and a single overhead lamp.
	draw_rect(Rect2(24, 52, 592, 5), PALETTE.shadow)
	draw_rect(Rect2(24, 64, 592, 3), Color("#5C6B73"))
	draw_rect(Rect2(520, 84, 62, 88), Color("#182326"))
	draw_rect(Rect2(526, 90, 50, 76), Color("#5C6B73"))
	for i in range(5):
		draw_rect(Rect2(532, 98 + i * 12, 38, 3), PALETTE.mid)
	draw_rect(Rect2(294, 28, 52, 5), PALETTE.light)
	var flicker := 0.12 + absf(sin(ambient_time * 2.1)) * 0.08
	draw_colored_polygon(PackedVector2Array([Vector2(268,34),Vector2(372,34),Vector2(448,300),Vector2(192,300)]), Color("#9DB4C0", flicker))
	# Two figures wait at opposite ends of the table; no unsourced dialogue is fabricated here.
	draw_rect(Rect2(174, 220, 18, 8), Color("#182326"))
	draw_rect(Rect2(178, 196, 10, 25), PALETTE.deep)
	draw_rect(Rect2(176, 180, 14, 17), PALETTE.shadow)
	draw_rect(Rect2(178, 176, 10, 6), PALETTE.deep)
	draw_rect(Rect2(440, 222, 20, 8), Color("#182326"))
	draw_rect(Rect2(444, 196, 12, 27), PALETTE.deep)
	draw_rect(Rect2(442, 180, 16, 18), PALETTE.shadow)
	draw_rect(Rect2(444, 176, 12, 6), PALETTE.deep)
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "THE BASEMENT  /  NEW-VERON", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "CHAPTER 02  ·  THE SEVEN RULES", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	draw_rect(Rect2(18, 18, 604, 324), Color("#9DB4C0", 0.55), false, 1.0)
