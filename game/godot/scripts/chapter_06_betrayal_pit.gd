extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 06 — Betrayal in the Pit. Canonical CH06 objectives and dialogue.

const C := {"light": Color("#D8E2DC"), "mid": Color("#9DB4C0"), "shadow": Color("#5C6B73"), "deep": Color("#253237")}
var player: PlayerController
var status: Label
var prompt: Label
var stage := 0:
	set(value):
		stage = value
		if is_node_ready():
			NeoVironWorld.sync_stage_ground(self, stage)
			queue_redraw()
var enemies: Array[Dictionary] = []
var wave_number := 0
var attack_cooldown := 0.0
var marcus_hp := 3
var marcus_windup := 2.0
var marcus_recovery := 0.0
var block_window := 0.0
var dodge_window := 0.0
var case_taken := false
var dialogue_active := false
var exit_position := Vector2(548, 286)
var storage_position := Vector2(510, 118)
var map_case_position := Vector2(510, 178)
var arena_center := Vector2(320, 180)
var marcus_position := Vector2(500, 170)
var hit_flash := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 6
	GameState.set_value("CurrentChapter", 6)
	if entering_chapter:
		GameState.set_value("Insomnia", 92.0)
		GameState.set_value("Chapter06Complete", false)
		GameState.puzzle_flags.erase("CH06_PROGRESS")
	else:
		var saved_progress: Variant = GameState.puzzle_flags.get("CH06_PROGRESS", {})
		if saved_progress is Dictionary:
			stage = clampi(int(saved_progress.get("stage", 0)), 0, 9)
			wave_number = clampi(int(saved_progress.get("wave_number", 0)), 0, 2)
			marcus_hp = clampi(int(saved_progress.get("marcus_hp", 3)), 0, 3)
			marcus_windup = maxf(0.0, float(saved_progress.get("marcus_windup", 2.0)))
			marcus_recovery = maxf(0.0, float(saved_progress.get("marcus_recovery", 0.0)))
			case_taken = bool(saved_progress.get("case_taken", false))
			marcus_position = Vector2(float(saved_progress.get("marcus_x", 500.0)), float(saved_progress.get("marcus_y", 170.0)))
			var saved_enemies: Variant = saved_progress.get("enemies", [])
			if saved_enemies is Array:
				for saved_enemy in saved_enemies:
					if saved_enemy is Dictionary:
						enemies.append({
							"position": Vector2(float(saved_enemy.get("x", 0.0)), float(saved_enemy.get("y", 0.0))),
							"hp": clampi(int(saved_enemy.get("hp", 1)), 0, 2),
							"cooldown": maxf(0.0, float(saved_enemy.get("cooldown", 0.0)))
						})
	QuestManager.start_quest("Q06_GET_BOMB_MAP")
	QuestManager.complete_objective("Q06_GET_BOMB_MAP", "return_to_basement")
	player = PlayerIsometric.new()
	player.position = Vector2(84, 286)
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
	var layer := CanvasLayer.new()
	add_child(layer)
	status = _make_label(layer, Vector2(20, 12), "CHAPTER 06  /  BETRAYAL IN THE PIT")
	prompt = _make_label(layer, Vector2(20, 326), "RETURN TO THE PROJECT ASH BASEMENT")
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	for x in [105, 174, 272, 509]:
		Art.stage_asset(self, "StorageLocker%d" % x, "Locker", Vector2(x, 126), 27, Vector2(20, 10), [0, 1])
	for x in [83, 551]:
		Art.stage_asset(self, "ArenaLamp%d" % x, "StreetLamp", Vector2(x, 236), 40, Vector2(12, 6), [2, 3, 4, 5, 6, 7, 8, 9])
	NeoVironWorld.install_scene_edges(self)
	NeoVironWorld.sync_stage_ground(self, stage)
	queue_redraw()

func _make_label(layer: CanvasLayer, at: Vector2, value: String) -> Label:
	var label := Label.new()
	label.position = at
	label.text = value
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", C.light if at.y < 40 else C.mid)
	layer.add_child(label)
	return label

