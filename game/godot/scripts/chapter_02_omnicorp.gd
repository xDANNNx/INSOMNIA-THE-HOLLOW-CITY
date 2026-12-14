extends Node2D
## Chapter 02 — daytime OmniCorp archive infiltration. All objectives use the canonical quest graph.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}

var player: PlayerController
var guard: GuardAI
var alarm: SecurityAlarm
var cameras: Array[SecurityCamera] = []
var interactables: Array[Interactable] = []
var status_label: Label
var status_timer := 0.0
var ambient_time := 0.0
var archive_entered := false
var management_reached := false
var documents_taken := false
var mission_compromised := false
var mission_finished := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "office")
	GameState.set_value("CurrentChapter", 2)
	QuestManager.start_quest("Q02_OMNICORP_DOCUMENTS")
	_build_geometry()
	_build_player()
	_build_security()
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

func _build_geometry() -> void:
	for rect in [Rect2(0,0,640,18), Rect2(0,342,640,18), Rect2(0,0,18,360), Rect2(622,0,18,360)]:
		_add_wall(rect)
	# Glass partitions and filing islands leave readable stealth lanes between them.
	for rect in [Rect2(142,74,126,12), Rect2(142,74,12,70), Rect2(360,74,142,12), Rect2(490,74,12,70), Rect2(170,226,110,12), Rect2(380,226,104,12)]:
		_add_wall(rect)

