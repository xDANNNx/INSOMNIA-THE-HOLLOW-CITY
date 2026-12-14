extends Node2D
const Art = preload("res://scripts/noir_art.gd")
const Endings = preload("res://scripts/ending_rules.gd")
## Chapter 08 — The Mirror Fracture.
## Canonical D09 dialogue, CH08_PZ01 perception puzzle, and three Story Bible endings.

const C := {"light": Color("#D8E2DC"), "mid": Color("#9DB4C0"), "shadow": Color("#5C6B73"), "deep": Color("#253237")}
const PUZZLE_KEYS := ["CH08_CAMERA_REVEAL", "CH08_AUDIO_REVEAL", "CH08_MIRROR_REVEAL", "CH08_EVIDENCE_REVIEW"]
const PUZZLE_LABELS := ["CAMERA FEEDS  /  ALEX IS ALONE", "AUDIO CHANNELS  /  NO SECOND POSITION", "MIRROR WALL  /  ONE FIGURE", "MEMORY RECORDS  /  REVIEW EVIDENCE"]
const PUZZLE_POSITIONS := [Vector2(130, 183), Vector2(320, 183), Vector2(510, 183), Vector2(320, 248)]

var player: PlayerController
var status: Label
var prompt: Label
var stage := 0:
	set(value):
		stage = value
		if is_node_ready():
			NeoVironWorld.sync_stage_ground(self, stage)
			queue_redraw()
var countdown_seconds := 299.0
var countdown_running := false
var kai_body := Node2D.new()
var pursuit := NavigationAgent2D.new()
var kai_position := Vector2(486, 178)
var kai_health := 5
var kai_windup := 0.8
var kai_attack_cooldown := 0.0
var player_attack_cooldown := 0.0
var block_window := 0.0
var dodge_window := 0.0
var cutscene_timer := 0.0
var dialogue_active := false
var puzzle_progress := 0
var ending_id := "undecided"
var flash_alpha := 0.0

func _ready() -> void:
	# The raised surveillance gallery is behind the playable floor.
	var region := NavigationRegion2D.new()
	var nav := NavigationPolygon.new()
	nav.vertices = PackedVector2Array([Vector2(36,130),Vector2(604,130),Vector2(604,312),Vector2(36,312)])
	nav.add_polygon(PackedInt32Array([0,1,2,3]))
	region.navigation_polygon = nav
	add_child(region)
	add_child(kai_body)
	kai_body.add_child(pursuit)
	pursuit.path_desired_distance = 3
	pursuit.target_desired_distance = 23
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 8
	GameState.set_value("CurrentChapter", 8)
	if entering_chapter:
		GameState.set_value("Insomnia", 99.0)
		GameState.puzzle_flags.erase("CH08_PROGRESS")
	else:
		var saved_progress: Variant = GameState.puzzle_flags.get("CH08_PROGRESS", {})
		if saved_progress is Dictionary:
			stage = clampi(int(saved_progress.get("stage", 0)), 0, 6)
			countdown_seconds = clampf(float(saved_progress.get("countdown_seconds", 299.0)), 0.0, 299.0)
			countdown_running = bool(saved_progress.get("countdown_running", false))
			kai_position = Vector2(float(saved_progress.get("kai_x", 486.0)), float(saved_progress.get("kai_y", 178.0)))
			kai_health = clampi(int(saved_progress.get("kai_health", 5)), 0, 5)
			kai_windup = maxf(0.0, float(saved_progress.get("kai_windup", 0.8)))
			kai_attack_cooldown = maxf(0.0, float(saved_progress.get("kai_attack_cooldown", 0.0)))
			player_attack_cooldown = maxf(0.0, float(saved_progress.get("player_attack_cooldown", 0.0)))
			cutscene_timer = maxf(0.0, float(saved_progress.get("cutscene_timer", 0.0)))
			ending_id = str(saved_progress.get("ending_id", "undecided"))
	for key in PUZZLE_KEYS:
		if bool(GameState.puzzle_flags.get(key, false)):
			puzzle_progress += 1
		else:
			break
	QuestManager.start_quest("Q08_FINAL_CONFRONTATION")
	player = PlayerIsometric.new()
	player.position = Vector2(82, 278)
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
	status = _make_label(layer, Vector2(20, 12), "CHAPTER 08  /  THE MIRROR FRACTURE")
	prompt = _make_label(layer, Vector2(20, 326), "ENTER THE CONTROL ROOM  /  E")
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	NeoVironWorld.install_scene_edges(self)
	NeoVironWorld.sync_stage_ground(self, stage)
	_restore_stage_presentation()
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
	if stage in [0,2,4]:
		var top := 195 if stage == 0 else 171 if stage == 2 else 145
		player.position = player.position.clamp(Vector2(24,top),Vector2(616,313))
	var cinematic := stage in [3,5,6]
	player.visible = not cinematic
	status.visible = stage != 5
	prompt.visible = stage != 5
	VitalsHUD.visible = not cinematic
	player.set_physics_process(not cinematic)
	if cinematic:
		player.velocity = Vector2.ZERO
	# Resolve a valid final input while the displayed timer is still live.
	if stage == 4 and countdown_running and _try_ending_input():
		return
	if stage >= 1 and stage <= 4 and countdown_running:
		countdown_seconds = maxf(0.0, countdown_seconds - delta)
		if countdown_seconds <= 0.0:
			_on_deadline()
			_save_chapter_progress()
			queue_redraw()
			return
	if player.is_defeated and stage == 1:
		prompt.text = "ALEX DOWN  /  PRESS R TO RETRY THE FINAL FIGHT"
		_save_chapter_progress()
		queue_redraw()
		return
	match stage:
		0:
			_process_control_room_entry()
		1:
			_process_kai_boss(delta)
		2:
			_process_memory_wall()
		3:
			_process_self_wound_cutscene(delta)
		4:
			_process_ending_decision()
	_save_chapter_progress()
	queue_redraw()

