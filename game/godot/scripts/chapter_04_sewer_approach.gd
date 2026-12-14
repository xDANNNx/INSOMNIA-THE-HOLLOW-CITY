extends Node2D
const Art = preload("res://scripts/noir_art.gd")
## Chapter 04 — sewer approach. A compact stealth traversal, separate from the general GuardAI system.

const C := {"light": Color("#D8E2DC"), "mid": Color("#9DB4C0"), "shadow": Color("#5C6B73"), "deep": Color("#253237")}
var player: PlayerController
var patrol_x := 320.0
var patrol_direction := 1.0
var alert := 0.0
var status: Label
var prompt: Label
var exit_position := Vector2(566, 178)
var route_complete := false
const VALVE := Vector2(164,181)
var steam := 0.0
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
	add_child(preload("res://scripts/city_echoes.gd").new())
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
	player.position = player.position.clamp(Vector2(18,121),Vector2(619,198))
	steam = maxf(0,steam-delta)
	if player.position.distance_to(VALVE)<36 and Input.is_action_just_pressed("interact"):
		steam = 8.0
	patrol_x += patrol_direction * 44.0 * delta
	if patrol_x > 490.0: patrol_direction = -1.0
	if patrol_x < 230.0: patrol_direction = 1.0
	var guard_at := Vector2(patrol_x, 112)
	var visible := absf(player.global_position.y - guard_at.y) < (44.0 if player.is_crouching else 82.0) and absf(player.global_position.x - guard_at.x) < 112.0 and (player.global_position.x-patrol_x)*patrol_direction > -8.0
	if steam > 0 and player.position.x >= 211 and player.position.x <= 502:
		visible = false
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
	NeoVironWorld.floor_region(self, Rect2(0, 102, 640, 100), "metal")
	for x in range(0,640,13):
		draw_line(Vector2(x,103),Vector2(x-50,201),Art.D,2)
	for y in [104,199]:
		draw_rect(Rect2(0,y,640,3),Art.M)
	for x in [116,244,372,500]:
		Art.prop(self,"boxes",x,153,51)
	draw_rect(Rect2(0,177,164,5),Art.D)
	draw_rect(Rect2(0,178,164,1),Art.M)
	draw_circle(VALVE,10,Art.D)
	draw_arc(VALVE,9,0,TAU,16,Art.L,2)
	for i in 4:
		draw_line(VALVE,VALVE+Vector2.from_angle(i*PI/2+minf(steam,1.0)*PI)*9,Art.M,2)
	if player.position.distance_to(VALVE)<36:
		Art.sign_at(self,VALVE-Vector2(0,19),"E   /   STEAM")
	Art.person(self,Vector2(patrol_x,112),"Guard",patrol_direction<0)
	if steam > 0:
		for x in range(211,503,32):
			for j in 5:
				var rise := int(elapsed*48+j*13+x)%61
				var center := Vector2(x+int(sin(elapsed*3+j)*5),154-rise)
				draw_circle(center,3+rise/6,Art.M)
				draw_line(center-Vector2(3,2),center+Vector2(2,-4),Art.L)
		Art.sign_at(self,Vector2(333,88),"STEAM   %ds" % ceili(steam))
	Art.prop(self,"stairs",566,181,84)
	Art.sign_at(self,Vector2(566,99),"EXIT")
