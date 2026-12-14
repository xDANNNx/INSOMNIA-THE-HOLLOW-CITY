extends RefCounted
class_name NoirWorldTreatment
## Shared drawing helpers for the cold, 2:1 isometric chapter palette.
## Floors are drawn by their chapter before architecture and actors; there is no
## full-screen overlay that can cross walls, furniture, characters, or the HUD.

const TILE_SIZE := Vector2(128.0, 64.0)

static func install(target: Node) -> void:
	# Keep each chapter's art-direction registration without adding a global
	# CanvasItem. Floor and atmosphere belong to the owning scene's draw order.
	target.set_meta("noir_art_direction", "pixel_noir_isometric")


static func draw_iso_floor(
	canvas: CanvasItem,
	bounds: Rect2,
	surface: Color,
	seam: Color,
	tile_size: Vector2 = TILE_SIZE
) -> void:
	if bounds.size.x <= 0.0 or bounds.size.y <= 0.0 or tile_size.x <= 0.0 or tile_size.y <= 0.0:
		return

	canvas.draw_rect(bounds, surface)
	var half_width := tile_size.x * 0.5
	var half_height := tile_size.y * 0.5
	var first_row := floori(bounds.position.y / tile_size.y) - 1
	var last_row := ceili(bounds.end.y / tile_size.y) + 1
	var first_column := floori(bounds.position.x / tile_size.x) - 1
	var last_column := ceili(bounds.end.x / tile_size.x) + 1

	for row in range(first_row, last_row + 1):
		var stagger := float(posmod(row, 2)) * half_width
		for column in range(first_column, last_column + 1):
			var center := Vector2(float(column) * tile_size.x + stagger, float(row) * tile_size.y + half_height)
			var corners := PackedVector2Array([
				center + Vector2(0.0, -half_height),
				center + Vector2(half_width, 0.0),
				center + Vector2(0.0, half_height),
				center + Vector2(-half_width, 0.0)
			])
			for edge in range(corners.size()):
				var clipped := _clip_line(corners[edge], corners[(edge + 1) % corners.size()], bounds)
				if clipped.size() == 2:
					canvas.draw_line(clipped[0], clipped[1], seam, 1.0, false)


static func draw_asset_floor(
	canvas: CanvasItem,
	bounds: Rect2,
	texture: Texture2D,
	tile_size: Vector2 = Vector2(116.0, 80.0),
	base_color: Color = Color("#0B131E")
) -> void:
	if texture == null or bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
		return
	canvas.draw_rect(bounds, base_color)
	var x_step := tile_size.x * 0.5
	var y_step := tile_size.y * 0.5
	var row := 0
	var y := bounds.position.y - tile_size.y * 0.5
	while y < bounds.end.y:
		var x := bounds.position.x - tile_size.x + (float(row % 2) * x_step)
		while x < bounds.end.x:
			canvas.draw_texture_rect(texture, Rect2(Vector2(x, y), tile_size), false)
			x += x_step
		y += y_step
		row += 1


static func _clip_line(start: Vector2, finish: Vector2, rect: Rect2) -> PackedVector2Array:
	var direction := finish - start
	var p := [-direction.x, direction.x, -direction.y, direction.y]
	var q := [
		start.x - rect.position.x,
		rect.end.x - start.x,
		start.y - rect.position.y,
		rect.end.y - start.y
	]
	var enter := 0.0
	var leave := 1.0
	for edge in range(4):
		if is_zero_approx(p[edge]):
			if q[edge] < 0.0:
				return PackedVector2Array()
			continue
		var ratio: float = q[edge] / p[edge]
		if p[edge] < 0.0:
			if ratio > leave:
				return PackedVector2Array()
			enter = maxf(enter, ratio)
		else:
			if ratio < enter:
				return PackedVector2Array()
			leave = minf(leave, ratio)
	return PackedVector2Array([start + direction * enter, start + direction * leave])
