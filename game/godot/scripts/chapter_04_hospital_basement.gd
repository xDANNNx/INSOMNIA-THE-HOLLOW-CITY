extends Node2D
## Chapter 04 — rescue Marcus's captive and reveal the canonical truth.

const C := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
var player: PlayerController
var status: Label
var prompt: Label
var cross_position := Vector2(504, 126)
var desk_position := Vector2(530, 278)
var marcus_position := Vector2(382, 214)
var boss_hp := 3
var boss_windup := 1.8
var boss_recovery := 0.0
var block_window := 0.0
var dodge_window := 0.0
var boss_flash := 0.0
var player_flash := 0.0
var boss_defeated := false
var cross_freed := false
var dialogue_done := false
var receipt_collected := false
var chapter_exit_ready := false
var started := false
var status_timer := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "hospital")
	GameState.set_value("CurrentChapter", 4)
	QuestManager.start_quest("Q04_RESCUE_CROSS")
	QuestManager.complete_objective("Q04_RESCUE_CROSS", "find_cross")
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
	var layer := CanvasLayer.new()
	add_child(layer)
	status = _label(layer, Vector2(20,12), "ABANDONED HOSPITAL  /  BASEMENT")
	prompt = _label(layer, Vector2(20,326), "J ATTACK  K BLOCK  L DODGE")
	player.health_changed.connect(_on_health_changed)
	player.defeated.connect(_on_player_defeated)
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	if DisplayServer.is_touchscreen_available():
		_add_touch_controls(layer)

func _label(layer: CanvasLayer, at: Vector2, value: String) -> Label:
	var l := Label.new()
	l.position = at
	l.text = value
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", C.light if at.y < 40 else C.mid)
	layer.add_child(l)
	return l

func _add_touch_controls(layer: CanvasLayer) -> void:
	var row := HBoxContainer.new()
	row.anchor_left = 0.30
	row.anchor_right = 0.98
	row.anchor_top = 0.80
	row.anchor_bottom = 0.96
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 6)
	layer.add_child(row)
	for pair in [["ATTACK","attack"],["BLOCK","block"],["DODGE","dodge"]]:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(82,46)
		var action := str(pair[1])
		b.button_down.connect(func(): Input.action_press(action))
		b.button_up.connect(func(): Input.action_release(action))
		row.add_child(b)

func _process(delta: float) -> void:
	boss_windup = maxf(0.0, boss_windup-delta)
	boss_recovery = maxf(0.0, boss_recovery-delta)
	block_window = maxf(0.0, block_window-delta)
	dodge_window = maxf(0.0, dodge_window-delta)
	boss_flash = maxf(0.0, boss_flash-delta)
	player_flash = maxf(0.0, player_flash-delta)
	status_timer = maxf(0.0,status_timer-delta)
	if player.is_defeated:
		prompt.text = "KNOCKED DOWN  /  PRESS R TO RETRY"
		queue_redraw()
		return
	if not boss_defeated:
		marcus_position = marcus_position.move_toward(player.global_position, 42.0 * delta)
		_update_boss_combat()
	elif not cross_freed:
		var near_cross := player.global_position.distance_to(cross_position) <= 36.0
		prompt.text = "E / A  —  FREE DR. CROSS" if near_cross else "MARCUS DEFEATED  /  FIND THE DOCTOR"
		if near_cross and Input.is_action_just_pressed("interact"):
			cross_freed = true
			QuestManager.complete_objective("Q04_RESCUE_CROSS","free_cross")
			GameState.set_value("Insomnia", 0.0)
			QuestManager.start_quest("Q04_TRUTH_EVIDENCE")
			status.text = "DR. CROSS RESCUED  /  HE HAS SOMETHING TO TELL YOU"
			DialogueManager.start_dialogue("D05_CROSS_REVELATION")
	elif dialogue_done and not receipt_collected:
		var near_desk := player.global_position.distance_to(desk_position) <= 36.0
		prompt.text = "E / A  —  INSPECT THE DOCTOR'S DESK" if near_desk else "THE DOCTOR'S RECEIPT IS STILL HERE"
		if near_desk and Input.is_action_just_pressed("interact"):
			_collect_receipt()
	elif receipt_collected and not chapter_exit_ready:
		prompt.text = "E / A  —  LEAVE THE HOSPITAL"
		if Input.is_action_just_pressed("interact"):
			chapter_exit_ready = true
			get_tree().change_scene_to_file("res://scenes/chapter_05_hunting_ghosts.tscn")
	else:
		prompt.text = "CHAPTER 04 COMPLETE  /  RECEIPT SECURED"
	queue_redraw()