func _save_chapter_progress() -> void:
	GameState.puzzle_flags["CH08_PROGRESS"] = {
		"stage": stage,
		"countdown_seconds": countdown_seconds,
		"countdown_running": countdown_running,
		"kai_x": kai_position.x,
		"kai_y": kai_position.y,
		"kai_health": kai_health,
		"kai_windup": kai_windup,
		"kai_attack_cooldown": kai_attack_cooldown,
		"player_attack_cooldown": player_attack_cooldown,
		"cutscene_timer": cutscene_timer,
		"ending_id": ending_id
	}

func _process_control_room_entry() -> void:
	var near := player.global_position.distance_to(Vector2(548, 278)) <= 42.0
	prompt.text = "E  —  ENTER THE CONTROL ROOM" if near else "OMNICORP CONTROL ROOM  /  FIND THE MAIN CONSOLE"
	if near and Input.is_action_just_pressed("interact"):
		QuestManager.complete_objective("Q08_FINAL_CONFRONTATION", "enter_control_room")
		QuestManager.complete_objective("Q08_FINAL_CONFRONTATION", "start_countdown_at_04_59")
		countdown_seconds = 299.0
		countdown_running = true
		GameState.add_evidence("CH08_CCTV_MASTER_RECORD", "CCTV master record", "Mandatory control-room footage for the final memory reconstruction.")
		kai_position = Vector2(486, 178)
		stage = 1
		status.text = "ZERO DAY  /  04:59  /  KAI IS WAITING"
		prompt.text = "DEFEAT KAI  /  J ATTACK · K BLOCK · L DODGE"