func _process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown-delta)
	if stage == 6:
		marcus_windup = maxf(0.0, marcus_windup-delta)
	marcus_recovery = maxf(0.0, marcus_recovery-delta)
	block_window = maxf(0.0, block_window-delta)
	dodge_window = maxf(0.0, dodge_window-delta)
	hit_flash = maxf(0.0, hit_flash-delta)
	if player.is_defeated:
		prompt.text = "ALEX DOWN  /  PRESS R TO RETRY"
		queue_redraw()
		return
	if dialogue_active:
		queue_redraw()
		return
	match stage:
		0:
			_process_basement_entry()
		1:
			_process_storage()
		2:
			_process_case_pickup()
		3:
			prompt.text = "THE HOLLOW CROWD WAITS  /  APPROACH THE PLATFORM"
		4, 5:
			_process_hollow_wave(delta)
		6:
			_process_marcus(delta)
		7:
			_process_case_recovery()
		8:
			_process_escape()
		9:
			_process_chapter_transition()
	_save_chapter_progress()
	queue_redraw()

func _save_chapter_progress() -> void:
	var saved_enemies: Array[Dictionary] = []
	for enemy in enemies:
		var enemy_position: Vector2 = enemy.get("position", Vector2.ZERO)
		saved_enemies.append({
			"x": enemy_position.x,
			"y": enemy_position.y,
			"hp": int(enemy.get("hp", 1)),
			"cooldown": float(enemy.get("cooldown", 0.0))
		})
	GameState.puzzle_flags["CH06_PROGRESS"] = {
		"stage": stage,
		"wave_number": wave_number,
		"enemies": saved_enemies,
		"marcus_hp": marcus_hp,
		"marcus_windup": marcus_windup,
		"marcus_recovery": marcus_recovery,
		"marcus_x": marcus_position.x,
		"marcus_y": marcus_position.y,
		"case_taken": case_taken
	}

func _process_basement_entry() -> void:
	var near := player.global_position.distance_to(storage_position) <= 38.0
	prompt.text = "E / A  —  REACH THE STORAGE ROOM" if near else "THE BASEMENT  /  FIND THE STORAGE ROOM"
	if near and Input.is_action_just_pressed("interact"):
		QuestManager.complete_objective("Q06_GET_BOMB_MAP", "reach_storage_room")
		stage = 1
		status.text = "PROJECT ASH  /  STORAGE ROOM"

func _process_storage() -> void:
	var near := player.global_position.distance_to(storage_position) <= 38.0
	prompt.text = "E / A  —  SEARCH THE STORAGE ROOM" if near else "THE STORAGE ROOM  /  CHECK THE SHELVES"
	if near and Input.is_action_just_pressed("interact"):
		QuestManager.complete_objective("Q06_GET_BOMB_MAP", "reach_storage_room")
		stage = 2
		player.position = Vector2(320, 286)
		status.text = "STORAGE ROOM REACHED  /  THE ARENA IS AHEAD"

func _process_case_pickup() -> void:
	var near := player.global_position.distance_to(arena_center) <= 52.0
	prompt.text = "E / A  —  ANNOUNCE THE OPERATION IS CANCELLED" if near else "THE MEMBERS ARE GATHERED  /  STEP ONTO THE PLATFORM"
	if near and Input.is_action_just_pressed("interact"):
		dialogue_active = DialogueManager.start_dialogue("D07_MARCUS_BETRAYAL")
		if not dialogue_active:
			prompt.text = "DIALOGUE DATA MISSING  /  CHECK CH06 CONTENT"

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D07_MARCUS_BETRAYAL" or stage != 2:
		return
	dialogue_active = false
	QuestManager.start_quest("Q06_SURVIVAL_ARENA")
	QuestManager.complete_objective("Q06_SURVIVAL_ARENA", "announce_operation_cancelled")
	stage = 4
	_start_wave(1)
	_save_chapter_progress()

func _start_wave(number: int) -> void:
	wave_number = number
	enemies.clear()
	var count := 3 if number == 1 else 4
	for i in range(count):
		var spawn := Vector2(104 + (i%2)*430, 90 + int(i/2)*170)
		enemies.append({"position":spawn, "hp":2, "cooldown":0.7+float(i)*0.22})
	status.text = "THE HOLLOWS  /  WAVE %d" % number

