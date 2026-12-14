extends Node2D
const Art = preload("res://scripts/noir_art.gd")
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
	player = PlayerIsometric.new()
	player.position = Vector2(94, 278)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	add_child(preload("res://scripts/city_echoes.gd").new())
	var camera := Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _build_kai() -> void:
	kai_interaction = InteractableObject.new()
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
	Art.street(self,1,161)
	Art.prop(self,"clinic",163,194,242)
	for i in range(19):
		var x := 73 + i*9
		var tip := 110 - int(absf(sin(Time.get_ticks_msec()*0.005+i))*45)
		draw_colored_polygon(PackedVector2Array([Vector2(x,143),Vector2(x+5,tip),Vector2(x+14,143)]),PALETTE.mid)
		draw_rect(Rect2(x+4,124+i%8,5,15-i%8),PALETTE.light)
	Art.prop(self,"bins",555,233,89)
	Art.person(self,kai_interaction.position,"Kai",true)
	Art.sign_at(self,Vector2(414,186),"KAI")