func _process_kai_boss(delta: float) -> void:
	player_attack_cooldown = maxf(0.0, player_attack_cooldown - delta)
	kai_attack_cooldown = maxf(0.0, kai_attack_cooldown - delta)
	block_window = maxf(0.0, block_window - delta)
	dodge_window = maxf(0.0, dodge_window - delta)
	player.position = player.position.clamp(Vector2(36,130),Vector2(604,312))
	kai_body.position = kai_position
	if NavigationServer2D.map_get_iteration_id(pursuit.get_navigation_map()) > 0:
		if pursuit.target_position.distance_to(player.position)>6:
			pursuit.target_position = player.position
		var next := pursuit.get_next_path_position()
		if kai_position.distance_to(player.position)>25:
			kai_position = kai_position.move_toward(next,118.0*delta)
	if Input.is_action_just_pressed("attack") and player_attack_cooldown <= 0.0:
		if player.global_position.distance_to(kai_position) <= 62.0:
			player.play_combat_pose("punch", 4.0 / 13.0, kai_position)
			kai_health -= 1
			InsomniaAudio.variant("punch")
			player_attack_cooldown = 0.48
			status.text = "KAI  /  %d MIRRORED MOVES REMAIN" % maxi(0, kai_health)
	if Input.is_action_just_pressed("block") and player.spend_stamina(7.0):
		player.play_combat_pose("guard", 0.78, kai_position)
		block_window = 0.78
	if Input.is_action_just_pressed("dodge") and player.spend_stamina(18.0):
		player.play_combat_pose("dodge", 5.0 / 12.0, kai_position)
		dodge_window = 0.72
	if kai_attack_cooldown <= 0.0:
		kai_windup -= delta
		if kai_windup <= 0.0:
			if kai_position.distance_to(player.global_position) <= 92.0:
				if dodge_window > 0.0:
					status.text = "KAI MISSES  /  HIS MOVEMENT MIRRORS YOURS"
				elif block_window > 0.0:
					player.apply_damage(3.0, kai_position, 24.0)
					status.text = "MIRRORED STRIKE BLOCKED"
				else:
					player.apply_damage(11.0, kai_position, 76.0)
					status.text = "KAI'S MIRRORED STRIKE  /  BLOCK OR DODGE"
			kai_attack_cooldown = 0.72
			kai_windup = 1.0
	if kai_health <= 0:
		QuestManager.complete_objective("Q08_FINAL_CONFRONTATION", "defeat_kai_boss_phase")
		stage = 2
		status.text = "THE ROOM IS EMPTY  /  REVIEW THE FOUR MEMORY SOURCES"
		prompt.text = "THE CCTV WALL SHOWS ONLY ALEX"

func _process_memory_wall() -> void:
	var nearest := -1
	var best_distance := 38.0
	for i in range(PUZZLE_POSITIONS.size()):
		var distance := player.global_position.distance_to(PUZZLE_POSITIONS[i])
		if distance < best_distance:
			best_distance = distance
			nearest = i
	if nearest >= 0:
		var complete := bool(GameState.puzzle_flags.get(PUZZLE_KEYS[nearest], false))
		prompt.text = "REVIEWED  /  " + PUZZLE_LABELS[nearest] if complete else "E   /   " + str(["CCTV","AUDIO","MIRROR","RECORDS"][nearest])
		if not complete and Input.is_action_just_pressed("interact"):
			if nearest == puzzle_progress:
				GameState.puzzle_flags[PUZZLE_KEYS[nearest]] = true
				puzzle_progress += 1
				status.text = "MEMORY SOURCE %d / 4 RECONSTRUCTED" % puzzle_progress
			else:
				status.text = "MEMORY CHAIN  /  FOLLOW THE EVIDENCE SEQUENCE"
	else:
		prompt.text = "REVIEW CAMERA, AUDIO, MIRROR AND MEMORY RECORDS"
	var all_reviewed := true
	for key in PUZZLE_KEYS:
		if not bool(GameState.puzzle_flags.get(key, false)):
			all_reviewed = false
			break
	if all_reviewed and not dialogue_active:
		QuestManager.complete_objective("Q08_FINAL_CONFRONTATION", "activate_cctv_reveal")
		dialogue_active = DialogueManager.start_dialogue("D09_KAI_FINAL_TRUTH")
		if not dialogue_active:
			prompt.text = "FINAL DIALOGUE DATA MISSING"

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D09_KAI_FINAL_TRUTH" or stage != 2:
		return
	dialogue_active = false
	QuestManager.complete_objective("Q08_FINAL_CONFRONTATION", "survive_final_identity_dialogue")
	stage = 3
	cutscene_timer = 1.8
	flash_alpha = 0.0
	status.text = "THE MIRROR FRACTURES  /  KAI HAS NO SECOND SHADOW"
	prompt.text = "ALEX RECLAIMS CONTROL"
	_save_chapter_progress()

