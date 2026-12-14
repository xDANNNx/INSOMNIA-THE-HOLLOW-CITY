extends Node2D
## Chapter 01 — exterior street. Canon beat: Kai is seen briefly, then obscured by a passing truck.

const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}
const ISO_ATLAS: Texture2D = preload("res://assets/iso/iso_asset_atlas.svg")

var player: PlayerController
var metro: Interactable
var ambient_time := 0.0
var kai_flash := 0.0
var truck_pass := 0.0
var status_label: Label
var status_timer := 0.0
var kai_triggered := false

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "street")
	GameState.set_value("CurrentChapter", 1)
	_build_world()
	_build_player()
	_build_iso_props()
	_build_metro()
	_build_hud()
	_build_kai_event()
	queue_redraw()

func _process(delta: float) -> void:
	ambient_time += delta
	kai_flash = maxf(0.0, kai_flash - delta)
	truck_pass = maxf(0.0, truck_pass - delta)
	status_timer = maxf(0.0, status_timer - delta)
	if status_label:
		status_label.visible = status_timer > 0.0
	if Input.is_action_just_pressed("interact") and metro and metro.can_interact():
		metro.interact()
	queue_redraw()

func _build_world() -> void:
	_add_wall(Rect2(0, 0, 640, 18))
	_add_wall(Rect2(0, 342, 640, 18))
	_add_wall(Rect2(0, 0, 18, 360))
	_add_wall(Rect2(622, 0, 18, 360))
	# Building footprints and street furniture collision.
	_add_wall(Rect2(24, 24, 178, 86))
	_add_wall(Rect2(24, 110, 178, 12))
	_add_wall(Rect2(430, 24, 186, 72))
	_add_wall(Rect2(430, 96, 186, 12))
	_add_wall(Rect2(240, 24, 12, 58))
	_add_wall(Rect2(370, 24, 12, 58))

func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_player() -> void:
	player = PlayerController.new()
	player.position = Vector2(70, 270)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)

func _build_metro() -> void:
	metro = Interactable.new()
	metro.interactable_id = "metro_entrance"
	metro.observation = "The metro stairs descend into a darkness that swallows the station lights."
	metro.one_shot = false
	metro.position = Vector2(560, 150)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 36.0
	collision.shape = shape
	metro.add_child(collision)
	metro.activated.connect(_on_metro_interacted)
	add_child(metro)

