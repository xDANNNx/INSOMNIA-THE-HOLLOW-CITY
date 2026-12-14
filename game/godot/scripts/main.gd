extends Node2D

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}

var player: PlayerController
var guard: GuardAI
var support_guard: GuardAI
var security_alarm: SecurityAlarm
var guard_behavior_memory: GuardBehaviorMemory
var security_cameras: Array[SecurityCamera] = []
var record: Interactable
var status_text := "WASD / Arrows · E Interact · Shift Sprint · Ctrl Crouch"
var _message_timer := 0.0
var touch_layer: CanvasLayer
var alert_message := ""
var alert_message_timer := 0.0

func _ready() -> void:
	_build_room()
	_build_room_lighting()
	_build_player()
	_build_guard_behavior_memory()
	_build_guard()
	_build_security_system()
	_build_distractions()
	_build_record()
	_build_environmental_props()
	_build_hiding_spots()
	_build_pushable_props()
	_build_cover_zones()
	_build_touch_controls()
	queue_redraw()

func _process(delta: float) -> void:
	_refresh_player_cover()
	_message_timer = maxf(0.0, _message_timer - delta)
	alert_message_timer = maxf(0.0, alert_message_timer - delta)
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("pause"):
		_show_message("PAUSED  ·  Ctrl+F5 Save  ·  Ctrl+F9 Load")
	queue_redraw()

func _build_room() -> void:
	var bounds := Rect2(24, 24, 592, 312)
	_add_wall(Rect2(0, 0, 640, 24))
	_add_wall(Rect2(0, 336, 640, 24))
	_add_wall(Rect2(0, 0, 24, 360))
	_add_wall(Rect2(616, 0, 24, 360))
	_add_wall(Rect2(180, 68, 220, 18))
	_add_wall(Rect2(180, 68, 18, 118))
	_add_wall(Rect2(420, 68, 18, 118))
	_add_wall(Rect2(82, 206, 145, 16))
	_add_wall(Rect2(292, 222, 170, 16))
	_add_wall(Rect2(500, 108, 18, 130))

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	body.add_child(shape)
	add_child(body)


func _build_room_lighting() -> void:
	# Reusable light fields for the stealth test room; chapter scenes can place the same node type.
	for lamp_position in [Vector2(145, 105), Vector2(345, 184), Vector2(535, 112)]:
		var lamp := StealthLight.new()
		lamp.position = lamp_position
		lamp.radius = 132.0
		lamp.intensity = 0.82
		add_child(lamp)


