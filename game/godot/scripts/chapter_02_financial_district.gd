extends Node2D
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
	IsoWorldKit.install(self, "financial_district")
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
	player = PlayerController.new()
	player.position = Vector2(70, 286)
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

func _add_interactable(id: String, at: Vector2, observation: String) -> void:
	var item := Interactable.new()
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
	draw_rect(Rect2(0,0,640,360), PALETTE.deep)
	draw_rect(Rect2(18,18,604,324), Color("#0B131E"))
	# Night street, broken paving and financial district towers.
	for y in range(28,338,26):
		draw_line(Vector2(20,y),Vector2(620,y),Color("#1C3144"),1.0)
	for x in range(24,620,58):
		draw_line(Vector2(x,24),Vector2(x-18,338),Color("#1C3144",0.6),1.0)
	for rect in [Rect2(42,52,110,76),Rect2(178,44,104,90),Rect2(300,42,94,92)]:
		draw_rect(rect,Color("#0B131E"))
		draw_rect(Rect2(rect.position+Vector2(7,8),rect.size-Vector2(14,16)),Color("#1C3144"))
		for wx in range(int(rect.position.x+16),int(rect.end.x-8),22):
			draw_rect(Rect2(wx,rect.position.y+18,8,16),Color("#4A707A",0.28))
	# Bank facade.
	draw_rect(Rect2(440,48,176,104),Color("#0B131E"))
	draw_rect(Rect2(450,58,156,84),Color("#1C3144"))
	draw_rect(Rect2(464,72,128,56),Color("#0B131E"))
	for x in [478,508,538,568]:
		draw_rect(Rect2(x,76,10,48),Color("#4A707A",0.45))
	draw_rect(Rect2(18,18,604,324),Color("#4A707A",0.55),false,1.0)
	draw_string(ThemeDB.fallback_font,Vector2(34,48),"NEW-VERON  /  FINANCIAL DISTRICT",HORIZONTAL_ALIGNMENT_LEFT,-1,10,PALETTE.mid)
	draw_string(ThemeDB.fallback_font,Vector2(34,62),"00:14  ·  PROJECT ASH",HORIZONTAL_ALIGNMENT_LEFT,-1,9,PALETTE.light)
	# Transformer cabinets visibly power down one by one.
	for item in [{"p":Vector2(226,194),"off":bool(transformer_states["north"])},{"p":Vector2(354,194),"off":bool(transformer_states["south"])}]:
		var p: Vector2 = item["p"]
		draw_rect(Rect2(p.x-18,p.y-22,36,44),Color("#0B131E"))
		draw_rect(Rect2(p.x-14,p.y-18,28,36),Color("#1C3144"))
		draw_circle(p,4.0,PALETTE.deep if item["off"] else Color("#4A707A"))
	# The Ash mark appears only after the player completes the interaction.
	if painted:
		draw_line(Vector2(474,94),Vector2(522,126),Color("#94B0B7"),4.0)
		draw_line(Vector2(522,126),Vector2(570,88),Color("#94B0B7"),4.0)
		draw_line(Vector2(488,126),Vector2(550,82),Color("#4A707A"),2.0)