func _build_player() -> void:
	player = PlayerController.new()
	player.position = Vector2(70, 292)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	player.noise_emitted.connect(_on_player_noise)
	add_child(player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _build_security() -> void:
	alarm = SecurityAlarm.new()
	add_child(alarm)
	alarm.alarm_triggered.connect(_on_camera_alarm)
	guard = GuardAI.new()
	guard.position = Vector2(330, 170)
	guard.patrol_left = 230.0
	guard.patrol_right = 430.0
	guard.home_position = guard.position
	guard.view_distance = 150.0
	guard.patrol_speed = 30.0
	var guard_collision := CollisionShape2D.new()
	var guard_shape := CircleShape2D.new()
	guard_shape.radius = 6.0
	guard_collision.shape = guard_shape
	guard.add_child(guard_collision)
	add_child(guard)
	guard.set_player(player)
	guard.alert_triggered.connect(_on_guard_alert)
	_add_camera("ARCHIVE_CAM_A", Vector2(290, 34), PI * 0.5)
	_add_camera("ARCHIVE_CAM_B", Vector2(520, 34), PI * 0.5)

func _add_camera(camera_id: String, at: Vector2, angle: float) -> void:
	var sensor := SecurityCamera.new()
	sensor.camera_id = camera_id
	sensor.position = at
	sensor.rotation = angle
	sensor.view_distance = 190.0
	sensor.view_half_angle = 0.42
	sensor.configure(player, alarm)
	cameras.append(sensor)
	add_child(sensor)

func _on_camera_alarm(_camera_id: String, source_position: Vector2) -> void:
	_mark_compromised("A security camera has identified movement.")
	if guard != null and is_instance_valid(guard):
		guard.receive_security_alert(source_position, 0.62)

func _on_guard_alert(_count: int) -> void:
	_mark_compromised("The guard has confirmed your position.")

func _on_player_noise(source: Vector2, radius: float, kind: String) -> void:
	if guard != null and is_instance_valid(guard):
		guard.hear_noise(source, radius, kind, 1.0, 0.72, false)

func _mark_compromised(message: String) -> void:
	if mission_compromised:
		return
	mission_compromised = true
	_show_status(message + " Keep moving; the documents are still recoverable.")
	GameState.set_value("Mission02Compromised", true)

func _add_interactable(id: String, at: Vector2, observation: String) -> Interactable:
	var item := Interactable.new()
	item.interactable_id = id
	item.observation = observation
	item.evidence_id = ""
	item.one_shot = false
	item.position = at
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 25.0
	collision.shape = shape
	item.add_child(collision)
	item.activated.connect(_on_interaction)
	add_child(item)
	interactables.append(item)
	return item

func _build_interactions() -> void:
	_add_interactable("archive_entry", Vector2(82, 292), "Archive access accepted. Stay out of the camera lanes.")
	_add_interactable("management_lift", Vector2(530, 292), "The lift opens onto the management records floor.")
	_add_interactable("water_documents", Vector2(548, 112), "The water-quality reports contain the unaltered sample results.")
	_add_interactable("copy_disc", Vector2(400, 292), "The archive terminal copies the selected records to a compact disc.")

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
		_show_status("Move closer to an available interaction.")

func _on_interaction(id: String) -> void:
	match id:
		"archive_entry":
			if not archive_entered:
				archive_entered = true
				QuestManager.complete_objective("Q02_OMNICORP_DOCUMENTS", "enter_omnicorp_archive")
				_show_status("ARCHIVE ACCESS  ·  Reach the management floor.")
		"management_lift":
			if not archive_entered:
				_show_status("The archive entrance must be accessed first.")
			else:
				management_reached = true
				QuestManager.complete_objective("Q02_OMNICORP_DOCUMENTS", "reach_management_floor")
				_show_status("MANAGEMENT FLOOR  ·  Locate the water-pollution file.")
		"water_documents":
			if not management_reached:
				_show_status("The records cabinet is restricted to the management floor.")
			elif not documents_taken:
				documents_taken = true
				QuestManager.complete_objective("Q02_OMNICORP_DOCUMENTS", "take_water_pollution_documents")
				GameState.add_evidence("omnicorp_water_pollution_documents", "Water-pollution documents", "Original sample results and the management amendment from OmniCorp's archive.")
				_show_status("DOCUMENTS SECURED  ·  Copy them to the disc.")
		"copy_disc":
			if not documents_taken:
				_show_status("Select the water-pollution documents before copying.")
			elif not mission_finished:
				_finish_mission()

func _finish_mission() -> void:
	mission_finished = true
	QuestManager.complete_objective("Q02_OMNICORP_DOCUMENTS", "copy_files_to_disc")
	# The run remains completable after detection, but the compromised route carries a persistent cost.
	if mission_compromised:
		GameState.set_value("Alerts", int(GameState.values.get("Alerts", 0)) + 1)
		GameState.set_value("Suspicion_Vance", minf(100.0, float(GameState.values.get("Suspicion_Vance", 0.0)) + 10.0))
	_show_status("ARCHIVE COPY COMPLETE  ·  Returning to the basement.")
	QuestManager.complete_objective("Q02_OMNICORP_DOCUMENTS", "avoid_guards")
	QuestManager.complete_objective("Q02_OMNICORP_DOCUMENTS", "avoid_security_cameras")
	QuestManager.start_quest("Q02_FINANCIAL_BLACKOUT")
	get_tree().change_scene_to_file("res://scenes/chapter_02_financial_district.tscn")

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
	status_timer = 3.0

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360), PALETTE.deep)
	draw_rect(Rect2(18,18,604,324), Color("#1C3144"))
	for y in range(28,334,24):
		draw_line(Vector2(22,y),Vector2(618,y),Color("#0B131E"),1.0)
	for x in range(30,620,48):
		draw_line(Vector2(x,22),Vector2(x,338),Color("#0B131E",0.45),1.0)
	# Archive shelves and management glass.
	for rect in [Rect2(42,82,82,42),Rect2(42,146,82,42),Rect2(286,92,66,34),Rect2(286,236,66,34),Rect2(510,92,84,30)]:
		draw_rect(rect,Color("#0B131E"))
		draw_rect(Rect2(rect.position+Vector2(4,5),rect.size-Vector2(8,10)),Color("#1C3144"))
		for shelf_x in range(int(rect.position.x+10),int(rect.end.x-6),12):
			draw_line(Vector2(shelf_x,rect.position.y+8),Vector2(shelf_x,rect.end.y-8),Color("#4A707A",0.35),1.0)
	draw_rect(Rect2(18,18,604,324),Color("#4A707A",0.55),false,1.0)
	draw_string(ThemeDB.fallback_font,Vector2(34,48),"OMICORP  /  ARCHIVE & RECORDS",HORIZONTAL_ALIGNMENT_LEFT,-1,10,PALETTE.mid)
	draw_string(ThemeDB.fallback_font,Vector2(34,62),"DAY SHIFT  ·  WATER QUALITY FILE",HORIZONTAL_ALIGNMENT_LEFT,-1,9,PALETTE.light)
	draw_string(ThemeDB.fallback_font,Vector2(470,48),"SECURITY  /  %s" % (alarm.get_level_label() if alarm else "NORMAL"),HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#4A707A") if mission_compromised else PALETTE.mid)
