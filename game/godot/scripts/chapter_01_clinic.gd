extends Node2D
## Chapter 01 — Cross Clinic exterior. Uses the canonical D01_MAYA_CLINIC dialogue.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
var player: PlayerController
var maya_interaction: Interactable
var clinic_door: Interactable
var maya_spoken := false
var ambient_time := 0.0
var status_label: Label
var status_timer := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "clinic")
	GameState.set_value("CurrentChapter", 1)
	QuestManager.start_quest("Q01_FIND_MAYA")
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	_build_collision()
	_build_player()
	_build_maya()
	_build_hud()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact"):
		if maya_interaction and maya_interaction.can_interact():
			maya_interaction.interact()
		elif clinic_door and clinic_door.can_interact():
			clinic_door.interact()
	queue_redraw()

func _build_collision() -> void:
	_add_wall(Rect2(0, 0, 640, 18))
	_add_wall(Rect2(0, 342, 640, 18))
	_add_wall(Rect2(0, 0, 18, 360))
	_add_wall(Rect2(622, 0, 18, 360))
	_add_wall(Rect2(24, 24, 164, 112))
	_add_wall(Rect2(452, 24, 164, 112))
	_add_wall(Rect2(24, 136, 164, 12))
	_add_wall(Rect2(452, 136, 164, 12))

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
	player.position = Vector2(90, 274)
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

func _build_maya() -> void:
	maya_interaction = Interactable.new()
	maya_interaction.interactable_id = "talk_to_maya"
	maya_interaction.observation = "Maya is waiting outside the shuttered clinic."
	maya_interaction.evidence_id = ""
	maya_interaction.one_shot = false
	maya_interaction.position = Vector2(360, 220)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 30.0
	collision.shape = shape
	maya_interaction.add_child(collision)
	maya_interaction.activated.connect(_on_maya_interacted)
	add_child(maya_interaction)

func _on_maya_interacted(_id: String) -> void:
	if maya_spoken:
		_show_status("Maya has already told you what was taken from the clinic.")
		return
	DialogueManager.start_dialogue("D01_MAYA_CLINIC")

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D01_MAYA_CLINIC":
		return
	maya_spoken = true
	QuestManager.complete_objective("Q01_FIND_MAYA", "reach_closed_cross_clinic")
	QuestManager.complete_objective("Q01_FIND_MAYA", "talk_to_maya")
	QuestManager.complete_objective("Q01_FIND_MAYA", "learn_file_a_mercer_was_stolen")
	_show_status("The file was marked A. Mercer. Return to the apartment.")
	_build_apartment_return()

func _build_apartment_return() -> void:
	if clinic_door != null:
		return
	clinic_door = Interactable.new()
	clinic_door.interactable_id = "return_to_apartment"
	clinic_door.observation = "Return to the apartment building."
	clinic_door.evidence_id = ""
	clinic_door.one_shot = false
	clinic_door.position = Vector2(570, 270)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 30.0
	collision.shape = shape
	clinic_door.add_child(collision)
	clinic_door.activated.connect(func(_id: String):
		get_tree().change_scene_to_file("res://scenes/chapter_01_fire.tscn")
	)
	add_child(clinic_door)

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
	status_timer = 4.0

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	# Clinic frontage, shuttered windows and old sign.
	draw_rect(Rect2(24, 24, 164, 112), Color("#0B131E"))
	draw_rect(Rect2(34, 34, 144, 92), Color("#1C3144"))
	draw_rect(Rect2(44, 46, 124, 64), Color("#0B131E"))
	for y in range(50, 110, 8):
		draw_line(Vector2(46, y), Vector2(166, y), Color("#1C3144"), 2.0)
	draw_rect(Rect2(58, 30, 94, 7), PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(72, 27), "CROSS CLINIC", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PALETTE.light)
	# Adjacent closed storefront.
	draw_rect(Rect2(452, 24, 164, 112), Color("#0B131E"))
	draw_rect(Rect2(462, 34, 144, 92), Color("#1C3144"))
	draw_rect(Rect2(474, 46, 120, 66), Color("#0B131E"))
	for y in range(50, 110, 9):
		draw_line(Vector2(476, y), Vector2(592, y), Color("#1C3144"), 2.0)
	# Pavement, curb, scattered rain.
	draw_rect(Rect2(18, 148, 604, 194), Color("#0B131E"))
	draw_rect(Rect2(18, 148, 604, 8), PALETTE.shadow)
	for x in range(24, 620, 64):
		draw_line(Vector2(x, 158), Vector2(x + 30, 340), Color("#1C3144"), 1.0)
	for i in range(30):
		var x := float((i * 67 + 11) % 610 + 18)
		var y := fposmod(float((i * 43) % 350) + ambient_time * (30.0 + float(i % 5) * 5.0), 350.0)
		draw_line(Vector2(x, y), Vector2(x - 2, y + 5), Color("#4A707A", 0.2), 1.0)
	# Maya's readable silhouette and shoulder bag.
	draw_rect(Rect2(354, 214, 14, 10), Color("#0B131E"))
	draw_rect(Rect2(356, 194, 10, 21), PALETTE.deep)
	draw_rect(Rect2(354, 180, 14, 16), PALETTE.shadow)
	draw_rect(Rect2(356, 174, 10, 8), PALETTE.deep)
	draw_rect(Rect2(370, 204, 8, 15), PALETTE.mid)
	# Street light and reflected pool.
	draw_rect(Rect2(252, 58, 4, 116), PALETTE.deep)
	draw_rect(Rect2(244, 54, 20, 5), PALETTE.light)
	draw_colored_polygon(PackedVector2Array([Vector2(220,170),Vector2(278,170),Vector2(314,244),Vector2(190,244)]), Color("#4A707A", 0.055 + absf(sin(ambient_time * 1.4)) * 0.025))
	draw_string(ThemeDB.fallback_font, Vector2(34, 176), "CROSS CLINIC  /  CLOSED", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 190), "NEW-VERON  ·  08:16", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	draw_rect(Rect2(18, 18, 604, 324), Color("#4A707A", 0.55), false, 1.0)
