extends RefCounted
## Sprite origins are floor contacts. Source rectangles skip sheet borders and legends.
const D := Color("#253237")
const S := Color("#5C6B73")
const M := Color("#9DB4C0")
const L := Color("#D8E2DC")
const ROOT := "res://insomnia_hollow_city_assets_godot48/assets/"
const PLATES := [ROOT+"world_concepts/concept_levels_5_to_8.png", ROOT+"world_concepts/concept_levels_1_to_4.png", ROOT+"world_concepts/concept_levels_9_to_12.png"]
const SHEET := ROOT+"master_sheets/sheet_core_assets_transparent.png"
const PROPS := {
 "desk":Rect2(507,520,152,104),"chair":Rect2(779,541,98,85),"drawer":Rect2(681,519,81,103),
 "lamp":Rect2(499,303,128,151),"booth":Rect2(640,334,90,119),"car":Rect2(264,335,233,119),
 "bins":Rect2(747,366,110,88),"boxes":Rect2(865,362,122,92),"stairs":Rect2(667,72,166,149),
 "clinic":Rect2(15,238,259,215),"wall":Rect2(521,76,131,144)
}
static var _texture_cache: Dictionary = {}
static func _texture(path: String) -> Texture2D:
	if not _texture_cache.has(path):
		_texture_cache[path] = load(path) as Texture2D
	return _texture_cache[path] as Texture2D

static func prop(c:CanvasItem, kind:String, x:float,y:float,w:float) -> void:
	var sheet: Texture2D = _texture(SHEET)
	if sheet == null or not PROPS.has(kind):
		return
	var r:Rect2 = PROPS[kind]
	var h := roundf(w*r.size.y/r.size.x)
	c.draw_texture_rect_region(sheet,Rect2(roundf(x-w/2),y-h,w,h),Rect2(r.position*sheet.get_size()/Vector2(1024,700),r.size*sheet.get_size()/Vector2(1024,700)))

static func vista(c:CanvasItem,id:int, height:float=360) -> void:
	if id < 1 or id > 12:
		return
	var t:Texture2D = _texture(PLATES[floori((id-1)/4.0)])
	if t == null:
		return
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
	var floor_bounds := Rect2(0, h+7, 640, 360-h-7)
	var surface := NeoVironWorld.material_for(c)
	c.draw_rect(Rect2(0,0,640,h+7 if NeoVironWorld.has_ground(c, floor_bounds, surface) else 360),S)
	vista(c,view,h)
	# Recessed window bank between two returns built from the supplied 2:1 wall atlas.
	var masonry := int([0,0,5,1,3,6,2,0,5,4,7,1,6][view])
	var bays := 1 if view in [6,12,2] else 2
	for x in range(0,641,128):
		c.draw_rect(Rect2(x-3,0,6,h),D)
		c.draw_rect(Rect2(x+3,0,1,h),M)
	c.draw_rect(Rect2(0,h-5,640,12),D)
	c.draw_rect(Rect2(0,h-5,640,1),M)
	for side in 2:
		var tex := _texture("res://neo_viron/tiles/iso32_reverse.png" if side==0 else "res://neo_viron/tiles/iso32.png")
		for bay in bays:
			var x := bay*64 if side==0 else 576-bay*64
			var bottom := h+7-bay*32
			for y in range(-64+posmod(bottom,32),bottom-63,32):
				c.draw_texture_rect_region(tex,Rect2(x,y,64,64),Rect2((masonry%4)*64,128+64*floori(masonry/4.0),64,64))
	NeoVironWorld.floor_region(c, Rect2(0, h+7, 640, 360-h-7), NeoVironWorld.material_for(c))

