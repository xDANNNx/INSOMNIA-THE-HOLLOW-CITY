extends Node2D
## Chapter 04 — sewer approach. A compact stealth traversal, separate from the general GuardAI system.

const C := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
var player: PlayerController
var patrol_x := 320.0
var patrol_direction := 1.0
var alert := 0.0
var status: Label
var prompt: Label
var exit_position := Vector2(566, 178)
var route_complete := false
var elapsed := 0.0

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	GameState.set_value("CurrentChapter", 4)
	QuestManager.start_quest("Q04_RESCUE_CROSS")
	QuestManager.complete_objective("Q04_RESCUE_CROSS", "infiltrate_abandoned_hospital")
	player = PlayerIsometric.new()
	player.position = Vector2(68, 178)
	var capsule := CollisionShape2D.new()
	var cap_shape := CapsuleShape2D.new()
	cap_shape.radius = 5.0
	cap_shape.height = 18.0
	capsule.shape = cap_shape
	player.add_child(capsule)
	add_child(player)
	var camera := Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	status = _label(layer, Vector2(20,12), "SERVICE SEWER  /  HOSPITAL ACCESS")
	prompt = _label(layer, Vector2(20,326), "")

func _label(layer: CanvasLayer, at: Vector2, value: String) -> Label:
	var l := Label.new()
	l.position = at
	l.text = value
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", C.light if at.y < 40 else C.mid)
	layer.add_child(l)
	return l

func _process(delta: float) -> void:
	elapsed += delta
	patrol_x += patrol_direction * 44.0 * delta
	if patrol_x > 490.0: patrol_direction = -1.0
	if patrol_x < 230.0: patrol_direction = 1.0
	var guard_at := Vector2(patrol_x, 112)
	var visible := absf(player.global_position.y - guard_at.y) < (44.0 if player.is_crouching else 82.0) and absf(player.global_position.x - guard_at.x) < 112.0 and player.global_position.x > patrol_x - 8.0
	if visible:
		alert = minf(100.0, alert + delta * (9.0 if player.is_crouching else 25.0))
	else:
		alert = maxf(0.0, alert - delta * 15.0)
	status.text = "PATROL AWARENESS  %02d%%" % roundi(alert)
	var near_exit := player.global_position.distance_to(exit_position) <= 34.0
	prompt.text = "E / A  —  ENTER HOSPITAL SERVICE DOOR" if near_exit else ("CROUCH TO REDUCE VISIBILITY" if alert > 10.0 else "")
	if near_exit and Input.is_action_just_pressed("interact") and not route_complete:
		route_complete = true
		QuestManager.complete_objective("Q04_RESCUE_CROSS", "avoid_patrols")
		get_tree().change_scene_to_file("res://scenes/chapter_04_hospital_basement.tscn")
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360), C.deep)
	draw_rect(Rect2(18,18,604,324), Color("#1C3144"))
	draw_rect(Rect2(32,66,576,222), Color("#0B131E"))
	NoirWorldTreatment.draw_iso_floor(self, Rect2(32, 66, 576, 222), C.deep, C.shadow)
	draw_rect(Rect2(32,94,576,4), C.shadow)
	draw_rect(Rect2(32,248,576,4), C.shadow)
	for x in range(42,610,32):
		draw_rect(Rect2(x,112,5,132),Color("#0B131E"))
	draw_rect(Rect2(72,150,488,8),C.shadow)
	for x in [116,244,372,500]:
		draw_rect(Rect2(x,132,28,18),C.mid)
	draw_rect(Rect2(patrol_x-9,94,18,30),C.shadow)
	draw_rect(Rect2(patrol_x-7,88,14,8),C.light)
	draw_line(Vector2(patrol_x,108),Vector2(patrol_x-100,56),C.shadow,1.0,false)
	draw_line(Vector2(patrol_x,108),Vector2(patrol_x+100,56),C.shadow,1.0,false)
	draw_rect(Rect2(536,148,54,60),C.shadow)
	draw_rect(Rect2(544,156,38,44),C.deep)
	draw_string(ThemeDB.fallback_font,Vector2(46,52),"DRAINAGE LINE  /  KEEP LOW",HORIZONTAL_ALIGNMENT_LEFT,-1,9,C.mid)
