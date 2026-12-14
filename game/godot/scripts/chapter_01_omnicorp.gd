extends Node2D
## Chapter 01 — OmniCorp office. The report decision uses the canonical data-driven choice.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
var player: PlayerController
var report_terminal: Interactable
var guard: GuardAI
var status_label: Label
var status_timer := 0.0
var ambient_time := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "office")
	GameState.set_value("CurrentChapter", 1)
	QuestManager.start_quest("Q01_OMNICORP_REPORT")
	DialogueManager.choice_resolved.connect(_on_choice_resolved)
	_build_office()
	_build_player()
	_build_guard()
	_build_report_terminal()
	_build_hud()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact") and report_terminal and report_terminal.can_interact():
		report_terminal.interact()
	queue_redraw()

func _build_office() -> void:
	_add_wall(Rect2(0, 0, 640, 18))
	_add_wall(Rect2(0, 342, 640, 18))
	_add_wall(Rect2(0, 0, 18, 360))
	_add_wall(Rect2(622, 0, 18, 360))
	_add_wall(Rect2(18, 18, 604, 10))
	_add_wall(Rect2(18, 332, 604, 10))
	_add_wall(Rect2(172, 58, 18, 110))
	_add_wall(Rect2(172, 58, 296, 18))
	_add_wall(Rect2(450, 58, 18, 110))
	_add_wall(Rect2(80, 218, 172, 16))
	_add_wall(Rect2(390, 218, 170, 16))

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
	player.position = Vector2(76, 284)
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

func _build_guard() -> void:
	guard = GuardAI.new()
	guard.position = Vector2(320, 126)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	collision.shape = shape
	guard.add_child(collision)
	add_child(guard)
	guard.set_player(player)

func _build_report_terminal() -> void:
	report_terminal = Interactable.new()
	report_terminal.interactable_id = "inspect_factory_report"
	report_terminal.observation = "Henderson's amended factory report is waiting on the terminal."
	report_terminal.one_shot = false
	report_terminal.position = Vector2(536, 278)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 38.0
	collision.shape = shape
	report_terminal.add_child(collision)
	report_terminal.activated.connect(_on_report_interacted)
	add_child(report_terminal)

func _on_choice_resolved(choice_id: String, _option_id: String) -> void:
	if choice_id == "C01_REPORT_CHOICE":
		get_tree().change_scene_to_file("res://scenes/chapter_01_clinic.tscn")

func _on_report_interacted(_id: String) -> void:
	if GameState.values.get("ApartmentReportChoice", "undecided") != "undecided":
		_show_status("The report decision has already been recorded.")
		return
	QuestManager.complete_objective("Q01_OMNICORP_REPORT", "meet_henderson")
	QuestManager.complete_objective("Q01_OMNICORP_REPORT", "inspect_factory_report")
	DialogueManager.start_choice("C01_REPORT_CHOICE")

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(22, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.visible = false
	layer.add_child(status_label)

func _show_status(message: String) -> void:
	status_label.text = message
	status_label.visible = true
	status_timer = 3.0

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	# Large polished floor tiles.
	for y in range(34, 330, 32):
		for x in range(24, 620, 48):
			var shade := Color("#0B131E") if int(x / 48 + y / 32) % 2 == 0 else Color("#1C3144")
			draw_rect(Rect2(x, y, 46, 30), shade)
	# Glass partitions and executive office.
	draw_rect(Rect2(172, 58, 296, 10), Color("#0B131E"))
	draw_rect(Rect2(182, 68, 276, 92), Color("#1C3144", 0.28))
	for x in [230, 322, 414]:
		draw_line(Vector2(x, 68), Vector2(x, 158), Color("#4A707A", 0.65), 2.0)
	# Workstations.
	for pos in [Vector2(86, 224), Vector2(260, 224), Vector2(430, 224)]:
		draw_rect(Rect2(pos.x, pos.y, 92, 40), Color("#0B131E"))
		draw_rect(Rect2(pos.x + 8, pos.y - 18, 34, 16), Color("#4A707A"))
		draw_rect(Rect2(pos.x + 12, pos.y - 14, 26, 8), Color("#0B131E"))
	# Report terminal / desk.
	draw_rect(Rect2(494, 246, 98, 66), Color("#0B131E"))
	draw_rect(Rect2(504, 250, 76, 6), PALETTE.light)
	draw_rect(Rect2(512, 260, 60, 32), Color("#1C3144"))
	draw_rect(Rect2(520, 266, 44, 20), Color("#4A707A"))
	# Cool overhead lights and camera silhouette.
	for x in [96, 248, 400, 552]:
		draw_rect(Rect2(x, 26, 42, 3), Color("#94B0B7", 0.55))
	draw_rect(Rect2(462, 82, 12, 5), PALETTE.deep)
	draw_rect(Rect2(470, 84, 5, 8), PALETTE.shadow)
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "OMICORP  /  RISK & INCIDENTS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "07:52  ·  EXECUTIVE FLOOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	draw_rect(Rect2(18, 18, 604, 324), Color("#4A707A", 0.55), false, 1.0)