func _process_self_wound_cutscene(delta: float) -> void:
	cutscene_timer = maxf(0.0, cutscene_timer - delta)
	flash_alpha = clampf(1.0 - cutscene_timer / 1.8, 0.0, 1.0)
	if cutscene_timer > 0.0:
		return
	QuestManager.complete_objective("Q08_FINAL_CONFRONTATION", "trigger_self_wound_cutscene")
	QuestManager.complete_objective("Q08_FINAL_CONFRONTATION", "watch_kai_disappear")
	GameState.set_value("Insomnia", 0.0)
	QuestManager.start_quest("Q08_STOP_ZERO_DAY")
	QuestManager.complete_objective("Q08_STOP_ZERO_DAY", "reach_control_console")
	QuestManager.complete_objective("Q08_STOP_ZERO_DAY", "evaluate_ending_conditions")
	stage = 4
	status.text = "KAI IS GONE  /  THE LAST DECISION IS YOURS"
	prompt.text = _ending_prompt()

func reserves_case_file_action() -> bool:
	return stage == 4 and countdown_running and countdown_seconds > 0.0 and bool(_ending_flags()["secret"])

func _try_ending_input() -> bool:
	var result: String = Endings.choose(_ending_flags(), countdown_seconds, Input.is_action_just_pressed("case_file"), Input.is_action_just_pressed("interact"))
	if result.is_empty():
		return false
	_finish_ending(result)
	return true

func _process_ending_decision() -> void:
	if countdown_running and _try_ending_input():
		return
	prompt.text = _ending_prompt()

func _ending_prompt() -> String:
	var flags := _ending_flags()
	var choices: Array[String] = []
	if bool(flags["awakening"]):
		choices.append("E   /   SHUTDOWN WINDOW   00:02")
	if bool(flags["secret"]):
		choices.append("I   /   ARCHIVE OVERRIDE")
	if bool(flags["tragic"]):
		choices.append("LET THE TIMER RUN")
	if choices.is_empty():
		return "THE CONSOLE REJECTS THE FILE"
	return "   ".join(PackedStringArray(choices))

func _ending_flags() -> Dictionary:
	var clues := int(GameState.values.get("Clues_Collected", 0))
	var trust := float(GameState.values.get("Trust_Maya", 0.0))
	var influence := float(GameState.values.get("Influence_Kai", 0.0))
	var alerts := int(GameState.values.get("Alerts", 0))
	var flags: Dictionary = Endings.evaluate(clues, trust, influence, alerts, bool(GameState.values.get("VancePersuaded", false)), _all_stealth_quests_complete())
	var secret := bool(flags["secret"])
	if bool(GameState.values.get("SecretStealthRunComplete", false)) != secret:
		GameState.set_value("SecretStealthRunComplete", secret)
	return flags

func _all_stealth_quests_complete() -> bool:
	for chapter in ContentDatabase.dialogue_and_quests.get("chapters", []):
		for quest in chapter.get("quests", []):
			var quest_type := str(quest.get("type", "")).to_lower()
			if quest_type.contains("stealth") and not GameState.completed_quests.has(str(quest.get("id", ""))):
				return false
	return true

func _on_deadline() -> void:
	countdown_running = false
	var flags := _ending_flags()
	if Endings.deadline(flags) == "city_of_ash":
		_finish_ending("city_of_ash")
	else:
		stage = 6
		_restore_stage_presentation()

func _finish_ending(result: String) -> void:
	ending_id = result
	countdown_running = false
	GameState.set_value("EndingId", result)
	GameState.set_value("Chapter08Complete", true)
	GameState.puzzle_flags["ending_id"] = result
	if result == "city_of_ash":
		GameState.set_value("CountdownStopped", false)
		GameState.set_value("ZeroDayDisarmed", false)
		QuestManager.fail_quest("Q08_STOP_ZERO_DAY")
		status.text = "CITY OF ASH  /  ZERO DAY"
	else:
		QuestManager.complete_objective("Q08_STOP_ZERO_DAY", "enter_shutdown_code_before_deadline")
		GameState.set_value("CountdownStopped", true)
		GameState.set_value("ZeroDayDisarmed", true)
		status.text = "ZERO DAY DISARMED"
	stage = 5
	_restore_stage_presentation()
	_save_chapter_progress()

func _restore_stage_presentation() -> void:
	if stage == 4:
		status.text = "KAI IS GONE  /  THE LAST DECISION IS YOURS"
		prompt.text = _ending_prompt()
	elif stage == 5:
		countdown_running = false
		status.text = "CITY OF ASH  /  ZERO DAY" if ending_id == "city_of_ash" else "ZERO DAY DISARMED"
		prompt.text = "ENDING  /  " + ending_id.to_upper()
		player.velocity = Vector2.ZERO
		player.set_physics_process(false)
		player.set_process(false)
	elif stage == 6:
		countdown_running = false
		status.text = "ZERO DAY DEADLINE PASSED"
		prompt.text = "NO CANONICAL ENDING CONDITION WAS MET  /  RELOAD A SAVE"
		player.velocity = Vector2.ZERO
		player.set_physics_process(false)
		player.set_process(false)

