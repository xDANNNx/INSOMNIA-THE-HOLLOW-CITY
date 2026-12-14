extends Node2D
class_name StealthLight
## Reusable light field: contributes to guard visibility and provides a restrained pixel-noir glow.

@export_range(24.0, 320.0, 1.0) var radius := 132.0
@export_range(0.0, 1.0, 0.01) var intensity := 0.85
@export var enabled := true

func _ready() -> void:
	add_to_group("stealth_lights")
	z_index = -2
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
	# Hard-edged concentric bands preserve the project's nearest-neighbour aesthetic.
	draw_circle(Vector2.ZERO, radius, Color("#9DB4C0", 0.025 * intensity))
	draw_circle(Vector2.ZERO, radius * 0.72, Color("#9DB4C0", 0.035 * intensity))
	draw_circle(Vector2.ZERO, radius * 0.42, Color("#D8E2DC", 0.045 * intensity))
	draw_circle(Vector2.ZERO, 5.0, Color("#D8E2DC", 0.32 * intensity))
