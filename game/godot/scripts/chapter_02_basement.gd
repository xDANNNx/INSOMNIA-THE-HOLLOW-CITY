extends Node2D
## Chapter 02 opening environment. Story dialogue is intentionally not fabricated.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
const INTERACTION_RADIUS := 28.0
const INSPECTION_POINTS := [
	{"id": "table", "position": Vector2(320, 204), "description": "سطح الطاولة خالٍ من أي مستند يمكن تسجيله كدليل حالياً."},
	{"id": "breaker", "position": Vector2(550, 176), "description": "لوحة القواطع قديمة؛ لا يوجد إجراء مطلوب منها في هذا المشهد."},
	{"id": "pipes", "position": Vector2(112, 64), "description": "أنابيب السقف تمتد عبر القبو، ولا يظهر عليها تفاعل متاح."}
]

var player: PlayerController
var ambient_time := 0.0
var header_label: Label
var prompt_label: Label
var message_label: Label
var interact_button: Button
var message_timer := 0.0
var focused_point := -1
var marcus_interaction: Interactable
var departure_interaction: Interactable
var basement_dialogue_started := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	GameState.set_value("CurrentChapter", 2)
	QuestManager.start_quest("Q02_BASEMENT_INTRO")
	QuestManager.complete_objective("Q02_BASEMENT_INTRO", "wake_in_basement")
	_build_player()
	_build_world()
	_build_hud()
	if bool(GameState.values.get("Chapter02SabotageComplete", false)):
		_build_marcus_interaction()
		DialogueManager.dialogue_completed.connect(_on_basement_dialogue_completed)
	else:
		_build_omnicorp_departure()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	message_timer = maxf(0.0, message_timer - delta)
	if message_label:
		message_label.visible = message_timer > 0.0
	_update_interaction_focus()
	if Input.is_action_just_pressed("interact"):
		if marcus_interaction != null and marcus_interaction.can_interact():
			marcus_interaction.interact()
		elif departure_interaction != null and departure_interaction.can_interact():
			departure_interaction.interact()
		elif focused_point >= 0:
			_inspect_focused_point()
	queue_redraw()


func _build_omnicorp_departure() -> void:
	departure_interaction = InteractableObject.new()
	departure_interaction.interactable_id = "leave_for_omnicorp_archive"
	departure_interaction.observation = "The daytime records shift is waiting at OmniCorp."
	departure_interaction.one_shot = false
	departure_interaction.position = Vector2(560, 270)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 30.0
	collision.shape = shape
	departure_interaction.add_child(collision)
	departure_interaction.activated.connect(func(_id: String):
		get_tree().change_scene_to_file("res://scenes/chapter_02_omnicorp.tscn")
	)
	add_child(departure_interaction)

func _build_marcus_interaction() -> void:
	marcus_interaction = InteractableObject.new()
	marcus_interaction.interactable_id = "meet_marcus_after_blackout"
	marcus_interaction.observation = "Marcus waits beside the gathering table."
	marcus_interaction.one_shot = false
	marcus_interaction.position = Vector2(184, 210)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 30.0
	collision.shape = shape
	marcus_interaction.add_child(collision)
	marcus_interaction.activated.connect(_on_marcus_interacted)
	add_child(marcus_interaction)

func _on_marcus_interacted(_id: String) -> void:
	if basement_dialogue_started:
		return
	basement_dialogue_started = DialogueManager.start_dialogue("D03_BASEMENT_MARCUS")

func _on_basement_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D03_BASEMENT_MARCUS":
		return
	QuestManager.complete_objective("Q02_BASEMENT_INTRO", "listen_to_kai")
	QuestManager.complete_objective("Q02_BASEMENT_INTRO", "meet_marcus")
	GameState.set_value("Chapter02Complete", true)
	_build_chapter03_departure()
	message_label.text = "CHAPTER 02 COMPLETE  ·  THE SEVEN RULES"
	message_label.visible = true
	message_timer = 6.0


func _build_chapter03_departure() -> void:
	if departure_interaction != null:
		departure_interaction.queue_free()
	departure_interaction = InteractableObject.new()
	departure_interaction.interactable_id = "begin_project_ash"
	departure_interaction.observation = "The next shift begins at OmniCorp. The city outside is already changing."
	departure_interaction.one_shot = false
	departure_interaction.position = Vector2(560, 270)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 30.0
	collision.shape = shape
	departure_interaction.add_child(collision)
	departure_interaction.activated.connect(func(_id: String):
		get_tree().change_scene_to_file("res://scenes/chapter_03_office.tscn")
	)
	add_child(departure_interaction)

func _build_player() -> void:
	player = PlayerIsometric.new()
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
	layer.layer = 5
	add_child(layer)
	header_label = Label.new()
	header_label.position = Vector2(22, 12)
	header_label.add_theme_font_size_override("font_size", 10)
	header_label.add_theme_color_override("font_color", PALETTE.light)
	header_label.text = "THE BASEMENT  /  CHAPTER 02"
	layer.add_child(header_label)

	prompt_label = Label.new()
	prompt_label.position = Vector2(22, 326)
	prompt_label.add_theme_font_size_override("font_size", 10)
	prompt_label.add_theme_color_override("font_color", PALETTE.light)
	prompt_label.text = ""
	layer.add_child(prompt_label)

	message_label = Label.new()
	message_label.position = Vector2(22, 306)
	message_label.add_theme_font_size_override("font_size", 9)
	message_label.add_theme_color_override("font_color", PALETTE.mid)
	message_label.text = ""
	message_label.visible = false
	layer.add_child(message_label)
	if DisplayServer.is_touchscreen_available():
		interact_button = Button.new()
		interact_button.text = "فحص"
		interact_button.position = Vector2(548, 278)
		interact_button.size = Vector2(70, 46)
		interact_button.add_theme_font_size_override("font_size", 10)
		interact_button.disabled = true
		interact_button.pressed.connect(_on_interact_button_pressed)
		layer.add_child(interact_button)