func _unhandled_input(event: InputEvent) -> void:
	if stage in [5,6] and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file("res://scenes/title_menu.tscn")
		return
	if player != null and player.is_defeated and stage == 1 and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		player.reset_combat_state()
		kai_health = 5
		kai_position = Vector2(486, 178)
		kai_windup = 0.8
		kai_attack_cooldown = 0.0

func _format_countdown() -> String:
	var seconds_left := maxi(0, int(ceil(countdown_seconds)))
	return "%02d:%02d" % [int(seconds_left / 60), seconds_left % 60]

func _draw() -> void:
	if not NeoVironWorld.has_stage_ground(self):
		draw_rect(Rect2(0, 0, 640, 360), C.deep)
		draw_rect(Rect2(18, 18, 604, 324), Color("#5C6B73"))
		draw_rect(Rect2(32, 42, 576, 276), Color("#253237"))
		NoirWorldTreatment.draw_iso_floor(self, Rect2(32, 218, 576, 100), C.shadow, C.deep)
	match stage:
		0:
			_draw_control_room()
		1:
			_draw_boss_room()
		2:
			_draw_memory_wall()
		3:
			_draw_mirror_cutscene()
		4, 5, 6:
			_draw_final_console()
	if stage >= 1 and stage <= 4:
		draw_string(ThemeDB.fallback_font, Vector2(500, 34), _format_countdown(), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C.light)
	if stage == 5:
		_draw_ending_card()
		Art.sign_at(self,Vector2(320,336),"E   /   RETURN TO TITLE")
	if stage == 6:
		draw_string(ThemeDB.fallback_font, Vector2(120, 190), "E   /   RETURN TO TITLE", HORIZONTAL_ALIGNMENT_LEFT, 410, 10, C.mid)
	if flash_alpha > 0.0 and stage == 3:
		draw_line(Vector2(270, 92), Vector2(342, 184), C.light, 2.0, false)
		draw_line(Vector2(342, 184), Vector2(302, 256), C.light, 1.0, false)

func _draw_control_room() -> void:
	Art.room(self,12,182)
	Art.prop(self,"desk",548,272,139)
	Art.asset_prop(self, "Computer", Vector2(548, 223), 44)
	Art.sign_at(self,Vector2(548,181),"ZERO DAY  /  CONTROL")

func _draw_boss_room() -> void:
	Art.room(self,12,110)
	Art.person(self,kai_position,"Kai",kai_position.x>player.position.x)
	if kai_windup < 0.35:
		draw_arc(kai_position, 34.0, 0.0, TAU, 18, C.light, 2.0)
	draw_rect(Rect2(42, 48, 112, 7), C.deep)
	draw_rect(Rect2(42, 48, 112.0 * float(kai_health) / 5.0, 7), C.mid)
	draw_rect(Rect2(42, 48, 112, 7), C.light, false, 1.0)

func _draw_memory_wall() -> void:
	Art.room(self,10,160)
	for i in range(PUZZLE_POSITIONS.size()):
		var p: Vector2 = PUZZLE_POSITIONS[i]
		var done := bool(GameState.puzzle_flags.get(PUZZLE_KEYS[i], false))
		if i == 2:
			draw_texture_rect(NeoVironWorld.texture("res://neo_viron/props/TV1.png"),Rect2(p.x-42,p.y-75,84,76),false)
			var portrait := NeoVironWorld.texture("res://insomnia_ui/portraits/Alex.png")
			draw_texture_rect(portrait,Rect2(p.x-14,p.y-35,25,25),false)
		else:
			Art.asset_prop(self,"Dossier" if i==3 else "Computer",p,51,done)
		if player.position.distance_to(p) < 38:
			Art.sign_at(self,p-Vector2(0,68),"REVIEWED" if done else "E")