func _process_hollow_wave(delta: float) -> void:
	_update_enemies(delta)
	if Input.is_action_just_pressed("attack"):
		_attack_nearest_hollow()
	if enemies.is_empty():
		if stage == 4:
			QuestManager.complete_objective("Q06_SURVIVAL_ARENA", "survive_hollow_wave_1")
			stage = 5
			_start_wave(2)
		else:
			QuestManager.complete_objective("Q06_SURVIVAL_ARENA", "survive_hollow_wave_2")
			stage = 6
			marcus_hp = 3
			marcus_windup = 2.0
			status.text = "MARCUS STEPS INTO THE PIT  /  WATCH HIS WIND-UP"

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size()):
		var enemy: Dictionary = enemies[i]
		var pos: Vector2 = enemy["position"]
		var cooldown := maxf(0.0, float(enemy["cooldown"])-delta)
		if pos.distance_to(player.global_position) > 25.0:
			pos = pos.move_toward(player.global_position, 42.0*delta)
		elif cooldown <= 0.0:
			player.apply_damage(5.0, pos, 42.0)
			cooldown = 1.15
		enemy["position"] = pos
		enemy["cooldown"] = cooldown
		enemies[i] = enemy

func _attack_nearest_hollow() -> void:
	if attack_cooldown > 0.0:
		return
	var target_index := -1
	var best_distance := 58.0
	for i in range(enemies.size()):
		var distance: float = player.global_position.distance_to(enemies[i]["position"])
		if distance < best_distance:
			best_distance = distance
			target_index = i
	if target_index >= 0:
		attack_cooldown = 0.42
		var enemy: Dictionary = enemies[target_index]
		player.play_combat_pose("punch", 4.0 / 13.0, enemy["position"])
		enemy["hp"] = int(enemy["hp"])-1
		InsomniaAudio.variant("punch")
		if int(enemy["hp"]) <= 0:
			enemies.remove_at(target_index)
		else:
			enemies[target_index] = enemy

func _process_marcus(_delta: float) -> void:
	marcus_position = marcus_position.move_toward(player.global_position, 34.0*_delta)
	if Input.is_action_just_pressed("attack") and marcus_recovery <= 0.0 and player.global_position.distance_to(marcus_position) < 72.0:
		player.play_combat_pose("punch", 4.0 / 13.0, marcus_position)
		marcus_hp -= 1
		InsomniaAudio.variant("punch")
		marcus_recovery = 0.58
		hit_flash = 0.22
		status.text = "MARCUS  /  %d HITS REMAIN" % maxi(0, marcus_hp)
		if marcus_hp <= 0:
			QuestManager.complete_objective("Q06_SURVIVAL_ARENA", "defeat_marcus")
			stage = 7
			status.text = "MARCUS DEFEATED  /  RECOVER THE DETONATOR CODE CASE"
	if Input.is_action_just_pressed("block") and player.spend_stamina(7.0):
		player.play_combat_pose("guard", 0.82, marcus_position)
		block_window = 0.82
	if Input.is_action_just_pressed("dodge") and player.spend_stamina(18.0):
		player.play_combat_pose("dodge", 5.0 / 12.0, marcus_position)
		dodge_window = 0.72
	if marcus_windup <= 0.0 and stage == 6:
		marcus_windup = 2.4
		if player.global_position.distance_to(marcus_position) < 112.0:
			if dodge_window > 0.0:
				status.text = "MARCUS MISSES  /  COUNTER"
			elif block_window > 0.0:
				player.apply_damage(3.0, marcus_position, 24.0)
				status.text = "BLOCKED  /  REDUCED IMPACT"
			else:
				player.apply_damage(11.0, marcus_position, 82.0)
				status.text = "MARCUS STRIKES  /  BLOCK OR DODGE"

func _process_case_recovery() -> void:
	var near := player.global_position.distance_to(map_case_position) <= 38.0
	prompt.text = "E / A  —  TAKE THE BOMB MAP AND DETONATOR CODE CASE" if near else "THE CODE CASE IS IN THE PIT  /  RECOVER IT"
	if near and Input.is_action_just_pressed("interact"):
		QuestManager.complete_objective("Q06_GET_BOMB_MAP", "take_bomb_map_and_code_case")
		case_taken = true
		GameState.set_value("BombMapSecured", true)
		stage = 8
		status.text = "BOMB MAP AND CODE CASE RECOVERED  /  FIND THE EXIT"