func _on_metro_interacted(_id: String) -> void:
	get_tree().change_scene_to_file("res://scenes/chapter_01_metro.tscn")

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(20, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.visible = false
	layer.add_child(status_label)

func _show_status(message: String) -> void:
	status_label.text = message
	status_label.visible = true
	status_timer = 3.0

func _build_kai_event() -> void:
	var trigger := Area2D.new()
	trigger.position = Vector2(340, 205)
	trigger.collision_layer = 0
	trigger.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 42.0
	collision.shape = shape
	trigger.add_child(collision)
	trigger.body_entered.connect(func(body: Node2D):
		if body == player and not kai_triggered:
			kai_triggered = true
			GameState.puzzle_flags["ch01_street_kai_sighting"] = true
			kai_flash = 2.2
			truck_pass = 1.15
	)
	add_child(trigger)

func _draw() -> void:
	# The street is a ground-plane diamond field, not a flat orthographic rectangle.
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	for row in range(-1, 12):
		for col in range(-1, 12):
			var center := Vector2(float(col * 64 + (row % 2) * 32), float(row * 32 + 16))
			var region := Rect2(0, 0, 64, 32)
			if center.y < 112.0:
				region = Rect2(128, 0, 64, 32)
			elif center.y > 144.0:
				region = Rect2(64, 0, 64, 32)
			draw_texture_rect_region(ISO_ATLAS, Rect2(center - Vector2(32, 16), Vector2(64, 32)), region)

	# Rear buildings: top diamonds and two visible vertical planes establish the 2.5D mass.
	draw_colored_polygon(PackedVector2Array([Vector2(100, 34), Vector2(184, 76), Vector2(100, 118), Vector2(16, 76)]), PALETTE.mid)
	draw_colored_polygon(PackedVector2Array([Vector2(16, 76), Vector2(100, 118), Vector2(100, 178), Vector2(16, 136)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(100, 118), Vector2(184, 76), Vector2(184, 136), Vector2(100, 178)]), PALETTE.deep)
	draw_polyline(PackedVector2Array([Vector2(100, 34), Vector2(184, 76), Vector2(100, 118), Vector2(16, 76), Vector2(100, 34)]), PALETTE.deep, 2.0)
	# Facade windows follow the two isometric planes.
	draw_colored_polygon(PackedVector2Array([Vector2(28, 82), Vector2(55, 96), Vector2(55, 119), Vector2(28, 105)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(66, 101), Vector2(91, 114), Vector2(91, 138), Vector2(66, 125)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(113, 111), Vector2(166, 85), Vector2(166, 106), Vector2(113, 132)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(113, 142), Vector2(166, 116), Vector2(166, 137), Vector2(113, 163)]), PALETTE.shadow)

	# OmniCorp block at the far end of the street.
	draw_colored_polygon(PackedVector2Array([Vector2(492, 22), Vector2(578, 65), Vector2(492, 108), Vector2(406, 65)]), PALETTE.mid)
	draw_colored_polygon(PackedVector2Array([Vector2(406, 65), Vector2(492, 108), Vector2(492, 166), Vector2(406, 123)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(492, 108), Vector2(578, 65), Vector2(578, 123), Vector2(492, 166)]), PALETTE.deep)
	for i in range(3):
		var wy := 78.0 + float(i * 23)
		draw_colored_polygon(PackedVector2Array([Vector2(500, wy), Vector2(558, wy - 29), Vector2(558, wy - 16), Vector2(500, wy + 13)]), PALETTE.shadow)
		draw_line(Vector2(508, wy + 2), Vector2(550, wy - 19), PALETTE.light, 1.0)

	# Generated atlas props: lamp, modular doorway, bin and parked compact sedan.

	# Metro stairwell: a recessed isometric well with descending hard-edged steps.
	draw_colored_polygon(PackedVector2Array([Vector2(500, 124), Vector2(590, 169), Vector2(500, 214), Vector2(410, 169)]), PALETTE.deep)
	draw_colored_polygon(PackedVector2Array([Vector2(420, 169), Vector2(500, 209), Vector2(500, 224), Vector2(420, 184)]), PALETTE.shadow)
	draw_colored_polygon(PackedVector2Array([Vector2(500, 209), Vector2(580, 169), Vector2(580, 184), Vector2(500, 224)]), PALETTE.shadow)
	for i in range(4):
		var sy := 148.0 + float(i * 12)
		draw_line(Vector2(438, sy + 21), Vector2(500, sy + 52), PALETTE.mid, 2.0)
		draw_line(Vector2(500, sy + 52), Vector2(562, sy + 21), PALETTE.mid, 2.0)

	# Drain, crosswalk fragments and sparse debris sit on the road plane.
	draw_colored_polygon(PackedVector2Array([Vector2(250, 278), Vector2(286, 296), Vector2(250, 314), Vector2(214, 296)]), PALETTE.shadow)
	for i in range(5):
		draw_line(Vector2(226 + i * 9, 292 + i * 2), Vector2(226 + i * 9, 300 + i * 2), PALETTE.deep, 1.0)
	for i in range(4):
		var mark := Vector2(475 + float(i * 25), 290 + float(i * 12))
		draw_colored_polygon(PackedVector2Array([mark, mark + Vector2(18, 9), mark + Vector2(10, 14), mark + Vector2(-8, 5)]), PALETTE.light)

	# Rain remains sparse and pixel-sized; the palette pass quantizes every pixel.
	for i in range(32):
		var x := float((i * 71 + 19) % 620 + 10)
		var y := fposmod(float((i * 53) % 360) + ambient_time * (38.0 + float(i % 7) * 4.0), 360.0)
		draw_line(Vector2(x, y), Vector2(x - 2, y + 5), PALETTE.light, 1.0)

	# Kai's glimpse and the passing vehicle retain their original story timing.
	if kai_flash > 0.0 and truck_pass <= 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(330, 186), Vector2(342, 180), Vector2(350, 184), Vector2(338, 190)]), PALETTE.deep)
		draw_colored_polygon(PackedVector2Array([Vector2(330, 165), Vector2(340, 160), Vector2(350, 165), Vector2(340, 170)]), PALETTE.shadow)
		draw_rect(Rect2(337, 163, 3, 2), PALETTE.light)
	if truck_pass > 0.0:
		var truck_x := lerpf(-190.0, 660.0, 1.0 - truck_pass / 1.15)
		draw_colored_polygon(PackedVector2Array([Vector2(truck_x, 178), Vector2(truck_x + 96, 130), Vector2(truck_x + 150, 157), Vector2(truck_x + 54, 205)]), PALETTE.mid)
		draw_colored_polygon(PackedVector2Array([Vector2(truck_x, 178), Vector2(truck_x + 54, 205), Vector2(truck_x + 54, 236), Vector2(truck_x, 209)]), PALETTE.shadow)
		draw_colored_polygon(PackedVector2Array([Vector2(truck_x + 54, 205), Vector2(truck_x + 150, 157), Vector2(truck_x + 150, 188), Vector2(truck_x + 54, 236)]), PALETTE.deep)
		draw_colored_polygon(PackedVector2Array([Vector2(truck_x + 70, 190), Vector2(truck_x + 126, 162), Vector2(truck_x + 126, 180), Vector2(truck_x + 70, 208)]), PALETTE.light)

	draw_polyline(PackedVector2Array([Vector2(18, 18), Vector2(320, 8), Vector2(622, 18), Vector2(622, 340), Vector2(320, 350), Vector2(18, 340), Vector2(18, 18)]), Color(PALETTE.light, 0.22), 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(34, 48), "NEW-VERON / C-4 DISTRICT", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.light)
	draw_string(ThemeDB.fallback_font, Vector2(34, 62), "07:24  /  RAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.mid)

func _build_iso_props() -> void:
	# Sprite origins are their ground-contact points; the parent Y-sort orders them against Alex.
	_add_iso_sprite(Rect2(320, 0, 48, 112), Vector2(229, 167))
	_add_iso_sprite(Rect2(0, 128, 64, 112), Vector2(54, 164))
	_add_iso_sprite(Rect2(368, 0, 48, 64), Vector2(306, 282))
	_add_iso_sprite(Rect2(416, 0, 96, 80), Vector2(412, 302))

func _add_iso_sprite(region: Rect2, foot_anchor: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = ISO_ATLAS
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.centered = false
	sprite.offset = Vector2(-region.size.x * 0.5, -region.size.y)
	sprite.position = foot_anchor
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