func _update_boss_combat() -> void:
	if Input.is_action_just_pressed("attack") and boss_recovery <= 0.0 and player.global_position.distance_to(marcus_position) < 78.0:
		boss_hp -= 1
		boss_recovery = 0.55
		boss_flash = 0.22
		status.text = "HIT CONFIRMED  /  MARCUS %d" % maxi(0,boss_hp)
		status_timer = 1.5
		if boss_hp <= 0:
			boss_defeated = true
			GameState.set_value("MarcusDefeated",true)
			QuestManager.complete_objective("Q04_RESCUE_CROSS","defeat_marcus")
			status.text = "MARCUS DOWN  /  THE DOCTOR IS FREE TO REACH"
			status_timer = 3.0
	if Input.is_action_just_pressed("block"):
		if player.spend_stamina(7.0):
			block_window = 0.82
	if Input.is_action_just_pressed("dodge"):
		if player.spend_stamina(18.0):
			dodge_window = 0.72
	if boss_windup <= 0.0:
		boss_windup = 2.55
		boss_flash = 0.24
		if player.global_position.distance_to(marcus_position) > 112.0:
			status.text = "MARCUS ADVANCES  /  CLOSE THE DISTANCE"
			status_timer = 1.0
		elif dodge_window > 0.0:
			status.text = "DODGE  /  MARCUS MISSES"
			status_timer = 1.0
		elif block_window > 0.0:
			player.apply_damage(3.0,marcus_position,30.0)
			status.text = "BLOCKED  /  IMPACT REDUCED"
			status_timer = 1.0
		else:
			player.apply_damage(12.0,marcus_position,95.0)
			status.text = "MARCUS STRIKES  /  BLOCK OR DODGE"
			status_timer = 1.2

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D05_CROSS_REVELATION":
		return
	dialogue_done = true
	QuestManager.complete_objective("Q04_TRUTH_EVIDENCE","listen_to_cross_revelation")
	status.text = "THE RECEIPT  /  CHECK THE DOCTOR'S DESK"

func _collect_receipt() -> void:
	if receipt_collected:
		return
	receipt_collected = true
	QuestManager.complete_objective("Q04_TRUTH_EVIDENCE","inspect_cross_desk")
	GameState.add_evidence("cross_explosives_purchase_receipt","Explosives purchase receipt","A purchase receipt for the explosives used in the apartment fire, issued in Alex Mercer's name two days before the incident.")
	QuestManager.complete_objective("Q04_TRUTH_EVIDENCE","collect_explosives_purchase_receipt")
	GameState.set_value("Chapter04Complete",true)
	status.text = "CHAPTER 04 COMPLETE  /  THE RECEIPT BEARS ALEX'S NAME"
	prompt.text = "EVIDENCE ADDED TO CASE FILE"

func _on_health_changed(current: float, maximum: float) -> void:
	if status and not player.is_defeated:
		status.text = "ALEX  %d/%d  /  MARCUS %d/3" % [roundi(current),roundi(maximum),maxi(0,boss_hp)]

func _on_player_defeated() -> void:
	status.text = "ALEX DOWN  /  PRESS R TO RETRY"

func _unhandled_input(event: InputEvent) -> void:
	if player != null and player.is_defeated and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		player.reset_combat_state()
		boss_hp = 3
		boss_windup = 1.8
		boss_recovery = 0.0
		boss_defeated = false
		status.text = "MARCUS  /  WATCH HIS WIND-UP"
		return

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360),C.deep)
	draw_rect(Rect2(18,18,604,324),Color("#1C3144"))
	draw_rect(Rect2(32,42,576,276),Color("#0B131E"))
	for x in range(52,600,64):
		draw_rect(Rect2(x,54,8,246),C.shadow)
	draw_rect(Rect2(62,86,230,164),Color("#0B131E"))
	draw_rect(Rect2(76,98,202,140),C.shadow)
	draw_rect(Rect2(90,112,174,112),C.deep)
	draw_rect(Rect2(448,64,132,116),C.shadow)
	draw_rect(Rect2(458,74,112,96),C.deep)
	draw_rect(Rect2(478,90,72,64),C.mid)
	draw_rect(Rect2(494,100,40,44),C.shadow)
	draw_rect(Rect2(482,218,96,42),C.shadow)
	draw_rect(Rect2(492,226,76,26),C.deep)
	draw_string(ThemeDB.fallback_font,Vector2(462,58),"DR. CROSS",HORIZONTAL_ALIGNMENT_LEFT,-1,9,C.mid)
	# Marcus silhouette, with a visible telegraph pulse before each attack.
	draw_rect(Rect2(marcus_position.x-12,marcus_position.y-10,24,32),C.deep)
	draw_rect(Rect2(marcus_position.x-10,marcus_position.y-26,20,16),C.shadow)
	draw_rect(Rect2(marcus_position.x-9,marcus_position.y-24,18,5),C.deep)
	if not boss_defeated and boss_windup < 0.9:
		draw_arc(marcus_position,34,-1.2,1.2,14,Color("#94B0B7",0.35+0.5*(0.9-boss_windup)),2.0)
	if boss_flash > 0.0:
		draw_line(marcus_position+Vector2(-22,-8),marcus_position+Vector2(-48,18),C.light,3.0)
	if boss_defeated:
		draw_line(marcus_position+Vector2(-18,20),marcus_position+Vector2(18,20),C.mid,2.0)
	draw_rect(Rect2(18,18,604,324),Color("#4A707A",0.55),false,1.0)
