extends Node2D
class_name StealthLight
## Reusable light field: contributes to guard visibility and provides a restrained pixel-noir glow.

@export_range(24.0, 320.0, 1.0) var radius := 132.0
@export_range(0.0, 1.0, 0.01) var intensity := 0.85
@export var enabled := true

func _ready() -> void:
	add_to_group("stealth_lights")
	z_index = 0
	queue_redraw()

func get_exposure_at(world_position: Vector2) -> float:
	if not enabled or radius <= 0.0:
		return 0.0
	var distance := global_position.distance_to(world_position)
	if distance >= radius:
		return 0.0
	var falloff := 1.0 - distance / radius
	return clampf(pow(falloff, 0.72) * intensity, 0.0, 1.0)

func _draw() -> void:
	if not enabled:
		return
	# Mark the fixture itself; visibility remains gameplay data, not a translucent
	# circle painted over the room. This keeps every visible mark in the four tones.
	draw_rect(Rect2(-4, -4, 8, 8), Color("#0B131E"))
	draw_rect(Rect2(-2, -2, 4, 4), Color("#4A707A"))
	draw_rect(Rect2(-1, -1, 2, 2), Color("#94B0B7"))
