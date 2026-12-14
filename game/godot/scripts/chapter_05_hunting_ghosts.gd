extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 05 — canonical Zero Day sequence. IDs and objectives are sourced from dialogue_and_quests.json.

const C := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
const SITE_DATA := [
	{"quest":"Q05_POWER_STATION","name":"POWER STATION","enter":"enter_power_station","device":"PRIMARY DEVICE","entry":"ENTER POWER STATION"},
	{"quest":"Q05_COMMUNICATIONS_TOWER","name":"COMMUNICATIONS TOWER","enter":"climb_communications_tower","device":"PRIMARY DEVICE","entry":"CLIMB COMMUNICATIONS TOWER"},
	{"quest":"Q05_EXPLOSIVES_WAREHOUSE","name":"EXPLOSIVES WAREHOUSE","enter":"infiltrate_warehouse","device":"PRIMARY DEVICE","entry":"INFILTRATE WAREHOUSE"}
]
var player: PlayerController
var status: Label
var prompt: Label
var stage := 0:
	set(value):
		stage = value
		if is_node_ready():
			NeoVironWorld.sync_stage_ground(self, stage)
			queue_redraw()
var file_step := 0
var site_entered := false
var device_found := false
var dialogue_active := false
var file_positions := [Vector2(500, 178), Vector2(320, 104), Vector2(142, 210)]
var site_device_position := Vector2(510, 178)
var site_exit_position := Vector2(88, 286)
var chapter_exit_position := Vector2(548, 286)
var _flash := 0.0
var _file_props: Array[Node2D] = []
var _site_panel: Node2D

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 5
	GameState.set_value("CurrentChapter", 5)
	if entering_chapter:
		GameState.set_value("Insomnia", 90.0)
		GameState.set_value("Chapter05Complete", false)
	else:
		var saved_progress: Variant = GameState.puzzle_flags.get("CH05_PROGRESS", {})
		if saved_progress is Dictionary:
			stage = clampi(int(saved_progress.get("stage", 0)), 0, 5)
			file_step = clampi(int(saved_progress.get("file_step", 0)), 0, 3)
			site_entered = bool(saved_progress.get("site_entered", false))
			device_found = bool(saved_progress.get("device_found", false))
	QuestManager.start_quest("Q05_ZERO_DAY_FILES")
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
	status = _label(layer, Vector2(20, 12), "CHAPTER 05  /  HUNTING GHOSTS")
	prompt = _label(layer, Vector2(20, 326), "CURFEW IN EFFECT  /  FIND MAYA'S CASE FILES")
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	for i in range(file_positions.size()):
		_file_props.append(Art.stage_asset(self, "FileCabinet%d" % i, "Files", file_positions[i] + Vector2(0, 12), 33, Vector2(23, 10), [0]))
	_site_panel = Art.stage_asset(self, "SitePanel", "Panel", site_device_position + Vector2(0, 16), 36, Vector2(24, 10), [2, 3, 4])
	_update_prop_frames()
	NeoVironWorld.install_scene_edges(self)
	NeoVironWorld.sync_stage_ground(self, stage)
	queue_redraw()

func _label(layer: CanvasLayer, at: Vector2, value: String) -> Label:
	var label := Label.new()
	label.position = at
	label.text = value
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", C.light if at.y < 40 else C.mid)
	layer.add_child(label)
	return label

func _process(delta: float) -> void:
	_flash = maxf(0.0, _flash - delta)
	if dialogue_active:
		queue_redraw()
		return
	if stage == 0:
		_process_files()
	elif stage >= 2 and stage <= 4:
		_process_bomb_site()
	elif stage == 5:
		var near_exit := player.global_position.distance_to(chapter_exit_position) <= 36.0
		prompt.text = "E / A  —  RETURN TO THE BASEMENT" if near_exit else "ZERO DAY PRIMARY DEVICES DISARMED  /  FIND THE EXIT"
		if near_exit and Input.is_action_just_pressed("interact"):
			_save_chapter_progress()
			get_tree().change_scene_to_file("res://scenes/chapter_06_betrayal_pit.tscn")
	_update_prop_frames()
	_save_chapter_progress()
	queue_redraw()

func _update_prop_frames() -> void:
	for i in range(_file_props.size()):
		Art.stage_asset_frame(_file_props[i], i < file_step)
	Art.stage_asset_frame(_site_panel, device_found)

func _save_chapter_progress() -> void:
	GameState.puzzle_flags["CH05_PROGRESS"] = {
		"stage": stage,
		"file_step": file_step,
		"site_entered": site_entered,
		"device_found": device_found
	}

func _process_files() -> void:
	var labels := ["REVIEW DR. CROSS'S FILES","IDENTIFY THE FIVE TARGET TOWERS","OBTAIN THE BOMB-SITE MAP"]
	var near := player.global_position.distance_to(file_positions[file_step]) <= 34.0
	prompt.text = "E / A  —  " + labels[file_step] if near else "SEARCH THE SAFE ROUTE  /  REVIEW THE THREE FILE ENTRIES"
	if near and Input.is_action_just_pressed("interact"):
		var objectives := ["review_cross_files","identify_five_target_towers","obtain_bomb_site_map"]
		QuestManager.complete_objective("Q05_ZERO_DAY_FILES", objectives[file_step])
		file_step += 1
		_flash = 0.45
		if file_step >= objectives.size():
			status.text = "ZERO DAY  /  FIVE TOWERS THREATENED"
			stage = 1
			player.position = Vector2(82, 286)
			prompt.text = "METRO TUNNELS  /  FOLLOW THE SOUND"
		else:
			status.text = "CROSS FILES  /  %d OF 3 VERIFIED" % file_step

