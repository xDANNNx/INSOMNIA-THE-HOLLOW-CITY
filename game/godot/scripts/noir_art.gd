extends RefCounted
## Sprite origins are floor contacts. Source rectangles skip sheet borders and legends.
const D := Color("#0B131E")
const S := Color("#1C3144")
const M := Color("#4A707A")
const L := Color("#94B0B7")
const ROOT := "res://insomnia_hollow_city_assets_godot48/assets/"
const PLATES := [ROOT+"world_concepts/concept_levels_5_to_8.png", ROOT+"world_concepts/concept_levels_1_to_4.png", ROOT+"world_concepts/concept_levels_9_to_12.png"]
const SHEET := ROOT+"master_sheets/sheet_core_assets_transparent.png"
# Resolve imported textures only after the editor has completed its first import.
static var _texture_cache: Dictionary = {}

static func _texture(path: String) -> Texture2D:
	if not _texture_cache.has(path):
		_texture_cache[path] = load(path) as Texture2D
	return _texture_cache[path] as Texture2D

const PROPS := {
 "desk":Rect2(507,520,152,104),"chair":Rect2(779,541,98,85),"drawer":Rect2(681,519,81,103),
 "lamp":Rect2(499,303,128,151),"booth":Rect2(640,334,90,119),"car":Rect2(264,335,233,119),
 "bins":Rect2(747,366,110,88),"boxes":Rect2(865,362,122,92),"stairs":Rect2(667,72,166,149),
 "clinic":Rect2(15,238,259,215),"wall":Rect2(521,76,131,144)
}
static func prop(c:CanvasItem, kind:String, x:float,y:float,w:float) -> void:
	var sheet: Texture2D = _texture(SHEET)
	var r:Rect2 = PROPS[kind]
	var h := roundf(w*r.size.y/r.size.x)
	c.draw_texture_rect_region(sheet,Rect2(roundf(x-w/2),y-h,w,h),Rect2(r.position*sheet.get_size()/Vector2(1024,700),r.size*sheet.get_size()/Vector2(1024,700)))

static func vista(c:CanvasItem,id:int, height:float=360) -> void:
	var t:Texture2D = _texture(PLATES[floori((id-1)/4.0)])
	var i := (id-1)%4
	var sz := t.get_size()
	var r := Rect2(Vector2(0.016+0.5*(i%2),0.06+0.5*floorf(i/2.0))*sz,sz*Vector2(0.468,0.416))
	if height < 360:
		r.position.y += r.size.y*(1-height/360)*0.56
		r.size.y *= height/360
	c.draw_texture_rect_region(t,Rect2(0,0,640,height),r)

static func sign_at(c:CanvasItem,pos:Vector2,title:String) -> void:
	var w := ceilf(ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x)+14
	var x := clampf(pos.x-roundf(w/2),3,637-w)
	c.draw_rect(Rect2(x,pos.y-15,w,18),D)
	c.draw_rect(Rect2(x,pos.y-15,2,18),L)
	c.draw_string(ThemeDB.fallback_font,Vector2(x+7,pos.y-2),title,HORIZONTAL_ALIGNMENT_LEFT,-1,10,L)

static func room(c:CanvasItem,view:int,h:int) -> void:
	c.draw_rect(Rect2(0,0,640,360),S)
	vista(c,view,h)
	# Backlit mullions and a recessed sill.
	for x in range(0,641,128):
		c.draw_rect(Rect2(x-4,0,8,h),D)
		c.draw_rect(Rect2(x+4,0,1,h),M)
	c.draw_rect(Rect2(0,h-5,640,12),D)
	c.draw_rect(Rect2(0,h-5,640,1),M)
	for i in range(4):
		var x := 8+i*128
		c.draw_colored_polygon(PackedVector2Array([Vector2(x,h+7),Vector2(x+110,h+7),Vector2(x-45,h+84),Vector2(x-155,h+84)]),M)
	for y in range(h+7,360,12):
		c.draw_line(Vector2(0,y),Vector2(640,y),D)
		for x in range((y*17)%81,640,81):
			c.draw_line(Vector2(x,y),Vector2(x-24,y+12),D)
	for i in range(145):
		c.draw_rect(Rect2((i*197)%638,h+9+(i*97)%(346-h),1+i%3,1),D)

