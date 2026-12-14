extends Node2D
## Chapter 01 — Kai's tutorial brawl. Teaches punch, block and dodge with readable telegraphs.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
var player: PlayerController
var status_label: Label
var instruction_label: Label
var status_timer := 0.0
var ambient_time := 0.0
var punched := false
var blocked := false
var dodged := false
var dodge_window := 0.0
var block_window := 0.0
var kai_windup := 1.6
var kai_strike_flash := 0.0
var successful_dodge := false
var finished := false
var hit_count := 0
var punch_fx := 0.0
var block_fx := 0.0
var dodge_fx := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "brawl")
	QuestManager.start_quest("Q01_TUTORIAL_BRAWL")
	QuestManager.complete_objective("Q01_APARTMENT_FIRE", "follow_kai_to_alley")
	_build_player()
	_build_hud()
	player.health_changed.connect(_on_health_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.defeated.connect(_on_player_defeated)
	_show_status("KAI: Show me what you can do.")
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	status_timer = maxf(0.0, status_timer - delta)
	dodge_window = maxf(0.0, dodge_window - delta)
	block_window = maxf(0.0, block_window - delta)
	kai_strike_flash = maxf(0.0, kai_strike_flash - delta)
	punch_fx = maxf(0.0, punch_fx - delta)
	block_fx = maxf(0.0, block_fx - delta)
	dodge_fx = maxf(0.0, dodge_fx - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if not finished and not player.is_defeated:
		_update_kai_attack(delta)
		_read_combat_input()
		_update_progress()
	queue_redraw()

func _physics_process(_delta: float) -> void:
	pass

func _build_player() -> void:
	player = PlayerController.new()
	player.position = Vector2(196, 256)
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

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(22, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	layer.add_child(status_label)
	instruction_label = Label.new()
	instruction_label.position = Vector2(22, 300)
	instruction_label.add_theme_font_size_override("font_size", 10)
	instruction_label.add_theme_color_override("font_color", PALETTE.mid)
	layer.add_child(instruction_label)
	instruction_label.text = "J  PUNCH     K  BLOCK     L  DODGE  ·  R RETRY"
	if DisplayServer.is_touchscreen_available():
		var touch_row := HBoxContainer.new()
		touch_row.anchor_left = 0.28
		touch_row.anchor_right = 0.98
		touch_row.anchor_top = 0.80
		touch_row.anchor_bottom = 0.96
		touch_row.alignment = BoxContainer.ALIGNMENT_END
		touch_row.add_theme_constant_override("separation", 8)
		layer.add_child(touch_row)
		for binding in [["PUNCH", "attack"], ["BLOCK", "block"], ["DODGE", "dodge"]]:
			var action_name := str(binding[1])
			var touch_button := Button.new()
			touch_button.text = str(binding[0])
			touch_button.custom_minimum_size = Vector2(88, 48)
			touch_button.button_down.connect(_on_touch_action_down.bind(action_name))
			touch_button.button_up.connect(_on_touch_action_up.bind(action_name))
			touch_row.add_child(touch_button)
	# Keep player stationary during the close-quarters tutorial.
	player.set_physics_process(false)

func _on_touch_action_down(action_name: String) -> void:
	Input.action_press(action_name)

func _on_touch_action_up(action_name: String) -> void:
	Input.action_release(action_name)

func _read_combat_input() -> void:
	if Input.is_action_just_pressed("attack") and not punched:
		punched = true
		punch_fx = 0.24
		QuestManager.complete_objective("Q01_TUTORIAL_BRAWL", "perform_punch")
		_show_status("Punch registered. Kai barely moves.")
	if Input.is_action_just_pressed("block"):
		if not player.spend_stamina(8.0):
			_show_status("Too exhausted to raise your guard.")
			return
		blocked = true
		block_window = 0.72
		block_fx = 0.9
		QuestManager.complete_objective("Q01_TUTORIAL_BRAWL", "perform_block")
		_show_status("Block held. Keep your guard up.")
	if Input.is_action_just_pressed("dodge"):
		if not player.spend_stamina(22.0):
			_show_status("Not enough stamina to dodge.")
			return
		dodged = true
		dodge_fx = 0.42
		dodge_window = 0.85
		QuestManager.complete_objective("Q01_TUTORIAL_BRAWL", "perform_dodge")
		_show_status("Dodge. Move before the strike lands.")

func _update_kai_attack(delta: float) -> void:
	kai_windup -= delta
	if kai_windup > 0.0:
		return
	kai_strike_flash = 0.24
	kai_windup = 2.8
	if dodge_window > 0.0:
		successful_dodge = true
		_show_status("You slipped past Kai's strike.")
	elif block_window > 0.0:
		player.apply_damage(2.0, Vector2(434, 230), 35.0)
		_show_status("Your guard absorbs most of the impact.")
	else:
		hit_count += 1
		player.apply_damage(12.0, Vector2(434, 230), 115.0)
		_show_status("Kai's strike catches your shoulder. Dodge during the wind-up.")

func _update_progress() -> void:
	if punched and blocked and dodged and successful_dodge:
		finished = true
		QuestManager.complete_objective("Q01_TUTORIAL_BRAWL", "complete_kai_brawl")
		_show_status("KAI: Good. Now you understand the first rule.")
		instruction_label.text = "TRAINING COMPLETE  ·  PRESS E TO CONTINUE"
		return

func _on_health_changed(current: float, maximum: float) -> void:
	_show_status("VITALS  %d / %d" % [roundi(current), roundi(maximum)])

func _on_stamina_changed(current: float, maximum: float) -> void:
	if instruction_label and not finished and not player.is_defeated:
		instruction_label.text = "HP %d   ·   STAMINA %d   ·   J PUNCH  K BLOCK  L DODGE" % [roundi(player.health), roundi(current)]

func _on_player_defeated() -> void:
	finished = false
	instruction_label.text = "KNOCKED DOWN  ·  PRESS R TO RETRY"
	_show_status("Alex cannot continue. Retry the training.")

func _show_status(message: String) -> void:
	status_label.text = message
	status_label.visible = true
	status_timer = 2.8

func _unhandled_input(event: InputEvent) -> void:
	if player != null and player.is_defeated and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		player.reset_combat_state()
		hit_count = 0
		successful_dodge = false
		punched = false
		blocked = false
		dodged = false
		finished = false
		kai_windup = 1.6
		_show_status("KAI: Again. Watch my shoulders.")
		instruction_label.text = "J  PUNCH     K  BLOCK     L  DODGE  ·  R RETRY"
		return
	if finished and event.is_action_pressed("interact"):
		get_tree().change_scene_to_file("res://scenes/chapter_02_basement.tscn")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	# Narrow alley ring, wet paving and brick walls.
	draw_rect(Rect2(26, 36, 588, 276), Color("#0B131E"))
	for y in range(42, 310, 24):
		draw_line(Vector2(28, y), Vector2(612, y), Color("#1C3144"), 1.0)
	for x in range(36, 610, 48):
		draw_line(Vector2(x, 38), Vector2(x - 22, 310), Color("#1C3144", 0.8), 1.0)
	draw_rect(Rect2(30, 40, 580, 6), PALETTE.shadow)
	draw_rect(Rect2(30, 304, 580, 6), PALETTE.shadow)
	# Alex action effects: sharp, short-lived pixel strokes, never screen-filling.
	if punch_fx > 0.0:
		draw_line(Vector2(204, 238), Vector2(248, 226), Color("#94B0B7", minf(1.0, punch_fx * 5.0)), 3.0)
		draw_line(Vector2(244, 220), Vector2(252, 232), PALETTE.mid, 2.0)
	if block_fx > 0.0:
		draw_arc(Vector2(196, 236), 27.0, -1.1, 1.1, 12, Color("#4A707A", minf(0.9, block_fx)), 2.0)
		draw_line(Vector2(210, 218), Vector2(225, 230), PALETTE.light, 2.0)
	if dodge_fx > 0.0:
		draw_rect(Rect2(176, 236, 12, 24), Color("#4A707A", dodge_fx * 0.28))
		draw_line(Vector2(190, 246), Vector2(168, 260), Color("#94B0B7", dodge_fx), 2.0)
	# Kai's silhouette.
	draw_rect(Rect2(424, 246, 20, 8), Color("#0B131E"))
	draw_rect(Rect2(428, 220, 12, 28), PALETTE.deep)
	draw_rect(Rect2(426, 202, 16, 18), PALETTE.shadow)
	draw_rect(Rect2(428, 198, 12, 6), PALETTE.deep)
	draw_rect(Rect2(424, 222, 4, 20), PALETTE.deep)
	draw_rect(Rect2(440, 222, 4, 20), PALETTE.deep)
	# Telegraph pulse is a short, controlled arc before each strike.
	if kai_windup < 0.8:
		var intensity := 0.25 + (0.8 - kai_windup) * 0.55
		draw_arc(Vector2(434, 230), 32.0, -1.0, 1.0, 12, Color("#94B0B7", intensity), 2.0)
	if kai_strike_flash > 0.0:
		draw_line(Vector2(420, 222), Vector2(394, 246), Color("#94B0B7", 0.85), 3.0)
	# Subtle floor spotlight.
	draw_colored_polygon(PackedVector2Array([Vector2(170,170),Vector2(470,170),Vector2(570,306),Vector2(70,306)]), Color("#4A707A", 0.045))
	draw_string(ThemeDB.fallback_font, Vector2(34, 60), "THE ALLEY  /  KAI'S FIRST RULE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 76), "08:52  ·  NO WITNESSES", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	draw_rect(Rect2(18, 18, 604, 324), Color("#4A707A", 0.55), false, 1.0)
