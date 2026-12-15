extends Node2D

const Piece = preload("res://scripts/district_piece.gd")
const Cases = preload("res://scripts/city_cases.gd").CASES
# Nine plazas, with authored connections and an entry, three sources and an exit.
const ROADS = ["012543678","036741258","210345876","012587634","034125876","036785214","014367852","034785214"]
const LINKS = ["142536","142534","143647","143447","764558","144534","122534","011467"]
const SITES = ["02568","03678","07258","15463","02764","06184","05236","03718"]
const DECOR = [
	["bins","booth","boxes","chair"],
	["car","boxes","bins","booth"],
	["booth","boxes","Security","bins"],
	["Panel","boxes","Locker","Security"],
	["bins","booth","car","boxes"],
	["boxes","bins","Locker","Case"],
	["desk","chair","Files","Computer"],
	["chair","lamp","desk","drawer"]
]
const SOURCES = [["Panel","Case","Files"],["Files","Panel","Case"],["Panel","Computer","Files"],["Computer","Panel","Case"],["Files","Security","Computer"],["Security","Case","Files"],["Computer","Panel","Files"],["Case","Security","Computer"]]
const STEP := 12
var id := 0
var cells := {}
var player: PlayerController
var sites: Array[Node2D] = []
var info: Label
var map: Control
var mode := 0
var selected := 0
var message := ""
var key := ""
var found := 0
var clock := 0.0
var walkers: Array[AnimatedSprite2D] = []
var leaving := false
var board := preload("res://scripts/circuit_board.gd").new()
var locked := -1
var alert := 0.0
var warned := false

func localize(pair: String) -> String:
	return pair.get_slice("|",int(LocalizationManager.current_locale == "ar"))

func plaza(n: int) -> Vector2i:
	return Vector2i(n%3, n/3)*STEP

func iso(v: Vector2i) -> Vector2:
	return Vector2((v.x-v.y)*32,(v.x+v.y)*16)

func road(a: int,b: int) -> void:
	var pos := plaza(a)
	var step := (plaza(b)-pos).sign()
	assert(step.x * step.y == 0)
	for i in STEP+1:
		for j in range(-1,2):
			cells[pos+Vector2i(step.y,step.x)*j] = 1
		pos += step

func piece(at: Vector2i,kind: String,w: int,tag: String = "") -> Node2D:
	var item := Piece.new()
	item.position = iso(at)
	item.kind = kind
	item.width = w
	item.marker = tag
	add_child(item)
	return item

func block(at: Vector2i, size: float) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionPolygon2D.new()
	shape.polygon = PackedVector2Array([Vector2.LEFT*size,Vector2.UP*size*.5,Vector2.RIGHT*size,Vector2.DOWN*size*.5])
	body.position = iso(at)
	body.add_child(shape)
	add_child(body)

func build() -> void:
	for i in 8:
		road(int(ROADS[id][i]),int(ROADS[id][i+1]))
	for i in range(0,6,2):
		road(int(LINKS[id][i]),int(LINKS[id][i+1]))
	for i in 9:
		var center := plaza(i)
		for x in range(-3,4):
			for y in range(-3,4):
				cells[center+Vector2i(x,y)] = 2
		var light_at := center+Vector2i(-2,1)
		piece(light_at,"StreetLamp" if id not in [3,5,7] else "Locker",40 if id not in [3,5,7] else 28)
		block(light_at,14)
		var decor: String = DECOR[id][i%4]
		var width := 108 if decor == "car" else 68 if decor in Piece.Art.PROPS else 30
		piece(center+Vector2i(2,-2),decor,width)
		block(center+Vector2i(2,-2),36 if width > 50 else 20)
	for i in 5:
		var at := plaza(int(SITES[id][i]))
		if i == 0:
			player = PlayerIsometric.new()
			player.position = iso(at)
			var collision := CollisionShape2D.new()
			collision.shape = CircleShape2D.new()
			collision.shape.radius = 6
			player.add_child(collision)
			add_child(player)
			player.add_child(Camera2D.new())
		else:
			var item := piece(at,"stairs" if i == 4 else SOURCES[id][i-1],96 if i == 4 else 36,"»" if i == 4 else str(i))
			item.set("visited",i < 4 and (found & (1<<(i-1))) != 0)
			sites.append(item)
			block(at,23)
	var boundary := {}
	for at: Vector2i in cells:
		for dir: Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if not cells.has(at+dir):
				boundary[at+dir] = true
	for at: Vector2i in boundary:
		block(at,32)
	for i in 3:
		var actor := AnimatedSprite2D.new()
		actor.sprite_frames = load("res://insomnia_cast/detail/"+("HollowLong" if i%2 else "Hollow")+".tres")
		actor.scale = Vector2.ONE*.28
		actor.offset = Vector2(0,-88)
		add_child(actor)
		walkers.append(actor)