func _process_bomb_site() -> void:
	var index := stage - 2
	var site: Dictionary = SITE_DATA[index]
	if not site_entered:
		var near_entry := player.global_position.distance_to(site_exit_position) <= 36.0
		prompt.text = "E / A  —  " + str(site.entry) if near_entry else "SITE ACCESS  /  KEEP MOVING"
		if near_entry and Input.is_action_just_pressed("interact"):
			QuestManager.start_quest(str(site.quest))
			QuestManager.complete_objective(str(site.quest), str(site.enter))
			site_entered = true
			player.position = Vector2(84, 286)
			status.text = str(site.name) + "  /  ACCESS CONFIRMED"
		return
	var near_device := player.global_position.distance_to(site_device_position) <= 34.0
	if not device_found:
		prompt.text = "E / A  —  LOCATE " + str(site.device) if near_device else "SEARCH THE FACILITY  /  DEVICE SIGNAL NOT CONFIRMED"
		if near_device and Input.is_action_just_pressed("interact"):
			QuestManager.complete_objective(str(site.quest), "locate_primary_device")
			device_found = true
			status.text = str(site.name) + "  /  DEVICE LOCATED"
	else:
		prompt.text = "E / A  —  DISARM PRIMARY DEVICE" if near_device else "DEVICE LOCATED  /  APPROACH TO DISARM"
		if near_device and Input.is_action_just_pressed("interact"):
			QuestManager.complete_objective(str(site.quest), "disarm_primary_device")
			_flash = 0.7
			if stage < 4:
				stage += 1
				site_entered = false
				device_found = false
				player.position = Vector2(84, 286)
				status.text = "PRIMARY DEVICE DISARMED  /  NEXT SITE"
			else:
				stage = 5
				GameState.set_value("ZeroDayDisarmed", true)
				GameState.set_value("Chapter05Complete", true)
				status.text = "ZERO DAY  /  THREE PRIMARY DEVICES DISARMED"

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D06_KAI_METRO_HALLUCINATION" or stage != 1:
		return
	dialogue_active = false
	stage = 2
	status.text = "ZERO DAY  /  PRIMARY DEVICE SITES"
	player.position = Vector2(84, 286)
	prompt.text = "POWER STATION  /  FIND THE SERVICE ENTRANCE"

func _unhandled_input(event: InputEvent) -> void:
	if stage == 1 and not dialogue_active and event.is_action_pressed("interact"):
		var near_trigger := player != null and player.global_position.distance_to(Vector2(500, 178)) <= 40.0
		if near_trigger:
			dialogue_active = DialogueManager.start_dialogue("D06_KAI_METRO_HALLUCINATION")

func _draw() -> void:
	if not NeoVironWorld.has_stage_ground(self):
		draw_rect(Rect2(0,0,640,360), C.deep)
		draw_rect(Rect2(18,18,604,324), Color("#1C3144"))
		draw_rect(Rect2(32,42,576,276), Color("#0B131E"))
		NoirWorldTreatment.draw_iso_floor(self, Rect2(32, 218, 576, 100), C.shadow, C.deep)
	if stage == 0:
		_draw_curfew()
	elif stage == 1:
		_draw_metro()
	elif stage >= 2 and stage <= 4:
		_draw_site(stage - 2)
	else:
		_draw_complete()

func _draw_curfew() -> void:
	Art.room(self,5,94)
	for i in range(3):
		var pos: Vector2 = file_positions[i]
		Art.sign_at(self,pos+Vector2(0,-55),"FILE %02d" % (i+1) if i>=file_step else "READ")
	Art.person(self,Vector2(219,181),"Guard")
	Art.person(self,Vector2(409,252),"Vance",true)

func _draw_metro() -> void:
	Art.room(self,2,177)
	Art.person(self,Vector2(500,178),"Kai")
	Art.sign_at(self,Vector2(500,118),"ECHO")

func _draw_site(index: int) -> void:
	var names := ["POWER GRID", "SIGNAL ARRAY", "STORAGE BAY"]
	Art.room(self,[9,11,3][index],139)
	Art.prop(self,"stairs",88,285,87)
	draw_string(ThemeDB.fallback_font, Vector2(460,106), names[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, C.mid)
	if site_entered:
		if _flash > 0.0:
			draw_arc(site_device_position, 22, 0, TAU, 24, C.light, 1.0)
	else:
		Art.asset_prop(self, "Security", site_exit_position + Vector2(0, 12), 38)

func _draw_complete() -> void:
	Art.vista(self,5)
	draw_rect(Rect2(112,88,416,172), C.shadow)
	draw_rect(Rect2(124,100,392,148), C.deep)
	draw_string(ThemeDB.fallback_font, Vector2(170,152), "ZERO DAY / PRIMARY DEVICES SAFE", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, C.light)
	draw_string(ThemeDB.fallback_font, Vector2(206,184), "CHAPTER 05 COMPLETE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, C.mid)
	draw_rect(Rect2(chapter_exit_position.x-18,chapter_exit_position.y-26,36,42), C.mid)
	draw_rect(Rect2(chapter_exit_position.x-12,chapter_exit_position.y-20,24,30), C.deep)