func _process_escape() -> void:
	var near := player.global_position.distance_to(exit_position) <= 38.0
	prompt.text = "E / A  —  ESCAPE THE BASEMENT" if near else "THE CODE CASE IS SECURED  /  REACH THE EXIT"
	if near and Input.is_action_just_pressed("interact"):
		QuestManager.complete_objective("Q06_SURVIVAL_ARENA", "escape_with_code_case")
		GameState.set_value("Chapter06Complete", true)
		status.text = "CHAPTER 06 COMPLETE  /  THE BASEMENT ESCAPED"
		stage = 9
		prompt.text = "E / A  —  CONTINUE TO OMNICORP TOWER"

func _unhandled_input(event: InputEvent) -> void:
	if player != null and player.is_defeated and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		player.reset_combat_state()
		if stage == 4 or stage == 5:
			_start_wave(1 if stage == 4 else 2)
		elif stage == 6:
			marcus_hp = 3
			marcus_windup = 2.0
			marcus_position = Vector2(500,170)

func _draw() -> void:
	if not NeoVironWorld.has_stage_ground(self):
		draw_rect(Rect2(0,0,640,360), C.deep)
		draw_rect(Rect2(18,18,604,324), Color("#5C6B73"))
		draw_rect(Rect2(32,42,576,276), Color("#253237"))
		NoirWorldTreatment.draw_iso_floor(self, Rect2(32, 218, 576, 100), C.shadow, C.deep)
	if stage <= 1:
		_draw_storage()
	elif stage == 2 or stage == 3:
		_draw_arena_crowd()
	elif stage == 4 or stage == 5:
		_draw_arena()
	elif stage == 6:
		_draw_arena()
		_draw_marcus()
	elif stage >= 7:
		_draw_escape()

func _draw_storage() -> void:
	Art.room(self,3,103)
	Art.sign_at(self,Vector2(510,75),"STORAGE")
	Art.prop(self,"desk",510,190,105)
	if stage == 1:
		Art.asset_prop(self, "Case", map_case_position + Vector2(0, 12), 42)

func _draw_arena_crowd() -> void:
	_draw_arena()
	for i in range(7):
		var p := Vector2(92+i*74, 86+(i%2)*16)
		Art.person(self,p,"HollowLong" if i%3==0 else "Hollow",i%2==1)
	Art.person(self,arena_center+Vector2(0,-18),"Marcus",true)
	Art.sign_at(self,arena_center+Vector2(0,-75),"PROJECT ASH")

func _draw_arena() -> void:
	Art.room(self,8,77)
	draw_set_transform(arena_center,0,Vector2(1,0.5))
	draw_arc(Vector2.ZERO,139,0,TAU,64,C.mid,2)
	draw_arc(Vector2.ZERO,145,0,TAU,64,C.shadow,2)
	draw_set_transform(Vector2.ZERO)
	for enemy in enemies:
		var pos: Vector2 = enemy["position"]
		Art.person(self,pos,"Guard",pos.x > player.position.x)

func _draw_marcus() -> void:
	Art.person(self,marcus_position,"Marcus",true)
	if marcus_windup < 0.6:
		draw_arc(marcus_position,30,0,TAU,18,C.light,2.0)

func _draw_escape() -> void:
	_draw_arena()
	if stage == 7:
		Art.asset_prop(self, "Case", map_case_position + Vector2(0, 12), 42)
		draw_string(ThemeDB.fallback_font, Vector2(454,146), "CODE CASE", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, C.light)
	else:
		Art.asset_prop(self, "Security", exit_position + Vector2(0, 12), 42)
		draw_string(ThemeDB.fallback_font, Vector2(420,248), "EXIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, C.light)

func _process_chapter_transition() -> void:
	var near := player.global_position.distance_to(exit_position) <= 42.0
	prompt.text = "E / A  —  CONTINUE TO OMNICORP TOWER" if near else "THE TOWER IS WAITING  /  RETURN TO THE EXIT"
	if near and Input.is_action_just_pressed("interact"):
		get_tree().change_scene_to_file("res://scenes/chapter_07_ascending_hell.tscn")