func _build_player() -> void:
	player = PlayerIsometric.new()
	player.position = Vector2(74, 292)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	player.noise_emitted.connect(_on_player_noise)
	add_child(player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _build_guard_behavior_memory() -> void:
	guard_behavior_memory = GuardBehaviorMemory.new()
	guard_behavior_memory.name = "GuardBehaviorMemory"
	add_child(guard_behavior_memory)

func _build_guard() -> void:
	guard = _create_guard(Vector2(325, 126), 285.0, 490.0, Vector2(325, 126))
	# A second patrol covers the lower-right side of the test room.
	support_guard = _create_guard(Vector2(548, 286), 470.0, 582.0, Vector2(548, 286))

func _create_guard(at: Vector2, patrol_min: float, patrol_max: float, home: Vector2) -> GuardAI:
	var new_guard := GuardAI.new()
	new_guard.position = at
	new_guard.patrol_left = patrol_min
	new_guard.patrol_right = patrol_max
	new_guard.home_position = home
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	collision.shape = shape
	new_guard.add_child(collision)
	add_child(new_guard)
	new_guard.set_player(player)
	new_guard.set_behavior_memory(guard_behavior_memory)
	new_guard.alert_triggered.connect(_on_guard_alert)
	new_guard.state_changed.connect(_on_guard_state_changed)
	return new_guard


func _build_security_system() -> void:
	security_alarm = SecurityAlarm.new()
	add_child(security_alarm)
	security_alarm.alarm_triggered.connect(_on_security_alarm)
	security_alarm.alarm_state_changed.connect(func(_level: float, _active: bool): queue_redraw())
	_add_security_camera("OMNI_CAM_01", Vector2(78, 82), 0.28)
	_add_security_camera("OMNI_CAM_02", Vector2(562, 82), 2.86)

func _add_security_camera(camera_id: String, at: Vector2, angle: float) -> void:
	var sensor := SecurityCamera.new()
	sensor.camera_id = camera_id
	sensor.position = at
	sensor.rotation = angle
	sensor.view_distance = 210.0
	sensor.view_half_angle = 0.48
	sensor.configure(player, security_alarm)
	sensor.detection_changed.connect(func(_value: float): queue_redraw())
	security_cameras.append(sensor)
	add_child(sensor)

func _on_security_alarm(camera_id: String, source_position: Vector2) -> void:
	alert_message = "CAMERA ALERT  ·  %s" % camera_id
	alert_message_timer = 4.0
	_show_message("Security camera detected movement. Break line of sight and reach cover.")
	for candidate in get_tree().get_nodes_in_group("guards"):
		if is_instance_valid(candidate) and candidate is GuardAI:
			candidate.receive_security_alert(source_position, clampf(security_alarm.alarm_level / 100.0, 0.35, 1.0))
	queue_redraw()


func _build_distractions() -> void:
	_add_noise_distraction("METAL_TRAY", Vector2(236, 286), "METAL", 225.0, 13.0)
	_add_noise_distraction("FAULTY_RELAY", Vector2(448, 118), "ELECTRICAL", 165.0, 16.0)

func _add_noise_distraction(device_id: String, at: Vector2, kind: String, radius: float, cooldown: float) -> void:
	var device := NoiseDistraction.new()
	device.device_id = device_id
	device.noise_kind = kind
	device.noise_radius = radius
	device.cooldown_duration = cooldown
	device.position = at
	device.noise_emitted.connect(_on_distraction_noise)
	add_child(device)

func _on_distraction_noise(source: Vector2, radius: float, kind: String) -> void:
	_dispatch_noise_to_guards(source, radius, kind, 1.0, 0.92)
	alert_message = "SOUND DECOY  ·  %s" % kind
	alert_message_timer = 2.0
	_show_message("Noise created. The guard may investigate its source.")
	queue_redraw()

func _build_record() -> void:
	record = InteractableObject.new()
	record.position = Vector2(548, 294)
	record.observation = "OmniCorp water-quality incident records. The sample reference and supervisor amendment do not agree."
	record.interactable_id = "omnicorp_factory_report"
	record.evidence_id = "omnicorp_water_record"
	record.evidence_title = "Water-quality incident record"
	record.quest_id = "Q01_OMNICORP_REPORT"
	record.objective_id = "inspect_factory_report"
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 28.0
	collision.shape = shape
	record.add_child(collision)
	record.activated.connect(func(_id: String): _show_message(record.observation))
	add_child(record)


func _build_hiding_spots() -> void:
	_add_hiding_spot("omnicorp_storage_niche", Vector2(145, 270), "Storage niche")
	_add_hiding_spot("omnicorp_records_alcove", Vector2(548, 150), "Records alcove")

func _add_hiding_spot(spot_id: String, at: Vector2, label: String) -> void:
	var spot := HidingSpot.new()
	spot.spot_id = spot_id
	spot.display_name = label
	spot.position = at
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 28.0
	collision.shape = shape
	spot.add_child(collision)
	spot.hiding_state_changed.connect(func(id: String, occupied: bool):
		_show_message("Hidden. Stay quiet." if occupied else "You left the hiding place.")
		if occupied and guard_behavior_memory != null:
			guard_behavior_memory.record_event(spot.global_position, "hiding_use", 0.85, id)
	)
	add_child(spot)

func _build_environmental_props() -> void:
	# A neutral storage interaction used to exercise the reusable open/close system.
	var drawer := EnvironmentalProp.new()
	drawer.prop_id = "omnicorp_filing_drawer"
	drawer.display_name = "Filing drawer"
	drawer.interaction_type = "drawer"
	drawer.observation = "A metal filing drawer. Its contents are not assumed to be evidence."
	drawer.position = Vector2(570, 260)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 28.0
	collision.shape = shape
	drawer.add_child(collision)
	drawer.activated.connect(func(_id: String, _is_open: bool):
		_show_message(drawer.get_interaction_message())
	)
	add_child(drawer)



func _build_pushable_props() -> void:
	var crate := PushableProp.new()
	crate.prop_id = "omnicorp_storage_crate"
	crate.display_name = "Storage crate"
	crate.position = Vector2(360, 292)
	crate.noise_radius = 112.0
	crate.starts_locked = true
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(26, 20)
	collision.shape = shape
	crate.add_child(collision)
	crate.noise_emitted.connect(_on_pushable_noise)
	add_child(crate)

func _on_pushable_noise(source: Vector2, radius: float, stimulus_kind: String) -> void:
	_dispatch_noise_to_guards(source, radius, stimulus_kind, 1.0, 0.86)
	alert_message = "ENVIRONMENTAL NOISE"
	alert_message_timer = 1.8
	queue_redraw()


func _build_cover_zones() -> void:
	_add_cover_zone(Rect2(112, 148, 52, 35))
	_add_cover_zone(Rect2(478, 270, 62, 35))
	_add_cover_zone(Rect2(254, 246, 52, 30))

func _add_cover_zone(rect: Rect2) -> void:
	# Solid cover blocks the guard ray; the hidden pocket is placed on its far side.
	var obstacle := StaticBody2D.new()
	obstacle.position = rect.position + rect.size / 2.0
	var obstacle_collision := CollisionShape2D.new()
	var obstacle_shape := RectangleShape2D.new()
	obstacle_shape.size = rect.size
	obstacle_collision.shape = obstacle_shape
	obstacle.add_child(obstacle_collision)
	add_child(obstacle)

	var zone := Area2D.new()
	zone.add_to_group("cover_zones")
	zone.collision_layer = 0
	zone.collision_mask = 1
	var away_from_guard := (obstacle.position - guard.global_position).normalized()
	var zone_center := obstacle.position + away_from_guard * (rect.size.length() * 0.5 + 10.0)
	zone.position = Vector2(clampf(zone_center.x, 42.0, 598.0), clampf(zone_center.y, 42.0, 318.0))
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(28, 20)
	collision.shape = shape
	zone.add_child(collision)
	zone.body_entered.connect(func(body: Node2D):
		if body is PlayerController:
			body.add_to_group("hidden")
	)
	zone.body_exited.connect(func(body: Node2D):
		if body is PlayerController:
			call_deferred("_refresh_player_cover", body)
	)
	add_child(zone)

func _refresh_player_cover(body: PlayerController = null) -> void:
	var target := player if body == null else body
	if target == null or not is_instance_valid(target) or guard == null:
		return
	if target.is_hidden_in_spot:
		if not target.is_in_group("hidden"):
			target.add_to_group("hidden")
		return
	var inside_cover_zone := false
	for zone in get_tree().get_nodes_in_group("cover_zones"):
		if zone is Area2D and zone.overlaps_body(target):
			inside_cover_zone = true
			break
	# A cover pocket alone is not enough: the guard's actual ray must be blocked.
	var line_blocked := not guard._has_line_of_sight(target.global_position)
	if inside_cover_zone and line_blocked:
		if not target.is_in_group("hidden"):
			target.add_to_group("hidden")
	elif target.is_in_group("hidden"):
		target.remove_from_group("hidden")

func _build_touch_controls() -> void:
	touch_layer = CanvasLayer.new()
	add_child(touch_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.visible = DisplayServer.is_touchscreen_available()
	touch_layer.add_child(root)
	_add_touch_action(root, "←", "move_left", Vector2(10, 266), Vector2(42, 42))
	_add_touch_action(root, "→", "move_right", Vector2(102, 266), Vector2(42, 42))
	_add_touch_action(root, "↑", "move_up", Vector2(56, 220), Vector2(42, 42))
	_add_touch_action(root, "↓", "move_down", Vector2(56, 312), Vector2(42, 42))
	_add_touch_action(root, "E", "interact", Vector2(548, 280), Vector2(64, 64))
	_add_touch_action(root, "RUN", "sprint", Vector2(500, 208), Vector2(54, 42))
	_add_touch_action(root, "HIDE", "crouch", Vector2(500, 254), Vector2(54, 42))

func _add_touch_action(root: Control, caption: String, action_name: String, at: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", PALETTE.light)
	button.add_theme_color_override("font_hover_color", PALETTE.light)
	button.add_theme_color_override("font_pressed_color", PALETTE.mid)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	root.add_child(button)


func _on_guard_state_changed(next_state: int) -> void:
	if guard == null:
		return
	if next_state == GuardAI.State.CHASE:
		alert_message = "CHASE  ·  GUARD HAS VISUAL"
		alert_message_timer = 2.8
	elif next_state == GuardAI.State.SEARCH:
		alert_message = "SEARCH  ·  LAST KNOWN POSITION"
		alert_message_timer = 2.2
	elif next_state == GuardAI.State.RETURN:
		alert_message = "SEARCH ENDED  ·  GUARD RETURNING"
		alert_message_timer = 2.0
	queue_redraw()

func _on_guard_alert(alert_total: int) -> void:
	alert_message = "DETECTED  ·  ALERT %02d" % alert_total
	alert_message_timer = 3.0
	_show_message("The guard has your position. Break line of sight and hide.")

func _dispatch_noise_to_guards(source: Vector2, radius: float, stimulus_kind: String, strength: float, reliability: float) -> void:
	# Every guard evaluates the same stimulus against its own distance and line of sight.
	# The shared event is not rebroadcast; guards still share independently observed reports.
	if guard_behavior_memory != null:
		guard_behavior_memory.record_event(source, "noise_" + stimulus_kind.to_lower(), strength * reliability)
	for candidate in get_tree().get_nodes_in_group("guards"):
		if is_instance_valid(candidate) and candidate is GuardAI:
			candidate.hear_noise(source, radius, stimulus_kind, strength, reliability, false)


func _on_player_noise(source: Vector2, radius: float, stimulus_kind: String) -> void:
	_dispatch_noise_to_guards(source, radius, stimulus_kind, 1.0, 0.72)

func _try_interact() -> void:
	var nearest: Node = null
	var nearest_distance := INF
	for candidate in get_tree().get_nodes_in_group("interactables") + get_tree().get_nodes_in_group("noise_distractions") + get_tree().get_nodes_in_group("environmental_props") + get_tree().get_nodes_in_group("pushable_props") + get_tree().get_nodes_in_group("hiding_spots"):
		if candidate.has_method("can_interact") and candidate.can_interact():
			var distance: float = player.global_position.distance_to(candidate.global_position)
			if distance < nearest_distance:
				nearest = candidate
				nearest_distance = distance
	if nearest != null:
		nearest.interact()
		if nearest.has_method("get_interaction_message"):
			_show_message(nearest.get_interaction_message())
	else:
		_show_message("")

func _show_message(message: String) -> void:
	status_text = message
	if message.is_empty():
		return
	_message_timer = 3.5

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	for y in range(34, 336, 24):
		draw_line(Vector2(30, y), Vector2(610, y), Color("#1C3144"), 1.0)
	draw_rect(Rect2(26, 26, 588, 308), Color("#1C3144"), false, 2.0)
	# Subtle pools of cold light; gameplay exposure is evaluated by StealthLight nodes.
	for lamp_position in [Vector2(145, 105), Vector2(345, 184), Vector2(535, 112)]:
		draw_circle(lamp_position, 3.0, Color("#94B0B7", 0.55))
	draw_rect(Rect2(112, 148, 52, 35), Color("#1C3144"))
	draw_rect(Rect2(478, 270, 62, 35), Color("#1C3144"))
	draw_rect(Rect2(254, 246, 52, 30), Color("#1C3144"))
	draw_string(ThemeDB.fallback_font, Vector2(42, 48), "OMNICORP  /  RECORDS LEVEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(42, 62), "G1 %s   G2 %s   ALERTS %02d" % [guard.get_state_label() if guard else "—", support_guard.get_state_label() if support_guard else "—", int(GameState.values.get("Alerts", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.light)
	var alarm_label := "SECURITY / %s" % security_alarm.get_level_label() if security_alarm else "SECURITY / MONITORING"
	var alarm_color := Color("#4A707A") if security_alarm and security_alarm.security_level == SecurityAlarm.SecurityLevel.LOCKDOWN else Color("#4A707A") if security_alarm and security_alarm.security_level == SecurityAlarm.SecurityLevel.ELEVATED else PALETTE.mid
	draw_string(ThemeDB.fallback_font, Vector2(460, 62), alarm_label, HORIZONTAL_ALIGNMENT_LEFT, 170, 8, alarm_color)
	var suspicion_value := guard.suspicion if guard else 0.0
	draw_rect(Rect2(460, 42, 142, 8), Color("#0B131E"))
	draw_rect(Rect2(460, 42, 142 * suspicion_value / 100.0, 8), Color("#4A707A") if suspicion_value >= 65.0 else Color("#4A707A"))
	draw_rect(Rect2(460, 42, 142, 8), PALETTE.mid, false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(460, 36), "SUSPICION %02d%%" % roundi(suspicion_value), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PALETTE.light)
	if alert_message_timer > 0.0:
		draw_rect(Rect2(190, 78, 260, 22), Color("#0B131E", 0.92))
		draw_string(ThemeDB.fallback_font, Vector2(202, 93), alert_message, HORIZONTAL_ALIGNMENT_LEFT, 240, 9, Color("#94B0B7"))
	if _message_timer > 0.0 and not status_text.is_empty():
		draw_rect(Rect2(18, 310, 604, 34), Color("#0B131E"))
		draw_rect(Rect2(18, 310, 604, 34), PALETTE.mid, false, 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(28, 331), status_text, HORIZONTAL_ALIGNMENT_LEFT, 580, 10, PALETTE.light)
