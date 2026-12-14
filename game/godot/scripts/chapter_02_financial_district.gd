extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 02 — night sabotage at the financial district and central bank.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}

var player: PlayerController
var interactables: Array[Interactable] = []
var transformer_states := {"north": false, "south": false}
var painted := false
var ambient_time := 0.0
var status_label: Label
var status_timer := 0.0
var mission_complete := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	GameState.set_value("CurrentChapter", 2)
	QuestManager.start_quest("Q02_FINANCIAL_BLACKOUT")
	QuestManager.complete_objective("Q02_FINANCIAL_BLACKOUT", "reach_financial_district")
	_build_world()
	_build_player()
	_build_interactions()
	_build_hud()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	queue_redraw()

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size * 0.5
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	var half := rect.size * 0.5
	var occluder := LightOccluder2D.new()
	occluder.occluder = OccluderPolygon2D.new()
	occluder.occluder.polygon = PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)])
	body.add_child(occluder)
	add_child(body)

func _build_world() -> void:
	for rect in [Rect2(0,0,640,18),Rect2(0,342,640,18),Rect2(0,0,18,360),Rect2(622,0,18,360)]:
		_add_wall(rect)
	# Bank frontage and service-yard boundaries.
	_add_wall(Rect2(440,48,176,12))
	_add_wall(Rect2(440,48,12,104))
	_add_wall(Rect2(604,48,12,104))
	_add_wall(Rect2(440,140,54,12))
	_add_wall(Rect2(552,140,64,12))

func _build_player() -> void:
	player = PlayerIsometric.new()
	player.position = Vector2(70, 286)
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

func _add_interactable(id: String, at: Vector2, observation: String) -> void:
	var item := InteractableObject.new()
	item.interactable_id = id
	item.observation = observation
	item.evidence_id = ""
	item.one_shot = false
	item.position = at
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 26.0
	collision.shape = shape
	item.add_child(collision)
	item.activated.connect(_on_interaction)
	add_child(item)
	interactables.append(item)

func _build_interactions() -> void:
	_add_interactable("transformer_north", Vector2(226, 194), "The northern transformer drops offline.")
	_add_interactable("transformer_south", Vector2(354, 194), "The southern transformer drops offline.")
	_add_interactable("central_bank_ash", Vector2(528, 188), "The Ash symbol is painted across the central bank frontage.")

func _try_interact() -> void:
	var nearest: Interactable = null
	var nearest_distance := 29.0
	for item in interactables:
		if item.can_interact():
			var distance := player.global_position.distance_to(item.global_position)
			if distance < nearest_distance:
				nearest = item
				nearest_distance = distance
	if nearest != null:
		nearest.interact()
	else:
		_show_status("Move closer to the transformer or bank wall.")

func _on_interaction(id: String) -> void:
	if mission_complete:
		return
	if id == "transformer_north" or id == "transformer_south":
		var key := "north" if id == "transformer_north" else "south"
		if not bool(transformer_states[key]):
			transformer_states[key] = true
			_show_status("TRANSFORMER DISABLED  ·  %d / 2" % _disabled_count())
		if _disabled_count() == 2:
			QuestManager.complete_objective("Q02_FINANCIAL_BLACKOUT", "disable_transformers")
			_show_status("FINANCIAL DISTRICT BLACKOUT  ·  Mark the central bank.")
	elif id == "central_bank_ash":
		if _disabled_count() < 2:
			_show_status("The transformer operation must be completed first.")
		elif not painted:
			painted = true
			QuestManager.complete_objective("Q02_FINANCIAL_BLACKOUT", "paint_ash_symbol_on_central_bank")
			GameState.set_value("Chapter02SabotageComplete", true)
			mission_complete = true
			_show_status("PROJECT ASH  ·  RETURN TO THE BASEMENT")
			queue_redraw()
			get_tree().change_scene_to_file("res://scenes/chapter_02_basement.tscn")

func _disabled_count() -> int:
	var total := 0
	for value in transformer_states.values():
		if value:
			total += 1
	return total

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(22, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	layer.add_child(status_label)

func _show_status(message: String) -> void:
	status_label.text = message
	status_label.visible = true
	status_timer = 3.4

func _draw() -> void:
	NeoVironWorld.floor_region(self, Rect2(0, 204, 640, 156), "wet")
	Art.sign_at(self,Vector2(528,143),"CENTRAL BANK")
	for x in [226,354]:
		var off := bool(transformer_states["north" if x == 226 else "south"])
		var panel := NeoVironWorld.texture("res://neo_viron/props/Panel0.png" if off else "res://neo_viron/props/Panel1.png")
		if panel != null:
			draw_texture_rect(panel, Rect2(x-44,110,88,88), false)
		Art.sign_at(self,Vector2(x,130),"OFF" if off else "POWER")

	# The Ash mark appears only after the player completes the interaction.
	if painted:
		draw_line(Vector2(474,94),Vector2(522,126),Color("#94B0B7"),4.0)
		draw_line(Vector2(522,126),Vector2(570,88),Color("#94B0B7"),4.0)
		draw_line(Vector2(488,126),Vector2(550,82),Color("#4A707A"),2.0)
