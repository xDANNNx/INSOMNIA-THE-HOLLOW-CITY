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
	for kind in ["Smoke","Sparks"]:
		var effect: Node2D = (load("res://insomnia_vfx/"+kind+".tscn") as PackedScene).instantiate()
		effect.position = Vector2(119,144)
		effect.scale = Vector2.ONE*0.65
		add_child(effect)
		if kind == "Sparks":
			var timer := Timer.new()
			timer.wait_time = 1.7
			timer.timeout.connect(func(): effect.call("play"))
			add_child(timer)
			timer.start()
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
	var facade := NeoVironWorld.texture("res://neo_viron/tiles/iso32_reverse.png")
	for bay in 4:
		var base := 196-bay*32
		for y in range(-60,base-63,32):
			draw_texture_rect_region(facade,Rect2(32+bay*64,y,64,64),Rect2(0,128,64,64))
	draw_texture_rect(NeoVironWorld.texture("res://neo_viron/props/Apartment1.png"),Rect2(54,46,126,126),false)
	Art.prop(self,"bins",52,210,76)
	Art.sign_at(self,Vector2(112,62),"C–4")
	Art.prop(self,"bins",555,233,89)
	Art.person(self,kai_interaction.position,"Kai",true)
	Art.sign_at(self,Vector2(414,186),"KAI")
