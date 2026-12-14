extends Node2D
class_name IsoWorldKit
## Shared hard-edged 2.5D environment dressing for the eight-chapter campaign.
const L := Color("#94B0B7")
const M := Color("#4A707A")
const S := Color("#1C3144")
const D := Color("#0B131E")
var theme_id := "city"
var clock := 0.0

static func install(parent: Node, theme: String = "city") -> void:
	var layer := IsoWorldKit.new()
	layer.name = "IsometricWorldArt"
	layer.theme_id = theme
	parent.add_child(layer)

func _process(delta: float) -> void:
	clock += delta
	if theme_id in ["street", "metro", "sewer", "ghosts", "mirror"]:
		queue_redraw()

func _draw() -> void:
	_floor()
	match theme_id:
		"street", "financial_district", "car_chase": _city()
		"metro": _metro()
		"office", "omnicorp", "police_interview": _office()
		"apartment", "safehouse": _home()
		"clinic", "hospital": _clinic()
		"basement", "sewer": _underground()
		"fire", "brawl", "betrayal": _ruins()
		"rooftop", "ascending_hell": _vertical()
		"ghosts", "mirror": _surreal()
		_: _city()
	draw_line(Vector2(18, 18), Vector2(622, 18), Color(M, 0.25), 1.0)

func _floor() -> void:
	for row in range(1, 11):
		for col in range(-1, 12):
			var p := Vector2(float(col * 64 + (row % 2) * 32), float(row * 32 + 16))
			var d := PackedVector2Array([p + Vector2(0,-16), p + Vector2(32,0), p + Vector2(0,16), p + Vector2(-32,0), p + Vector2(0,-16)])
			draw_polyline(d, Color(L if (row + col) % 3 == 0 else M, 0.12), 1.0)

func _city() -> void:
	_building(Vector2(82,76), Vector2(122,58), 76)
	_building(Vector2(526,82), Vector2(132,62), 68)
	_lamp(Vector2(158,244))
	_lamp(Vector2(492,252))
	_car(Vector2(328,286))
	for x in range(32, 620, 96):
		draw_line(Vector2(x,176), Vector2(x+28,190), Color(L,0.28), 2.0)

func _metro() -> void:
	for x in [92.0,238.0,410.0,554.0]:
		_box(Vector2(x,136),Vector2(22,22),116,S,D,M)
		draw_rect(Rect2(x-8,30,16,4),L)
	draw_rect(Rect2(28,198,584,8),D)
	draw_rect(Rect2(28,214,584,3),M)
	for x in range(36,610,28):
		draw_line(Vector2(x,204),Vector2(x+5,216),S,3.0)
	_box(Vector2(370 + sin(clock*0.25)*3.0,166),Vector2(236,52),42,M,D,L)
	for i in range(4):
		_box(Vector2(286+i*54,150),Vector2(34,20),2,S,D,M)

func _office() -> void:
	for p in [Vector2(112,180),Vector2(284,182),Vector2(458,178)]:
		_box(p,Vector2(92,42),18,S,D,M)
		_box(p+Vector2(0,-25),Vector2(28,20),3,M,D,L)
	_building(Vector2(526,68),Vector2(124,58),52)
	for x in [84.0,252.0,420.0,588.0]:
		draw_rect(Rect2(x,28,3,154),Color(M,0.45))

func _home() -> void:
	_box(Vector2(160,112),Vector2(124,66),24,S,D,M)
	_box(Vector2(470,106),Vector2(100,58),22,S,D,M)
	_box(Vector2(190,250),Vector2(88,44),16,M,D,L)
	_box(Vector2(468,250),Vector2(78,42),14,S,D,M)
	draw_rect(Rect2(300,82,3,104),Color(L,0.4))
	draw_rect(Rect2(312,82,3,104),Color(L,0.22))

func _clinic() -> void:
	_building(Vector2(320,84),Vector2(220,94),72)
	draw_rect(Rect2(296,56,48,5),M)
	draw_rect(Rect2(317,35,6,48),M)
	for x in [104.0,510.0]:
		_box(Vector2(x,236),Vector2(92,40),12,S,D,M)
		draw_rect(Rect2(x-25,212,50,18),Color(M,0.75))
		draw_line(Vector2(x-38,235),Vector2(x-38,258),L,2.0)

