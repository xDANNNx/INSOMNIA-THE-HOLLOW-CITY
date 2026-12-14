extends Node2D
const Art = preload("res://scripts/noir_art.gd")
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
	player = PlayerIsometric.new()
	player.position = Vector2(196, 256)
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

func _combat_effect(effect_name: String, at: Vector2) -> void:
	if not bool(SettingsManager.get_setting("particles", true)):
		return
	var packed := load("res://insomnia_vfx/" + effect_name + ".tscn") as PackedScene
	if packed == null:
		return
	var fx := packed.instantiate() as Node2D
	fx.position = at
	fx.scale = Vector2.ONE * 0.5
	fx.z_index = 10
	fx.set("free_after", true)
	add_child(fx)

func _read_combat_input() -> void:
	if Input.is_action_just_pressed("attack") and not punched:
		player.play_combat_pose("punch", 4.0 / 13.0, Vector2(434, 253))
		InsomniaAudio.variant("punch")
		punched = true
		punch_fx = 0.24
		QuestManager.complete_objective("Q01_TUTORIAL_BRAWL", "perform_punch")
		_show_status("Punch registered. Kai barely moves.")
	if Input.is_action_just_pressed("block"):
		if not player.spend_stamina(8.0):
			_show_status("Too exhausted to raise your guard.")
			return
		player.play_combat_pose("guard", 0.72, Vector2(434, 253))
		blocked = true
		block_window = 0.72
		block_fx = 0.9
		_combat_effect("Block", player.position + Vector2(0, -20))
		QuestManager.complete_objective("Q01_TUTORIAL_BRAWL", "perform_block")
		_show_status("Block held. Keep your guard up.")
	if Input.is_action_just_pressed("dodge"):
		if not player.spend_stamina(22.0):
			_show_status("Not enough stamina to dodge.")
			return
		player.play_combat_pose("dodge", 5.0 / 12.0, Vector2(434, 253))
		dodged = true
		dodge_fx = 0.42
		_combat_effect("Dodge", player.position + Vector2(0, -20))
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
		if player.apply_damage(12.0, Vector2(434, 230), 115.0):
			_combat_effect("Impact", player.position + Vector2(0, -20))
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
	Art.street(self,3,151)
	Art.prop(self,"boxes",103,193,106)
	Art.prop(self,"lamp",436,277,114)
	Art.person(self,Vector2(434,253),"Kai",true)
	# Alex action effects: sharp, short-lived pixel strokes, never screen-filling.
	if punch_fx > 0.0:
		draw_line(Vector2(204, 238), Vector2(248, 226), PALETTE.light, 2.0, false)
		draw_line(Vector2(244, 220), Vector2(252, 232), PALETTE.mid, 2.0)
	if block_fx > 0.0:
		draw_arc(Vector2(196, 236), 27.0, -1.1, 1.1, 12, PALETTE.mid, 1.0, false)
		draw_line(Vector2(210, 218), Vector2(225, 230), PALETTE.light, 2.0)
	if dodge_fx > 0.0:
		draw_rect(Rect2(176, 236, 12, 24), PALETTE.shadow)
		draw_line(Vector2(190, 246), Vector2(168, 260), PALETTE.light, 1.0, false)
	# Kai's silhouette.
	# Telegraph pulse is a short, controlled arc before each strike.
	if kai_windup < 0.8:
		draw_arc(Vector2(434, 230), 32.0, -1.0, 1.0, 12, PALETTE.light, 1.0, false)
	if kai_strike_flash > 0.0:
		draw_line(Vector2(420, 222), Vector2(394, 246), PALETTE.light, 2.0, false)
	draw_string(ThemeDB.fallback_font, Vector2(34, 60), "THE ALLEY  /  KAI'S FIRST RULE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(34, 76), "08:52  ·  NO WITNESSES", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