func _draw_mirror_cutscene() -> void:
	draw_rect(Rect2(100, 64, 440, 230), C.shadow)
	draw_rect(Rect2(110, 74, 420, 210), C.deep)
	draw_rect(Rect2(308, 82, 4, 190), C.mid)
	Art.person(self,Vector2(271,145),"Alex")
	Art.person(self,Vector2(345,145),"Kai" if cutscene_timer>0.8 else "Alex",true)
	draw_string(ThemeDB.fallback_font, Vector2(188, 168), "ONE BODY  /  ONE SHADOW", HORIZONTAL_ALIGNMENT_LEFT, 270, 12, C.light)
	draw_string(ThemeDB.fallback_font, Vector2(172, 194), "ALEX SURVIVES  /  KAI FADES", HORIZONTAL_ALIGNMENT_LEFT, 300, 9, C.mid)
	draw_circle(Vector2(320, 214), 8, C.mid)

func _draw_final_console() -> void:
	Art.room(self,12,132)
	draw_rect(Rect2(192, 92, 256, 142), C.shadow)
	draw_rect(Rect2(204, 104, 232, 118), C.deep)
	Art.asset_prop(self, "Panel", Vector2(410, 213), 30, stage >= 5)
	draw_string(ThemeDB.fallback_font, Vector2(226, 146), "ZERO DAY  /  CONTROL", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, C.light)
	draw_string(ThemeDB.fallback_font, Vector2(226, 174), "EVIDENCE %02d  /  TRUST %02d" % [int(GameState.values.get("Clues_Collected", 0)), roundi(float(GameState.values.get("Trust_Maya", 0.0)))], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, C.mid)

func _draw_ending_card() -> void:
	var view: int = {"awakening":7,"city_of_ash":6,"new_phantom":2}.get(ending_id,12)
	Art.vista(self,view)
	draw_rect(Rect2(69,62,500,134),Color(C.deep,0.94))
	draw_rect(Rect2(69,62,3,134),C.light)
	if ending_id == "awakening":
		Art.person(self,Vector2(289,274),"Maya")
		Art.person(self,Vector2(359,276),"Vance",true)
	elif ending_id == "new_phantom":
		Art.person(self,Vector2(330,283),"HollowLong")
	else:
		Art.person(self,Vector2(401,283),"Kai",true)
	match ending_id:
		"awakening":
			draw_string(ThemeDB.fallback_font, Vector2(92, 92), "THE AWAKENING", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, C.light)
			draw_string(ThemeDB.fallback_font, Vector2(92, 132), "MAYA AND VANCE ARRIVE. ALEX SURRENDERS.", HORIZONTAL_ALIGNMENT_LEFT, 450, 10, C.mid)
			draw_string(ThemeDB.fallback_font, Vector2(92, 156), "HOSPITAL  /  SUNRISE  /  A REAL NIGHT OF SLEEP", HORIZONTAL_ALIGNMENT_LEFT, 450, 10, C.light)
		"city_of_ash":
			draw_string(ThemeDB.fallback_font, Vector2(92, 92), "CITY OF ASH", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, C.light)
			draw_string(ThemeDB.fallback_font, Vector2(92, 132), "VANCE ENTERS  /  KAI'S SMILE  /  FIVE TOWERS FALL", HORIZONTAL_ALIGNMENT_LEFT, 450, 10, C.mid)
			draw_string(ThemeDB.fallback_font, Vector2(92, 164), "القاعدة الأولى: لا تتحدث عن القبو", HORIZONTAL_ALIGNMENT_LEFT, 450, 12, C.light)
		"new_phantom":
			draw_string(ThemeDB.fallback_font, Vector2(92, 92), "THE NEW PHANTOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, C.light)
			draw_string(ThemeDB.fallback_font, Vector2(92, 132), "BOMBS DISARMED  /  EMERGENCY EXIT  /  SIX MONTHS LATER", HORIZONTAL_ALIGNMENT_LEFT, 450, 10, C.mid)
			draw_string(ThemeDB.fallback_font, Vector2(92, 150), "ANOTHER CITY  /  TRAIN STATION", HORIZONTAL_ALIGNMENT_LEFT, 450, 9, C.mid)
			draw_string(ThemeDB.fallback_font, Vector2(92, 180), "هل تعلم لماذا لا تستطيع النوم؟", HORIZONTAL_ALIGNMENT_LEFT, 450, 12, C.light)