func paint(floor_layer: Node2D) -> void:
	var tiles := preload("res://neo_viron/tiles/iso32.png")
	var reverse := preload("res://neo_viron/tiles/iso32_reverse.png")
	if id not in [0,1,4,6]:
		floor_layer.draw_rect(Rect2(-1280,-720,2560,2200),Color("#253237"))
	for at: Vector2i in cells:
		var pos := iso(at)
		for side in 2:
			var front := Vector2i.DOWN if side == 0 else Vector2i.RIGHT
			if cells.has(at+front):
				continue
			var left := pos + (Vector2(-32,0) if side == 0 else Vector2(0,16))
			var right := pos + (Vector2(0,16) if side == 0 else Vector2(32,0))
			var drop := Vector2(0,88)
			floor_layer.draw_colored_polygon(PackedVector2Array([left,right,right+drop,left+drop]),Color("#253237"))
			for line in [2,7]:
				floor_layer.draw_line(left+Vector2(0,line),right+Vector2(0,line),Color("#5C6B73"),2)
			for h in 2:
				var edge := left+Vector2(0,12+h*32)
				var end := right+Vector2(0,12+h*32)
				floor_layer.draw_colored_polygon(PackedVector2Array([edge.lerp(end,.16),edge.lerp(end,.76),edge.lerp(end,.76)+Vector2(0,15),edge.lerp(end,.16)+Vector2(0,15)]),Color("#5C6B73") if (at.x+at.y+h)%7 == 0 else Color(0.045,0.075,0.118))
				floor_layer.draw_line(edge.lerp(end,.46),edge.lerp(end,.46)+Vector2(0,15),Color("#253237"),2)
	for at: Vector2i in cells:
		var pos := iso(at)
		var index: int = [7,3,1,5,0,6,2,4][id] if cells[at] == 2 else [1,0,3,6,7,5,1,3][id]
		floor_layer.draw_texture_rect_region(tiles,Rect2(pos-Vector2(32,48),Vector2(64,64)),Rect2(index%4*64,index/4*64,64,64))
	for at: Vector2i in cells:
		for side in 2:
			var d := Vector2i.UP if side == 0 else Vector2i.LEFT
			if cells.has(at+d):
				continue
			var origin := iso(at)+Vector2(0 if side else -32,-48)
			for h in 3:
				var panel := (id+int(h==2))%4
				floor_layer.draw_texture_rect_region(tiles if side == 0 else reverse,Rect2(origin-Vector2(0,32*h),Vector2(64,64)),Rect2(panel*64,128+64*(id%2),64,64))

func _ready() -> void:
	id = clampi(int(GameState.puzzle_flags.get("district_id",0)),0,7)
	key = "street_case_"+str(id)
	found = int(GameState.puzzle_flags.get(key,0))
	build()
	var floor_layer := Node2D.new()
	floor_layer.z_index = -5
	floor_layer.draw.connect(paint.bind(floor_layer))
	add_child(floor_layer)
	var hud := CanvasLayer.new()
	hud.layer = 12
	add_child(hud)
	map = Control.new()
	map.position = Vector2(568,67)
	map.draw.connect(draw_map)
	hud.add_child(map)
	info = Label.new()
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size",12)
	info.add_theme_color_override("font_color",Color("#D8E2DC"))
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#253237")
	bg.border_color = Color("#9DB4C0")
	bg.border_width_top = 1
	info.add_theme_stylebox_override("normal",bg)
	hud.add_child(info)
	board.visible = false
	hud.add_child(board)
	board.restored.connect(func() -> void:
		mode = 0
		interact(locked,true)
	)
	if id in [0,1,4,6]:
		var skyline := preload("res://neo_viron/sky/City.tscn").instantiate() as Node2D
		skyline.z_index = -20
		skyline.modulate = Color(0.48,0.55,0.65)
		add_child(skyline)

func _input(event: InputEvent) -> void:
	if mode != 3 or event.is_echo():
		return
	for action: String in ["move_left","move_right","move_up","move_down","ui_left","ui_right","ui_up","ui_down","case_file","interact"]:
		if not event.is_action_pressed(action):
			continue
		get_viewport().set_input_as_handled()
		match action:
			"case_file":
				board.hide()
				mode = 0
				player.set_physics_process(true)
			"interact": board.confirm()
			"move_up","ui_up": board.move_cursor(-3)
			"move_down","ui_down": board.move_cursor(3)
			"move_left","ui_left": board.move_cursor(-1)
			_: board.move_cursor(1)
		return

