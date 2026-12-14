extends Node2D
## Chapter 01 — apartment ruins. Kai's canonical invitation leads into the alley brawl.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
var player: PlayerController
var kai_interaction: Interactable
var ambient_time := 0.0
var status_label: Label
var status_timer := 0.0
var dialogue_started := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "fire")
	GameState.set_value("CurrentChapter", 1)
	QuestManager.start_quest("Q01_APARTMENT_FIRE")
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	_build_world()
	_build_player()
	_build_kai()
	_build_hud()
	QuestManager.complete_objective("Q01_APARTMENT_FIRE", "escape_apartment_building")
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact") and kai_interaction and kai_interaction.can_interact():
		kai_interaction.interact()
	queue_redraw()

func _build_world() -> void:
	_add_wall(Rect2(0, 0, 640, 18))
	_add_wall(Rect2(0, 342, 640, 18))
	_add_wall(Rect2(0, 0, 18, 360))
	_add_wall(Rect2(622, 0, 18, 360))
	_add_wall(Rect2(22, 22, 196, 106))
	_add_wall(Rect2(422, 22, 196, 106))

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
	player.position = Vector2(94, 278)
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

func _build_kai() -> void:
	kai_interaction = Interactable.new()
	kai_interaction.interactable_id = "meet_kai_at_ruins"
	kai_interaction.observation = "Kai stands calmly in front of the burning apartment."
	kai_interaction.evidence_id = ""
	kai_interaction.one_shot = false
	kai_interaction.position = Vector2(414, 244)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 34.0
	collision.shape = shape
	kai_interaction.add_child(collision)
	kai_interaction.activated.connect(_on_kai_interacted)
	add_child(kai_interaction)

func _on_kai_interacted(_id: String) -> void:
	if dialogue_started:
		return
	dialogue_started = true
	QuestManager.complete_objective("Q01_APARTMENT_FIRE", "meet_kai_outside_ruins")
	DialogueManager.start_dialogue("D02_KAI_BURNING_APARTMENT")

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D02_KAI_BURNING_APARTMENT":
		return
	QuestManager.start_quest("Q01_TUTORIAL_BRAWL")
	get_tree().change_scene_to_file("res://scenes/chapter_01_brawl.tscn")

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(22, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.visible = false
	layer.add_child(status_label)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	# Apartment shell in silhouette.
	draw_rect(Rect2(22, 22, 196, 106), Color("#0B131E"))
	draw_rect(Rect2(30, 30, 180, 90), Color("#0B131E"))
	draw_rect(Rect2(42, 42, 46, 36), Color("#1C3144"))
	draw_rect(Rect2(98, 42, 92, 36), Color("#1C3144"))
	# Broken windows and flame tongues, animated with stepped polygons.
	for i in range(7):
		var fx := 44.0 + float(i * 23)
		var flicker := 4.0 + absf(sin(ambient_time * (5.0 + float(i)) + float(i))) * 12.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(fx, 108), Vector2(fx + 5, 108 - flicker),
			Vector2(fx + 11, 108), Vector2(fx + 16, 108 - flicker * 0.7),
			Vector2(fx + 19, 118), Vector2(fx - 2, 118)
		]), Color("#4A707A", 0.32 + 0.22 * absf(sin(ambient_time * 3.0 + i))))
	# Dense smoke blocks drift upward.
	for i in range(14):
		var sx := 38.0 + float((i * 37) % 170)
		var sy := 22.0 + fposmod(float(i * 29) - ambient_time * (9.0 + float(i % 4) * 3.0), 112.0)
		draw_rect(Rect2(sx, sy, 12 + (i % 3) * 5, 5), Color("#1C3144", 0.22))
	# Ruined street, debris and emergency-light pulses.
	draw_rect(Rect2(18, 140, 604, 202), Color("#0B131E"))
	for i in range(18):
		var dx := float((i * 71 + 29) % 590 + 24)
		var dy := float((i * 43 + 188) % 140 + 184)
		draw_rect(Rect2(dx, dy, 5 + i % 4, 3), Color("#1C3144"))
	var pulse := 0.18 + absf(sin(ambient_time * 2.2)) * 0.12
	draw_rect(Rect2(28, 150, 28, 5), Color("#4A707A", pulse))
	draw_rect(Rect2(584, 150, 28, 5), Color("#4A707A", pulse))
	# Kai: still silhouette, no idle fidget; his calm contrasts the fire.
	draw_rect(Rect2(406, 238, 16, 8), Color("#0B131E"))
	draw_rect(Rect2(408, 216, 12, 24), PALETTE.deep)
	draw_rect(Rect2(406, 200, 16, 17), PALETTE.shadow)
	draw_rect(Rect2(408, 196, 12, 6), PALETTE.deep)
	draw_rect(Rect2(405, 218, 4, 18), PALETTE.deep)
	draw_rect(Rect2(420, 218, 4, 18), PALETTE.deep)
	draw_string(ThemeDB.fallback_font, Vector2(34, 174), "C-4  /  RESIDENTIAL BLOCK", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 188), "08:41  ·  FIRE IN PROGRESS", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	draw_rect(Rect2(18, 18, 604, 324), Color("#4A707A", 0.55), false, 1.0)
