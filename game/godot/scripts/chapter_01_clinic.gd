extends Node2D
const Art = preload("res://scripts/noir_art.gd")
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
	player = PlayerIsometric.new()
	player.position = Vector2(90, 274)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	add_child(preload("res://scripts/city_echoes.gd").new())
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _build_maya() -> void:
	maya_interaction = InteractableObject.new()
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
	clinic_door = InteractableObject.new()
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
	Art.street(self,7,159)
	Art.prop(self,"clinic",167,204,235)
	Art.sign_at(self,Vector2(170,110),"CROSS    +    CLOSED")
	Art.prop(self,"lamp",396,239,92)
	Art.prop(self,"car",158,323,149)
	Art.prop(self,"stairs",569,279,105)
	Art.sign_at(self,Vector2(565,191),"C–4")
	Art.person(self,maya_interaction.position,"Maya",true)