func _underground() -> void:
	for y in [62.0,86.0,110.0]:
		draw_line(Vector2(34,y),Vector2(606,y),M,4.0)
		draw_line(Vector2(34,y+5),Vector2(606,y+5),D,2.0)
	for x in [92.0,280.0,468.0]:
		_box(Vector2(x,250),Vector2(74,48),30,S,D,M)
	if theme_id == "sewer":
		draw_rect(Rect2(28,278,584,22),D)
		for x in range(36,610,32):
			draw_line(Vector2(x,282),Vector2(x+18,296),Color(M,0.55),1.0)

func _ruins() -> void:
	_building(Vector2(132,94),Vector2(144,72),74)
	_building(Vector2(516,110),Vector2(132,70),62)
	for i in range(8):
		var x := float(54+i*72)
		draw_line(Vector2(x,190),Vector2(x+14,212+float(i%3)*5),M,2.0)
	_box(Vector2(240,272),Vector2(44,28),20,S,D,M)
	_box(Vector2(390,272),Vector2(44,28),20,S,D,M)

func _vertical() -> void:
	for i in range(6):
		var x := float(42+i*108)
		_building(Vector2(x,80+float(i%2)*20),Vector2(72,48),100+(i%3)*22)
	draw_rect(Rect2(0,292,640,5),M)
	for x in range(12,640,42):
		draw_rect(Rect2(x,286,14,4),L)

func _surreal() -> void:
	for i in range(9):
		var x := float(40+i*70)
		var y := 70.0+sin(clock*0.8+i)*8.0
		var shard := PackedVector2Array([Vector2(x,y+36),Vector2(x+12,y-12),Vector2(x+24,y+36)])
		draw_colored_polygon(shard,Color(M,0.48))
		draw_polyline(PackedVector2Array([shard[0],shard[1],shard[2]]),Color(L,0.7),1.0)
	for i in range(24):
		var px := fposmod(float(i*83)+clock*(8.0+float(i%4)*3.0),640.0)
		var py := fposmod(float(i*47),280.0)+36.0
		draw_rect(Rect2(px,py,1,2),Color(L,0.55))

func _building(c: Vector2, f: Vector2, h: float) -> void:
	var half := f*0.5
	var a := c+Vector2(0,-half.y)
	var b := c+Vector2(half.x,0)
	var d := c+Vector2(-half.x,0)
	var e := c+Vector2(0,half.y)
	draw_colored_polygon(PackedVector2Array([d,e,e+Vector2(0,h),d+Vector2(0,h)]),S)
	draw_colored_polygon(PackedVector2Array([e,b,b+Vector2(0,h),e+Vector2(0,h)]),D)
	draw_colored_polygon(PackedVector2Array([a,b,e,d]),M)
	draw_polyline(PackedVector2Array([a,b,e,d,a]),D,2.0)
	for row in range(2):
		for col in range(2):
			var wx := c.x-half.x*0.52+col*half.x*0.56
			var wy := c.y+8+row*22
			draw_rect(Rect2(wx,wy,10,14),D)
			draw_rect(Rect2(wx+2,wy+2,3,3),Color(L,0.55))

func _box(c: Vector2, f: Vector2, h: float, top: Color, side: Color, edge: Color) -> void:
	var a := c+Vector2(0,-f.y*0.5)
	var b := c+Vector2(f.x*0.5,0)
	var e := c+Vector2(0,f.y*0.5)
	var d := c+Vector2(-f.x*0.5,0)
	draw_colored_polygon(PackedVector2Array([d,e,e+Vector2(0,h),d+Vector2(0,h)]),side)
	draw_colored_polygon(PackedVector2Array([e,b,b+Vector2(0,h),e+Vector2(0,h)]),D)
	draw_colored_polygon(PackedVector2Array([a,b,e,d]),top)
	draw_polyline(PackedVector2Array([a,b,e,d,a]),edge,1.0)

func _lamp(p: Vector2) -> void:
	draw_line(p,p+Vector2(0,-68),D,4.0)
	draw_line(p+Vector2(0,-68),p+Vector2(18,-68),M,3.0)
	draw_rect(Rect2(p.x+12,p.y-72,12,5),L)

func _car(p: Vector2) -> void:
	_box(p,Vector2(72,34),15,M,D,L)
	_box(p+Vector2(0,-8),Vector2(38,24),10,S,D,M)
	draw_rect(Rect2(p.x-24,p.y+8,8,5),D)
	draw_rect(Rect2(p.x+16,p.y+8,8,5),D)
