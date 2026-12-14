extends RefCounted
class_name NeoVironWorld
## Material and depth helpers. All texture references resolve after initial import.
const ROOT := "res://neo_viron/tiles/surfaces/"
# Alpha bounds measured offline from the supplied PNGs; avoids GPU readback.
const PROP_BOUNDS := {
	"Wardrobe0.png": Rect2(61, 13, 133, 232),
	"Locker0.png": Rect2(82, 13, 92, 232),
	"prop_office_desk.png": Rect2(6, 6, 148, 139),
	"prop_armchair.png": Rect2(6, 6, 91, 104)
}
static var _cache: Dictionary = {}

static func material_for(canvas: Node) -> String:
	for child in canvas.get_children():
		if child is NeoVironGround and child.visible and not child.active_stages.is_empty():
			return child.surface
	var path := canvas.scene_file_path.to_lower()
	if "apartment" in path or "safehouse" in path:
		return "wood"
	if "police_interview" in path or "omnicorp" in path or "office" in path:
		return "carpet"
	if "metro" in path or "sewer" in path or "basement" in path:
		return "metal"
	if "hospital" in path:
		return "ceramic"
	if "street" in path or "clinic" in path or "fire" in path or "brawl" in path or "financial" in path or "alley" in path or "chase" in path:
		return "wet"
	return "concrete"

static func sound_material(scene: Node, at: Vector2) -> String:
	if scene == null:
		return "concrete"
	# Prefer actual TileData; later layers are overlays (e.g. the wash area).
	var layers := scene.get_children()
	layers.reverse()
	for child in layers:
		if child is NeoVironGround:
			var ground_surface: String = child.surface_at(at)
			if not ground_surface.is_empty():
				return {"ceramic":"concrete", "paving":"concrete", "industrial":"metal"}.get(ground_surface, ground_surface)
	# The wash area in the apartment is tile, not the timber of the living room.
	if "apartment" in scene.scene_file_path and Rect2(34, 136, 110, 80).has_point(at):
		return "concrete"
	var path := scene.scene_file_path
	if ("brawl" in path and at.y >= 151 and at.y < 187) or ("clinic" in path and at.y >= 159 and at.y < 195) or ("fire" in path and at.y >= 161 and at.y < 197):
		return "concrete"
	var material := material_for(scene)
	return {"ceramic":"concrete", "paving":"concrete", "industrial":"metal"}.get(material, material)

static func texture(path: String) -> Texture2D:
	if not _cache.has(path):
		var resource := load(path) as Texture2D
		if resource != null:
			_cache[path] = resource
	return _cache.get(path) as Texture2D

static func has_ground(canvas: Node, bounds: Rect2, material: String) -> bool:
	for child in canvas.get_children():
		if child is NeoVironGround and child.covers(bounds, material):
			return true
	return false

static func floor_region(canvas: CanvasItem, bounds: Rect2, material: String) -> void:
	if has_ground(canvas, bounds, material):
		return
	var clipped := bounds.intersection(Rect2(0, 0, 640, 360))
	if not clipped.has_area():
		return
	var tex := texture(ROOT + material + ".png")
	if tex != null:
		canvas.draw_texture_rect_region(tex, clipped, clipped)

static func prop_sprite(parent: Node2D, node_name: String, path: String, foot: Vector2, width: float, footprint: Vector2 = Vector2.ZERO, crop: Rect2 = Rect2()) -> Node2D:
	var tex := texture(path)
	if tex == null:
		return null
	var root: Node2D = StaticBody2D.new() if footprint.x > 0.0 and footprint.y > 0.0 else Node2D.new()
	root.name = node_name
	root.position = foot
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Trim transparent padding by using the actual opaque bounds as source region.
	var used: Rect2 = crop if crop.has_area() else PROP_BOUNDS.get(path.get_file(), Rect2(Vector2.ZERO, tex.get_size()))
	if used.has_area():
		sprite.region_enabled = true
		sprite.region_rect = used
	var size := sprite.region_rect.size if sprite.region_enabled else tex.get_size()
	sprite.scale = Vector2.ONE * (width / maxf(size.x, 1.0))
	sprite.position.y = -size.y * sprite.scale.y * 0.5
	root.add_child(sprite)
	if root is StaticBody2D:
		var half := footprint * 0.5
		var poly := PackedVector2Array([Vector2(-half.x, 0), Vector2(0, -half.y), Vector2(half.x, 0), Vector2(0, half.y)])
		var collision := CollisionPolygon2D.new()
		collision.name = "Footprint"
		collision.polygon = poly
		root.add_child(collision)
		var occluder := LightOccluder2D.new()
		occluder.name = "ShadowFootprint"
		occluder.occluder = OccluderPolygon2D.new()
		occluder.occluder.polygon = poly
		root.add_child(occluder)
	parent.add_child(root)
	return root

# Scene children are ready before their parent restores chapter progress.
static func sync_stage_ground(scene: Node, stage: int) -> void:
	for child in scene.get_children():
		if child is NeoVironGround and not child.active_stages.is_empty():
			child.visible = child.active_stages.has(stage)
		elif child is Node2D and child.has_meta("neo_prop_stages"):
			var active: bool = child.get_meta("neo_prop_stages").has(stage)
			child.visible = active
			if child is StaticBody2D:
				var collider := child.get_node_or_null("Footprint") as CollisionPolygon2D
				if collider != null:
					collider.set_deferred("disabled", not active)
			var occluder := child.get_node_or_null("ShadowFootprint") as LightOccluder2D
			if occluder != null:
				occluder.visible = active

static func has_stage_ground(scene: Node) -> bool:
	for child in scene.get_children():
		if child is NeoVironGround and child.visible and not child.active_stages.is_empty() and bool(child.get_meta("ground_ready", false)):
			return true
	return false

# Keep actors inside the actual 640 x 360 scene. These are screen-edge
# boundaries, not furniture footprints; existing interaction radii are unchanged.
static func install_scene_edges(scene: Node2D) -> void:
	var body := StaticBody2D.new()
	body.name = "WorldEdges"
	body.collision_layer = 1
	body.collision_mask = 0
	var edges: Array[Rect2] = [Rect2(-16, -16, 672, 16), Rect2(-16, 360, 672, 16), Rect2(-16, 0, 16, 360), Rect2(640, 0, 16, 360)]
	for edge in edges:
		var collider := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = edge.size
		collider.shape = shape
		collider.position = edge.get_center()
		body.add_child(collider)
	scene.add_child(body)
