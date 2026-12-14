extends Node2D
## Static concept backdrop below the gameplay ground. No per-frame drawing.
const Art = preload("res://scripts/noir_art.gd")
@export_range(1, 12) var vista_id: int = 1

func _draw() -> void:
	Art.vista(self, vista_id)
