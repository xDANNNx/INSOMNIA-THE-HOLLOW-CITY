extends RefCounted

const INK := Color("#0B131E")
const BLUE := Color("#1C3144")
const STEEL := Color("#4A707A")
const ICE := Color("#94B0B7")
# Style, window placement, cladding pitch, local identifier.
const ROOMS := {
	"01_apartment":["home","01110",12,"C-4"],
	"01_metro":["rail","11001",24,"02"],
	"01_omnicorp":["office","11111",32,"OMNI"],
	"01_clinic":["medical","10011",16,"CROSS"],
	"01_brawl":["port","00101",8,"PIER 3"],
	"01_fire":["block","10111",14,"C-4"],
	"02_basement":["utility","00010",8,"B / 02"],
	"02_omnicorp":["vault","01010",16,"A-17"],
	"03_metro":["rail","00110",8,"FREIGHT"],
	"03_police_interview":["vault","00100",24,"V / 04"],
	"03_office":["office","01111",32,"COMPLIANCE"],
	"04_safehouse":["home","11000",12,"CROSS"],
	"04_hospital_basement":["medical","10101",16,"WARD B"],
	"05_hunting_ghosts":["block","01001",14,"CURFEW"],
	"06_betrayal_pit":["port","10001",8,"PIT"],
	"07_ascending_hell":["office","11011",32,"OMNI"],
	"08_mirror_fracture":["utility","01110",16,"04:59"]
}

static func box(c: CanvasItem,x: float,y: float,w: float,h: float,color: Color) -> void:
	c.draw_rect(Rect2(x,y,w,h),color)

static func wall(c: CanvasItem,h: int,view: int) -> void:
	var key: String = str(c.get_script().resource_path).get_file().get_basename().trim_prefix("chapter_") as String
	var spec: Array = ROOMS.get(key,["office","01110",16,""])
	var kind: String = spec[0]
	if key == "05_hunting_ghosts" and view != 5:
		kind = "rail" if view == 2 else "utility" if view == 9 else "port"
	var pitch: int = spec[2]
	var industrial := kind in ["utility","port","rail"]
	var base := STEEL if kind in ["medical","office"] else BLUE
	for i in 10:
		var x := i*64
		var slope := -.5 if i%2==0 else .5
		var foot := h if i%2==0 else h-32
		c.draw_set_transform_matrix(Transform2D(Vector2(1,slope),Vector2.DOWN,Vector2(x,foot)))
		var face := base if slope<0 else BLUE if base==STEEL else INK
		var trim := STEEL if slope<0 else BLUE
		box(c,0,-h,64,h,face)
		if kind in ["home","block","medical"]:
			for r in range(0,h,9):
				box(c,0,-r,64,1,INK if slope<0 else BLUE)
				for j in range((r%2)*12,64,24):
					box(c,j,-r-8,1,8,INK if slope<0 else BLUE)
		else:
			for j in range(0,64,pitch):
				box(c,j,-h,2,h,INK)
				box(c,j+2,-h,1,h,trim)
				for y in range(12,h,28):
					box(c,j+4,-y,2,2,trim)
		if spec[1][i/2] == "1" and h>60:
			var top := -h+7
			var high := h-32
			box(c,5,top-3,54,high+7,INK)
			box(c,7,top,50,high,STEEL)
			box(c,9,top+2,46,high-4,INK)
			# Glazed units reveal the next block in silhouette.
			for j in 4:
				var roof := -26-(i*31+j*19+view*17)%(high-5)
				box(c,10+j*11,roof,11,-26-roof,BLUE)
				for y in range(roof+3,-29,6):
					if (y+j+i)%5<2:
						box(c,12+j*11,y,3,2,STEEL)
			if industrial or kind=="vault":
				for y in range(top+5,-25,8):
					box(c,8,y,48,2,BLUE)
			box(c,30,top,3,high,INK)
			box(c,8,-44,48,3,INK)
			box(c,4,-23,56,3,trim)
			box(c,4,-23,56,1,ICE if slope<0 else STEEL)
		elif industrial:
			for j in [7,19]:
				box(c,j,-h,9,h,INK)
				box(c,j+2,-h,5,h,BLUE)
				box(c,j+2,-h,1,h,STEEL)
				for y in range(16,h,34):
					box(c,j-1,-y,11,4,STEEL)
					box(c,j-1,-y+2,11,2,BLUE)
			box(c,35,-55,24,40,INK)
			box(c,37,-53,20,36,STEEL)
			for y in range(21,48,4):
				box(c,40,-y,14,2,BLUE)
		box(c,0,-8,64,8,INK)
		box(c,0,-8,64,1,STEEL)
		box(c,0,-h,3,h,INK)
		c.draw_set_transform_matrix(Transform2D.IDENTITY)
		if i%2==0:
			# A continuous supporting plinth meets the walkable surface.
			c.draw_colored_polygon(PackedVector2Array([Vector2(x,h),Vector2(x+64,h-32),Vector2(x+128,h)]),BLUE)
			for n in range(4,60,8):
				c.draw_line(Vector2(x+n,h-n*.5),Vector2(x+n*2,h),INK)
		if i in [1,7] and h>90:
			box(c,x-12,foot-52,25,5,INK)
			box(c,x-10,foot-50,21,2,ICE)
	box(c,0,h,640,5,INK)
	box(c,0,h,640,1,STEEL)
	if kind in ["rail","port","utility"]:
		for x in range(0,640,16):
			c.draw_line(Vector2(x,h+1),Vector2(x+6,h+4),STEEL,3)
	if kind=="medical":
		box(c,307,h-80,26,8,ICE)
		box(c,316,h-89,8,26,ICE)

static func furniture(c: CanvasItem) -> void:
	# Bed axes are both projected at 2:1, including the raised headboard.
	var origin := Vector2(224,133)
	var u := Vector2(1,.5)
	var v := Vector2(1,-.5)
	c.draw_set_transform_matrix(Transform2D(v,Vector2.DOWN,origin))
	box(c,0,-60,58,69,INK)
	for j in range(3,56,7):
		box(c,j,-57,5,52,BLUE)
		box(c,j,-57,1,52,STEEL)
	box(c,0,-60,58,2,ICE)
	c.draw_set_transform_matrix(Transform2D(u,Vector2.DOWN,origin))
	box(c,0,0,94,14,INK)
	box(c,0,1,94,7,BLUE)
	box(c,0,1,94,1,STEEL)
	c.draw_set_transform_matrix(Transform2D(v,Vector2.DOWN,origin+94*u))
	box(c,0,0,58,14,BLUE)
	box(c,0,0,58,2,STEEL)
	c.draw_set_transform_matrix(Transform2D(u,v,origin))
	box(c,0,0,94,58,STEEL)
	box(c,2,8,20,42,BLUE)
	box(c,3,10,16,38,ICE)
	box(c,27,0,66,58,BLUE)
	for j in range(29,92,7):
		box(c,j,1,2,56,STEEL)
	box(c,27,0,6,58,ICE)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

