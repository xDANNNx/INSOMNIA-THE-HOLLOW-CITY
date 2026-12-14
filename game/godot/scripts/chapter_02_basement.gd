extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 02 opening environment. Story dialogue is intentionally not fabricated.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
const INTERACTION_RADIUS := 28.0
const BREAKER := Vector2(508,166)
const RECORDS := Vector2(102,182)
const INSPECTION_POINTS := [
	{"id":"breaker","position":BREAKER,"description":"The fuse box feeds the stairwell. The wiring is still live."},
	{"id":"records","position":RECORDS,"description":"Every shift sheet has the same seven names. Different dates, identical ink."}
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
	player.position = player.position.clamp(Vector2(22,155),Vector2(618,317))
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
	departure_interaction.evidence_id = ""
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
	marcus_interaction.evidence_id = ""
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
	departure_interaction.evidence_id = ""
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
	add_child(preload("res://scripts/city_echoes.gd").new())
	preload("res://scripts/field_prop.gd").place(self,"Phone",Vector2(320,224),52,0.125)
	var camera := Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _build_world() -> void:
	var desk := StaticBody2D.new()
	desk.position = Vector2(320,196)
	var base := CollisionPolygon2D.new()
	base.polygon = PackedVector2Array([Vector2(-40,0),Vector2(0,-16),Vector2(40,0),Vector2(0,16)])
	desk.add_child(base)
	add_child(desk)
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

func _show_status(message: String) -> void:
	message_label.text = message
	message_timer = 3.5
	message_label.show()

func _inspect_focused_point() -> void:
	if focused_point < 0 or focused_point >= INSPECTION_POINTS.size():
		return
	var point: Dictionary = INSPECTION_POINTS[focused_point]
	GameState.puzzle_flags["basement_"+str(point.id)] = true
	InsomniaAudio.play_spatial("door_locker_open",point.position)
	_show_status(str(point["description"]))
	message_timer = 3.0

func _draw() -> void:
	Art.room(self,9,144)
	Art.prop(self,"desk",320,207,97)
	Art.prop(self,"chair",236,223,52)
	Art.prop(self,"chair",397,221,52)
	Art.person(self,Vector2(184,210),"Marcus")
	Art.person(self,Vector2(450,227),"Vance",true)
	Art.prop(self,"stairs",561,269,116)
	Art.asset_prop(self,"Panel",BREAKER,33,GameState.puzzle_flags.has("basement_breaker"))
	Art.asset_prop(self,"Files",RECORDS,40,GameState.puzzle_flags.has("basement_records"))
