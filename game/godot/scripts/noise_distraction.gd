extends Node2D
class_name NoiseDistraction
## Reusable environmental noise lure. It emits an AI stimulus; it does not create a fabricated voice or dialogue.

signal noise_emitted(world_position: Vector2, radius: float, kind: String)

@export var device_id := "METAL_TRAY"
@export_enum("METAL", "ELECTRICAL") var noise_kind := "METAL"
@export_range(50.0, 300.0, 5.0) var noise_radius := 200.0
@export_range(2.0, 30.0, 1.0) var cooldown_duration := 12.0

const INTERACTION_RADIUS := 28.0
var _cooldown := 0.0
var _player: PlayerController

func _ready() -> void:
	add_to_group("noise_distractions")
	z_index = 1

func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _player != null and not is_instance_valid(_player):
		_player = null
	queue_redraw()

func can_interact() -> bool:
	return _player != null and is_instance_valid(_player) and _cooldown <= 0.0 and global_position.distance_to(_player.global_position) <= INTERACTION_RADIUS

func interact() -> void:
	if not can_interact():
		return
	_cooldown = cooldown_duration
	var stimulus := "METAL_TRAY" if noise_kind == "METAL" else "ELECTRICAL_RELAY"
	noise_emitted.emit(global_position, noise_radius, stimulus)
	queue_redraw()

func _physics_process(_delta: float) -> void:
	if _player == null:
		for candidate in get_tree().get_nodes_in_group("player"):
			if candidate is PlayerController:
				_player = candidate
				break

func _draw() -> void:
	var active := _cooldown <= 0.0
	var tint := Color("#D8E2DC") if active else Color("#5C6B73")
	if noise_kind == "METAL":
		draw_rect(Rect2(-8, -3, 16, 6), Color("#253237"))
		draw_rect(Rect2(-7, -2, 14, 3), tint)
		draw_line(Vector2(-5, -5), Vector2(5, -5), Color("#9DB4C0"), 1.0)
	else:
		draw_rect(Rect2(-6, -8, 12, 16), Color("#253237"))
		draw_rect(Rect2(-4, -6, 8, 12), tint)
		draw_circle(Vector2.ZERO, 2.0, Color("#9DB4C0") if not active else Color("#9DB4C0"))
	if _player != null and can_interact():
		draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 16, Color("#D8E2DC"), 1.0, false)
	if not active:
		draw_arc(Vector2.ZERO, 10.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - _cooldown / cooldown_duration), 16, Color("#5C6B73"), 1.0)