static func person(c:CanvasItem,at:Vector2,role:String,flip:bool=false) -> void:
	c.draw_set_transform(at.round(),0,Vector2(-1 if flip else 1,1))
	var coat := L if role in ["Maya","Cross"] else M if role in ["Vance","Marcus","Guard"] else S
	c.draw_colored_polygon(PackedVector2Array([Vector2(-10,0),Vector2(0,-4),Vector2(19,-3),Vector2(7,3)]),D)
	for x in [-6,2]:
		c.draw_rect(Rect2(x,-19,5,19),D)
		c.draw_rect(Rect2(x,-13,2,10),M)
		c.draw_rect(Rect2(x,-2,8,3),D)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-11,-9),Vector2(-9,-33),Vector2(-3,-37),Vector2(6,-36),Vector2(10,-31),Vector2(10,-10)]),D)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-9,-12),Vector2(-8,-32),Vector2(-3,-35),Vector2(2,-29),Vector2(6,-35),Vector2(8,-31),Vector2(9,-12)]),coat)
	c.draw_line(Vector2(-8,-31),Vector2(-4,-35),L,2)
	c.draw_rect(Rect2(-6,-28,2,15),S)
	c.draw_rect(Rect2(1,-27,2,15),D)
	c.draw_rect(Rect2(5,-29,3,2),L)
	var phase := Time.get_ticks_msec()*0.001+at.x*0.013
	var idle: bool = SettingsManager.get_setting("ambient_effects",true)
	var lift := -1 if idle and sin(phase*2.7)>0.4 else 0
	c.draw_set_transform(at.round()+Vector2(0,lift),0,Vector2(-1 if flip else 1,1))
	c.draw_rect(Rect2(-6,-47,12,12),D)
	c.draw_rect(Rect2(-3,-43,9,7),M)
	c.draw_rect(Rect2(2,-43,5,5),L)
	if not idle or fmod(phase,4.8)>0.14:
		c.draw_rect(Rect2(3,-42,2,1),D)
	c.draw_rect(Rect2(-4,-47,9,1),M)
	match role:
		"Guard","Vance":
			c.draw_rect(Rect2(-7,-48,13,5),S)
			c.draw_rect(Rect2(-6,-45,16,2),D)
			c.draw_rect(Rect2(2,-47,3,2),L)
		"Maya":
			c.draw_rect(Rect2(-6,-45,5,15),D)
			c.draw_rect(Rect2(-6,-43,1,11),M)
		"Kai":
			c.draw_rect(Rect2(-5,-36,13,3),L)
			c.draw_rect(Rect2(-9,-31,2,13),M)
		"Marcus","Cross":
			c.draw_rect(Rect2(-5,-47,10,3),L)
			c.draw_rect(Rect2(0,-42,7,2),D)
	c.draw_set_transform(Vector2.ZERO)

static func street(c:CanvasItem, view:int, h:int) -> void:
	vista(c,view,h)
	c.draw_rect(Rect2(0,h,640,360-h),S)
	# Raised paving and recessed storm drains.
	for row in 3:
		var y := h+row*12
		for x in range(-64+row*24,640,48):
			c.draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+46,y),Vector2(x+24,y+11),Vector2(x-22,y+11)]),M if (x+row)%7 else S)
	c.draw_rect(Rect2(0,h+36,640,7),D)
	for x in range(12,640,154):
		for j in 9:
			c.draw_rect(Rect2(x+j*3,h+44,2,4),D)
	for x in range(-90,640,122):
		c.draw_rect(Rect2(x,315,64,2),M)
	var rng := RandomNumberGenerator.new()
	rng.seed = view*731
	for i in 24:
		var x := rng.randi_range(0,639)
		var y := rng.randi_range(h+51,325)
		for j in 7:
			c.draw_rect(Rect2(x-j*3+rng.randi_range(-6,6),y+j,rng.randi_range(8,39),1),D)
		for j in 3:
			c.draw_rect(Rect2(x-j*4,y+j*2,rng.randi_range(2,14),1),M)
	for i in 300:
		c.draw_rect(Rect2(rng.randi_range(0,639),rng.randi_range(h,330),rng.randi_range(1,4),1),D if i%5 else M)
