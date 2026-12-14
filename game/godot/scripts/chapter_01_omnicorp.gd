extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 01 — OmniCorp office. The report decision uses the canonical data-driven choice.

const PALETTE := {
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237")
}
var player: PlayerController
const TERMINAL := Vector2(531, 261)
const DESK_PATH := "res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_office_desk.png"
var report_terminal: Interactable
var guard: GuardAI
var status_label: Label
var status_timer := 0.0
var ambient_time := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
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
	var desk_texture: Texture2D = load(DESK_PATH) as Texture2D
	_add_wall(Rect2(0, 0, 640, 18))
	_add_wall(Rect2(0, 342, 640, 18))
	_add_wall(Rect2(0, 0, 18, 360))
	_add_wall(Rect2(622, 0, 18, 360))
	_add_wall(Rect2(18, 18, 604, 10))
	_add_wall(Rect2(18, 332, 604, 10))
	_add_wall(Rect2(172, 58, 18, 110))
	_add_wall(Rect2(172, 58, 296, 18))
	_add_wall(Rect2(450, 58, 18, 110))
	for anchor in [Vector2(117,219), Vector2(253,219), Vector2(389,219), TERMINAL]:
		var desk := StaticBody2D.new()
		desk.position = anchor
		var sprite := Sprite2D.new()
		sprite.texture = desk_texture
		sprite.scale = Vector2.ONE * (104.0 / desk_texture.get_width())
		sprite.position.y = 16.0 - desk_texture.get_height() * sprite.scale.y * 0.5
		desk.add_child(sprite)
		if anchor == TERMINAL:
			var pc := (load("res://neo_viron/props/Computer.tscn") as PackedScene).instantiate() as Sprite2D
			pc.position = Vector2(11,-38)
			pc.scale = Vector2.ONE*0.19
			desk.add_child(pc)
			pc.call("interact")
		var footprint := CollisionPolygon2D.new()
		footprint.polygon = PackedVector2Array([Vector2(-50,0), Vector2(0,-25), Vector2(50,0), Vector2(0,25)])
		desk.add_child(footprint)
		var shade := LightOccluder2D.new()
		shade.occluder = OccluderPolygon2D.new()
		shade.occluder.polygon = footprint.polygon
		desk.add_child(shade)
		add_child(desk)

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
	player.position = Vector2(76, 284)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	add_child(preload("res://scripts/city_echoes.gd").new())
	preload("res://scripts/field_prop.gd").place(self,"Coffee",Vector2(252,238),48,0.105)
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
	report_terminal = InteractableObject.new()
	report_terminal.interactable_id = "inspect_factory_report"
	report_terminal.observation = "Henderson's amended factory report is waiting on the terminal."
	report_terminal.one_shot = false
	report_terminal.position = TERMINAL + Vector2(0, 30)
	report_terminal.evidence_id = "henderson_factory_report"
	report_terminal.evidence_title = "Henderson — amended factory report"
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
	Art.room(self,6,116)
	Art.prop(self,"drawer",191,144,48)
	Art.prop(self,"drawer",453,144,48)
	if report_terminal.can_interact():
		Art.sign_at(self,TERMINAL+Vector2(0,-80),"REPORT   /   01")
	Art.sign_at(self,Vector2(320,57),"OMNICORP    /    RISK + INCIDENTS")
