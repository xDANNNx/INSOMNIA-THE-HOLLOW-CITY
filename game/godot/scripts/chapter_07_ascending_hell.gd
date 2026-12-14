extends Node2D
## Chapter 07 — Ascending into Hell. Canonical CH07 objectives and D08 dialogue only.

const C := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
const FLOOR_STOPS: Array[int] = [10, 20, 30, 40]
var player: PlayerController
var status: Label
var prompt: Label
var stage := 0
var floor_index := 0
var dialogue_active := false
var current_floor := 0
var marker_positions := [Vector2(548, 278), Vector2(548, 220), Vector2(548, 162), Vector2(548, 104)]

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "ascending_hell")
	var entering_chapter := int(GameState.values.get("CurrentChapter", 1)) != 7
	GameState.set_value("CurrentChapter", 7)
	if entering_chapter:
		GameState.set_value("Insomnia", 95.0)
		GameState.puzzle_flags.erase("CH07_PROGRESS")
	else:
		var saved_progress: Variant = GameState.puzzle_flags.get("CH07_PROGRESS", {})
		if saved_progress is Dictionary:
			stage = clampi(int(saved_progress.get("stage", 0)), 0, 4)
			floor_index = clampi(int(saved_progress.get("floor_index", 0)), 0, FLOOR_STOPS.size())
			current_floor = clampi(int(saved_progress.get("current_floor", 0)), 0, 40)
	QuestManager.start_quest("Q07_TOWER_ASCENT")
	player = PlayerController.new()
	player.position = Vector2(76, 278)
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
	status = _make_label(layer, Vector2(20, 12), "CHAPTER 07  /  ASCENDING INTO HELL")
	prompt = _make_label(layer, Vector2(20, 326), "MAYA IS DRAWING THE POLICE AWAY  /  REACH THE TOWER")
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	if not entering_chapter and current_floor == 20:
		var vance_progress := QuestManager.get_quest_progress("Q07_VANCE_CONFRONTATION")
		var vance_objectives: Dictionary = vance_progress.get("objectives", {})
		if not bool(vance_objectives.get("confront_vance_floor_20", false)):
			dialogue_active = DialogueManager.start_dialogue("D08_VANCE_FLOOR_20")
	_save_chapter_progress()
	queue_redraw()

func _make_label(layer: CanvasLayer, at: Vector2, value: String) -> Label:
	var label := Label.new()
	label.position = at
	label.text = value
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", C.light if at.y < 40 else C.mid)
	layer.add_child(label)
	return label

func _process(_delta: float) -> void:
	if player.is_defeated:
		prompt.text = "ALEX DOWN  /  PRESS R TO RETRY"
		return
	if dialogue_active:
		return
	match stage:
		0:
			_process_lobby()
		1:
			_process_floor_ascent()
		3:
			_process_control_access()
		4:
			_process_final_access()
	_save_chapter_progress()

func _save_chapter_progress() -> void:
	GameState.puzzle_flags["CH07_PROGRESS"] = {
		"stage": stage,
		"floor_index": floor_index,
		"current_floor": current_floor
	}

func _process_lobby() -> void:
	var near := player.global_position.distance_to(Vector2(548, 278)) <= 38.0
	prompt.text = "E / A  —  ENTER OMNICORP TOWER" if near else "MAYA'S DIVERSION IS ACTIVE  /  ENTER THE LOBBY"
	if near and Input.is_action_just_pressed("interact"):
		QuestManager.complete_objective("Q07_TOWER_ASCENT", "coordinate_maya_diversion")
		QuestManager.complete_objective("Q07_TOWER_ASCENT", "enter_omnicorp_tower")
		stage = 1
		current_floor = 0
		status.text = "OMNICORP  /  SERVICE STAIRS"
		prompt.text = "CLIMB THE SERVICE STAIRS  /  FLOOR 10"