func draw_map() -> void:
	map.draw_rect(Rect2(-66,-38,132,76),Color("#253237"))
	var offset := Vector2(0,24)
	for at: Vector2i in cells:
		map.draw_rect(Rect2(iso(at)/16-offset,Vector2(3,2)),Color("#9DB4C0"))
	for i in 4:
		var pos := sites[i].position/16-offset
		if i < 3 and found & (1<<i):
			continue
		map.draw_circle(pos,5,Color("#253237"))
		map.draw_string(ThemeDB.fallback_font,pos+Vector2(-5,3),"»" if i==3 else str(i+1),HORIZONTAL_ALIGNMENT_CENTER,10,10,Color("#D8E2DC"))
	map.draw_circle(player.position/16-offset,3,Color("#D8E2DC"))

func near() -> int:
	for i in 4:
		if player.position.distance_to(sites[i].position) <= 59:
			return i
	return -1

func _process(delta: float) -> void:
	player.set_physics_process(mode == 0 and not JournalUI.visible_state)
	if mode == 0 and not JournalUI.visible_state:
		clock += delta
	for i in 3:
		var a := plaza(int(ROADS[id][i*3]))
		var b := plaza(int(ROADS[id][i*3+1]))
		var t := clock*.32+i*2
		walkers[i].position = iso(a).lerp(iso(b),.5+.49*sin(t))+Vector2(0,9)
		CastMotion.pose(walkers[i],"walk",(iso(b)-iso(a)).normalized()*signf(cos(t)))
	if id in [1,4,5,6] and mode == 0 and not JournalUI.visible_state:
		var exposed := false
		for actor in walkers:
			if player.position.distance_to(actor.position) < 80 and not player.is_crouching:
				exposed = true
		alert = clampf(alert + delta*(42 if exposed else -60),0,100)
		if alert >= 100 and not warned:
			warned = true
			GameState.set_value("Alerts",int(GameState.values.Alerts)+1)
			GameState.set_value("Suspicion_Vance",minf(100,float(GameState.values.Suspicion_Vance)+10))
		if alert <= 0:
			warned = false
	map.queue_redraw()
	var c: Array = Cases[id]
	var n := near()
	var line := localize(c[0])+"    •    "+str((found&1)+((found>>1)&1)+((found>>2)&1))+"/3"
	if n >= 0:
		line += "     E / A   "+localize("Investigate|تحقيق" if n < 3 else "Leave|مغادرة")
	if alert > 0:
		line += "   "+localize("Crouch|انحن")+" "+str(int(alert))+"%"
	if mode == 1:
		line = message+"    [E / A]"
	if mode == 2:
		line = ""
		for i in 3:
			line += localize(c[i+1])+"\n"
		line += "\n"+localize(c[4])+"\n"
		for i in 2:
			line += ("   > " if selected == i else "      ")+localize(c[5+i])
		line += "\n←  →     E / A"
	info.size = Vector2(480,158 if mode == 2 else 46)
	info.position = Vector2(80,326-info.size.y)
	info.text = line
	info.visible = mode != 3

func _unhandled_input(event: InputEvent) -> void:
	if leaving or JournalUI.visible_state or DialogueManager.is_presenting() or event.is_echo():
		return
	if mode == 2 and (event.is_action_pressed("move_left") or event.is_action_pressed("move_right") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		selected = 1-selected
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		interact(near())

func interact(n: int, unlocked := false) -> void:
	if not unlocked and mode == 0 and n == [0,0,2,1,1,1,1,1][id] and not (found & (1<<n)):
		locked = n
		mode = 3
		board.start(id,n)
		player.set_physics_process(false)
		return
	var c: Array = Cases[id]
	if mode == 1:
		mode = 0
	elif mode == 2:
		if selected != c[7]:
			message = localize("Contradiction. Compare the records again.|استنتاج متناقض. قارن السجلات مجدداً.")
			mode = 1
		else:
			if GameState.add_evidence(key,localize(c[0]),localize(c[4])+" "+localize(c[5+selected])):
				GameState.set_value("Trust_Maya",minf(100,float(GameState.values.Trust_Maya)+2))
			leaving = true
			get_tree().change_scene_to_file(str(GameState.puzzle_flags.get("district_destination","res://scenes/chapter_01_street.tscn")))
			return
	elif n == 3 and found == 7:
		mode = 2
	elif n >= 0:
		mode = 1
		if n == 3:
			message = localize("Find the numbered records on the map first.|افحص السجلات المرقمة على الخريطة أولاً.")
		else:
			message = localize(c[n+1])
			found |= 1<<n
			GameState.puzzle_flags[key] = found
			sites[n].set("visited",true)
			sites[n].queue_redraw()
			if bool(SettingsManager.get_setting("auto_save",true)) and not SaveManager.get("_restoring_checkpoint"):
				SaveManager.save_game()
			InsomniaAudio.play_sfx("clue")
	player.set_physics_process(mode == 0)