func _update_interaction_focus() -> void:
	focused_point = -1
	var closest_distance := INTERACTION_RADIUS + 0.01
	for index in range(INSPECTION_POINTS.size()):
		var point: Dictionary = INSPECTION_POINTS[index]
		var distance: float = player.global_position.distance_to(point["position"])
		if distance <= INTERACTION_RADIUS and distance < closest_distance:
			closest_distance = distance
			focused_point = index
	if prompt_label:
		prompt_label.text = "E / A  —  فحص" if focused_point >= 0 else ""
	if interact_button:
		interact_button.disabled = focused_point < 0

func _on_interact_button_pressed() -> void:
	_inspect_focused_point()

func _inspect_focused_point() -> void:
	if focused_point < 0 or focused_point >= INSPECTION_POINTS.size():
		return
	var point: Dictionary = INSPECTION_POINTS[focused_point]
	message_label.text = str(point["description"])
	message_timer = 3.0

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#0B131E"))
	# Stone back wall and a separate tiled floor keep room planes readable.
	draw_rect(Rect2(24, 70, 592, 118), PALETTE.shadow)
	for row in range(5):
		var brick_y := 82 + row * 22
		draw_line(Vector2(24, brick_y), Vector2(616, brick_y), PALETTE.deep, 1.0, false)
		var offset := 28 if row % 2 == 0 else 0
		for brick_x in range(24 + offset, 620, 56):
			draw_line(Vector2(brick_x, brick_y - 22), Vector2(brick_x, brick_y), PALETTE.deep, 1.0, false)
	NoirWorldTreatment.draw_iso_floor(self, Rect2(24, 190, 592, 140), PALETTE.shadow, PALETTE.deep)
	# Structural beams stay on the back wall and do not run through the floor.
	for y in range(34, 180, 36):
		draw_line(Vector2(24, y), Vector2(616, y), Color("#1C3144"), 1.0)
	for x in [72, 216, 360, 504]:
		draw_rect(Rect2(x, 28, 8, 160), Color("#0B131E"))
		draw_rect(Rect2(x + 2, 28, 2, 160), PALETTE.shadow)
	# Central gathering table and scattered chairs.
	draw_rect(Rect2(236, 154, 168, 62), Color("#0B131E"))
	draw_rect(Rect2(242, 150, 156, 54), Color("#1C3144"))
	draw_rect(Rect2(260, 164, 34, 20), Color("#0B131E"))
	draw_rect(Rect2(302, 164, 82, 4), PALETTE.mid)
	for pos in [Vector2(220,160),Vector2(412,160),Vector2(260,226),Vector2(368,226)]:
		draw_rect(Rect2(pos.x, pos.y, 18, 22), Color("#0B131E"))
		draw_rect(Rect2(pos.x + 3, pos.y + 3, 12, 14), PALETTE.shadow)
	# Pipework, breaker cabinet and a single overhead lamp.
	draw_rect(Rect2(24, 52, 592, 5), PALETTE.shadow)
	draw_rect(Rect2(24, 64, 592, 3), Color("#1C3144"))
	draw_rect(Rect2(520, 84, 62, 88), Color("#0B131E"))
	draw_rect(Rect2(526, 90, 50, 76), Color("#1C3144"))
	for i in range(5):
		draw_rect(Rect2(532, 98 + i * 12, 38, 3), PALETTE.mid)
	draw_rect(Rect2(294, 28, 52, 5), PALETTE.light)
	# One hard pixel lamp keeps the basement legible without a screen-wide glow.
	# Two waiting silhouettes; their story interactions are reserved for sourced dialogue.
	draw_rect(Rect2(174, 220, 18, 8), Color("#0B131E"))
	draw_rect(Rect2(178, 196, 10, 25), PALETTE.deep)
	draw_rect(Rect2(176, 180, 14, 17), PALETTE.shadow)
	draw_rect(Rect2(178, 176, 10, 6), PALETTE.deep)
	draw_rect(Rect2(440, 222, 20, 8), Color("#0B131E"))
	draw_rect(Rect2(444, 196, 12, 27), PALETTE.deep)
	draw_rect(Rect2(442, 180, 16, 18), PALETTE.shadow)
	draw_rect(Rect2(444, 176, 12, 6), PALETTE.deep)
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "THE BASEMENT  /  NEW-VERON", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "CHAPTER 02  ·  THE SEVEN RULES", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	# Proximity-only corner FX: shown only when the player is close enough.
	if focused_point >= 0:
		var focus_position: Vector2 = INSPECTION_POINTS[focused_point]["position"]
		var pulse := 0.75 + absf(sin(ambient_time * 4.0)) * 0.25
		var glow := Color(PALETTE.light, pulse)
		draw_arc(focus_position, 13.0, 0.0, TAU, 24, glow, 1.2)
		draw_line(focus_position + Vector2(-17, 0), focus_position + Vector2(-12, 0), glow, 1.0)
		draw_line(focus_position + Vector2(12, 0), focus_position + Vector2(17, 0), glow, 1.0)
