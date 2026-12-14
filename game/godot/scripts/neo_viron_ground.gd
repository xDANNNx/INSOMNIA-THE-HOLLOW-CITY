extends TileMapLayer
class_name NeoVironGround
## One bounded, 2:1 isometric surface. Existing scene collision remains authoritative.
const MATERIALS := ["wet", "concrete", "ceramic", "metal", "wood", "carpet", "industrial", "paving"]
@export var bounds := Rect2(0, 136, 640, 224)
@export_enum("wet", "concrete", "ceramic", "metal", "wood", "carpet", "industrial", "paving") var surface: String = "concrete"

# Painted street artwork is already composed; use tiles for material lookup only.
@export var material_only: bool = false
@export var active_stages: PackedInt32Array = PackedInt32Array()

func _ready() -> void:
	var index := MATERIALS.find(surface)
	if tile_set == null or index < 0 or not bounds.has_area():
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if material_only:
		modulate = Color(1.0, 1.0, 1.0, 0.0)
	y_sort_enabled = false
	collision_enabled = false
	navigation_enabled = false
	# Keep the mask in world coordinates; chapter roots remain stationary.
	var clip := ShaderMaterial.new()
	clip.shader = load("res://scripts/neo_viron_ground_clip.gdshader") as Shader
	if clip.shader == null:
		return
	clip.set_shader_parameter("clip_origin", to_global(bounds.position))
	clip.set_shader_parameter("clip_end", to_global(bounds.end))
	material = clip
	# Base colour fills any transparent edge pixels in the original art.
	var base := Polygon2D.new()
	base.name = "SeamUnderlay"
	base.polygon = PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)])
	base.color = Color8(24, 37, 47)
	base.z_index = -1
	add_child(base)
	# Transform all four corners: an isometric map does not have rectangular map axes.
	var corners := [bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)]
	var low := Vector2i(2147483647, 2147483647)
	var high := Vector2i(-2147483647, -2147483647)
	for corner: Vector2 in corners:
		var cell := local_to_map(corner)
		low = Vector2i(mini(low.x, cell.x), mini(low.y, cell.y))
		high = Vector2i(maxi(high.x, cell.x), maxi(high.y, cell.y))
	var expanded := bounds.grow_individual(32, 16, 32, 16)
	for y in range(low.y - 3, high.y + 4):
		for x in range(low.x - 3, high.x + 4):
			var cell := Vector2i(x, y)
			if expanded.has_point(map_to_local(cell)):
				set_cell(cell, 0, Vector2i(index, 0))
	set_meta("ground_ready", not get_used_cells().is_empty())

func covers(region: Rect2, kind: String) -> bool:
	return not material_only and visible and bool(get_meta("ground_ready", false)) and surface == kind and bounds == region

func surface_at(world_point: Vector2) -> String:
	var point := to_local(world_point)
	if not visible or not bool(get_meta("ground_ready", false)) or not bounds.has_point(point):
		return ""
	var data := get_cell_tile_data(local_to_map(point))
	return String(data.get_custom_data("surface")) if data != null else ""