# Draw the supplied character atlas instead of the legacy geometric silhouette.
static var _cast_cache: Dictionary = {}
static func person(c:CanvasItem, at:Vector2, role:String, flip:bool=false) -> void:
	var actor: String = {"Guard":"HollowLong", "Hollow":"Hollow"}.get(role, role)
	if actor not in ["Alex", "Kai", "Maya", "Vance", "Cross", "Marcus", "Hollow", "HollowLong"]:
		actor = "Hollow"
	if not _cast_cache.has(actor):
		_cast_cache[actor] = load("res://insomnia_cast/detail/" + actor + ".tres") as SpriteFrames
	var frames: SpriteFrames = _cast_cache[actor]
	if frames == null:
		return
	var count := frames.get_frame_count("idle")
	var frame := int(Time.get_ticks_msec()*0.001*frames.get_animation_speed("idle")+at.x) % count
	var texture: Texture2D = frames.get_frame_texture("idle", frame)
	c.draw_set_transform(at.round(), 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	c.draw_texture_rect(texture, Rect2(-28.8, -55.2, 57.6, 57.6), false)
	c.draw_set_transform(Vector2.ZERO)

static func street(c:CanvasItem, view:int, h:int) -> void:
	vista(c,view,h)
	if not NeoVironWorld.has_ground(c, Rect2(0, h, 640, 36), "paving"):
		c.draw_rect(Rect2(0,h,640,36),S)
	if not NeoVironWorld.has_ground(c, Rect2(0, h+43, 640, 360-h-43), "wet"):
		c.draw_rect(Rect2(0,h+43,640,360-h-43),S)
	NeoVironWorld.floor_region(c, Rect2(0, h, 640, 36), "paving")
	c.draw_rect(Rect2(0,h+36,640,7),D)
	NeoVironWorld.floor_region(c, Rect2(0, h+43, 640, 360-h-43), "wet")
	for x in range(-90,640,122):
		c.draw_rect(Rect2(x,315,64,2),M)

const NEO_PROP_BOUNDS := {
	"Files0": Rect2(75, 21, 106, 224),
	"Files1": Rect2(62, 21, 132, 224),
	"Panel0": Rect2(81, 110, 93, 135),
	"Panel1": Rect2(62, 110, 131, 135),
	"Security0": Rect2(67, 22, 121, 223),
	"Security1": Rect2(68, 25, 153, 220),
	"Case0": Rect2(47, 136, 161, 109),
	"Case1": Rect2(49, 96, 157, 149),
	"Computer0": Rect2(50, 78, 155, 167),
	"Computer1": Rect2(52, 78, 152, 167),
	"Locker0": Rect2(82, 13, 92, 232),
	"Locker1": Rect2(65, 13, 125, 232),
	"StreetLamp0": Rect2(81, 62, 93, 183),
	"StreetLamp1": Rect2(95, 62, 96, 183),
	"Dossier0": Rect2(52, 143, 152, 102),
	"Dossier1": Rect2(24, 141, 208, 104)
}

static func asset_prop(c: CanvasItem, kind: String, foot: Vector2, width: float, alternate: bool = false) -> void:
	var key := kind + ("1" if alternate else "0")
	if not NEO_PROP_BOUNDS.has(key):
		return
	var tex := NeoVironWorld.texture("res://neo_viron/props/" + key + ".png")
	if tex == null:
		return
	var region: Rect2 = NEO_PROP_BOUNDS[key]
	var height := roundf(width * region.size.y / region.size.x)
	c.draw_texture_rect_region(tex, Rect2(roundf(foot.x - width * 0.5), roundf(foot.y - height), width, height), region)

# Promote painted props into foot-anchored nodes without changing quest targets.
static func stage_asset(parent: Node2D, node_name: String, kind: String, foot: Vector2, width: float, footprint: Vector2, stages: Array[int]) -> Node2D:
	var key := kind + "0"
	var region: Rect2 = NEO_PROP_BOUNDS[key]
	var item := NeoVironWorld.prop_sprite(parent, node_name, "res://neo_viron/props/" + key + ".png", foot, width, footprint, region)
	if item != null:
		item.set_meta("neo_prop_stages", stages)
		item.set_meta("neo_prop_kind", kind)
		item.set_meta("neo_prop_width", width)
		item.set_meta("neo_prop_alt", false)
	return item

static func stage_asset_frame(item: Node2D, alternate: bool) -> void:
	if item == null or bool(item.get_meta("neo_prop_alt", false)) == alternate:
		return
	var key := str(item.get_meta("neo_prop_kind")) + ("1" if alternate else "0")
	var tex := NeoVironWorld.texture("res://neo_viron/props/" + key + ".png")
	if tex == null:
		return
	var region: Rect2 = NEO_PROP_BOUNDS[key]
	var sprite := item.get_child(0) as Sprite2D
	sprite.texture = tex
	sprite.region_rect = region
	sprite.scale = Vector2.ONE * (float(item.get_meta("neo_prop_width")) / region.size.x)
	sprite.position.y = -region.size.y * sprite.scale.y * 0.5
	item.set_meta("neo_prop_alt", alternate)