func _process_floor_ascent() -> void:
	var target: Vector2 = marker_positions[floor_index]
	var near := player.global_position.distance_to(target) <= 38.0
	var next_floor: int = FLOOR_STOPS[floor_index]
	prompt.text = "E / A  —  CLIMB TO FLOOR %02d" % next_floor if near else "SERVICE STAIRS  /  CURRENT FLOOR %02d" % current_floor
	if near and Input.is_action_just_pressed("interact"):
		current_floor = next_floor
		floor_index += 1
		if current_floor == 20:
			QuestManager.complete_objective("Q07_TOWER_ASCENT", "ascend_to_floor_20")
			QuestManager.start_quest("Q07_VANCE_CONFRONTATION")
			status.text = "FLOOR 20  /  DETECTIVE VANCE"
			dialogue_active = DialogueManager.start_dialogue("D08_VANCE_FLOOR_20")
			if not dialogue_active:
				prompt.text = "DIALOGUE DATA MISSING  /  CHECK CH07 CONTENT"
		elif current_floor == 40:
			QuestManager.complete_objective("Q07_TOWER_ASCENT", "reach_floor_40_access")
			stage = 3
			status.text = "FLOOR 40  /  CONTROL ROOM ACCESS"
			prompt.text = "THE CONTROL ROOM ACCESS IS AHEAD"
		else:
			status.text = "OMNICORP SERVICE STAIRS  /  FLOOR %02d" % current_floor
			prompt.text = "CLIMB TO FLOOR %02d" % FLOOR_STOPS[floor_index]

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D08_VANCE_FLOOR_20" or current_floor != 20:
		return
	dialogue_active = false
	QuestManager.complete_objective("Q07_VANCE_CONFRONTATION", "confront_vance_floor_20")
	QuestManager.complete_objective("Q07_VANCE_CONFRONTATION", "convince_vance_or_continue")
	QuestManager.complete_objective("Q07_VANCE_CONFRONTATION", "obtain_control_room_access")
	# The canonical tragic ending requires Vance not to be persuaded when Kai's influence dominates.
	if float(GameState.values.get("Influence_Kai", 0.0)) > 80.0:
		GameState.set_value("VancePersuaded", false)
	stage = 1
	status.text = "VANCE STANDS DOWN  /  TEN MINUTES"
	prompt.text = "CONTINUE UP THE SERVICE STAIRS  /  FLOOR 30"
	floor_index = 2
	_save_chapter_progress()

func _process_control_access() -> void:
	var near := player.global_position.distance_to(Vector2(548, 104)) <= 42.0
	prompt.text = "E / A  —  ENTER CONTROL ROOM ACCESS" if near else "FLOOR 40  /  REACH THE CONTROL ROOM ACCESS"
	if near and Input.is_action_just_pressed("interact"):
		GameState.set_value("Chapter07Complete", true)
		status.text = "CHAPTER 07 COMPLETE  /  CONTROL ROOM ACCESS"
		prompt.text = "THE FINAL CONFRONTATION AWAITS"
		stage = 4

func _process_final_access() -> void:
	var near := player.global_position.distance_to(Vector2(548, 104)) <= 46.0
	prompt.text = "E  —  ENTER THE FINAL CONTROL ROOM" if near else "THE FINAL CONTROL ROOM IS OPEN  /  APPROACH THE DOOR"
	if near and Input.is_action_just_pressed("interact"):
		get_tree().change_scene_to_file("res://scenes/chapter_08_mirror_fracture.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if player != null and player.is_defeated and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		player.reset_combat_state()
		player.position = Vector2(76, 278)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), C.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	draw_rect(Rect2(32, 42, 576, 276), Color("#0B131E"))
	if stage == 0:
		_draw_lobby()
	else:
		_draw_stairs()
	draw_rect(Rect2(18, 18, 604, 324), Color("#4A707A", 0.55), false, 1.0)

func _draw_lobby() -> void:
	draw_rect(Rect2(70, 70, 500, 220), Color("#0B131E"))
	for x in [120, 250, 390, 520]:
		draw_rect(Rect2(x, 82, 10, 190), C.shadow)
	draw_rect(Rect2(450, 220, 110, 72), C.shadow)
	draw_string(ThemeDB.fallback_font, Vector2(452, 210), "OMNICORP LOBBY", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, C.mid)
	draw_string(ThemeDB.fallback_font, Vector2(82, 104), "POLICE PERIMETER  /  MAYA DIVERSION", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, C.light)
	draw_circle(player.global_position, 4.0, C.light)

func _draw_stairs() -> void:
	draw_rect(Rect2(62, 58, 516, 242), Color("#0B131E"))
	for i in range(5):
		var y := 82 + i * 42
		draw_rect(Rect2(100, y, 420, 8), C.shadow)
		draw_line(Vector2(100, y + 8), Vector2(520, y + 8), C.mid, 1.0)
	draw_rect(Rect2(500, 68, 46, 220), C.deep)
	draw_string(ThemeDB.fallback_font, Vector2(510, 58), "SERVICE STAIRS", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, C.mid)
	for i in range(FLOOR_STOPS.size()):
		var p: Vector2 = marker_positions[i]
		var floor_no: int = FLOOR_STOPS[i]
		var active: bool = floor_no <= current_floor or (stage == 1 and i == floor_index)
		draw_rect(Rect2(p.x - 18, p.y - 14, 36, 28), C.mid if active else C.shadow)
		draw_string(ThemeDB.fallback_font, p + Vector2(-12, 4), str(floor_no), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, C.deep)
	if current_floor == 20:
		draw_rect(Rect2(210, 112, 220, 110), C.shadow)
		draw_rect(Rect2(220, 122, 200, 90), C.deep)
		draw_string(ThemeDB.fallback_font, Vector2(252, 170), "VANCE  /  FLOOR 20", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, C.light)
	if stage >= 3:
		draw_rect(Rect2(452, 74, 92, 58), C.mid)
		draw_string(ThemeDB.fallback_font, Vector2(460, 106), "CONTROL", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, C.deep)
	draw_circle(player.global_position, 4.0, C.light)
