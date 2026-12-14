extends RigidBody2D
class_name PushableProp
## A low-mass, zero-gravity prop that can be physically pushed once released.

signal noise_emitted(world_position: Vector2, radius: float, stimulus_kind: String)

const PALETTE := {
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237")
}
const NOISE_SPEED := 34.0
const NOISE_INTERVAL := 0.85

@export var prop_id := "movable_crate"
@export var display_name := "Storage crate"
@export var noise_radius := 105.0
@export var starts_locked := true

var player_nearby := false
var _noise_clock := 0.0
var _last_noise_position := Vector2.ZERO

func _ready() -> void:
	add_to_group("pushable_props")
	gravity_scale = 0.0
	mass = 2.4
	linear_damp = 8.0
	angular_damp = 12.0
	lock_rotation = true
	can_sleep = true
	continuous_cd_mode = RigidBody2D.CCD_MODE_CAST_RAY
	freeze = starts_locked
	_last_noise_position = global_position
	var sensor := Area2D.new()
	sensor.name = "InteractionSensor"
	sensor.collision_layer = 0
	sensor.collision_mask = 1
	var sensor_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 36.0
	sensor_shape.shape = circle
	sensor.add_child(sensor_shape)
	sensor.body_entered.connect(_on_sensor_body_entered)
	sensor.body_exited.connect(_on_sensor_body_exited)
	add_child(sensor)
	queue_redraw()

func can_interact() -> bool:
	return player_nearby

func interact() -> void:
	if not can_interact():
		return
	freeze = not freeze
	if freeze:
		linear_velocity = Vector2.ZERO
		angular_velocity = 0.0
	_show_message()

func _show_message() -> void:
	var state := "secured" if freeze else "released"
	var message := "%s %s. %s" % [display_name, state, "It can now be pushed." if not freeze else "It will no longer move."]
	# The parent scene owns the status presentation; this signal-free metadata is read directly.
	set_meta("interaction_message", message)

func get_interaction_message() -> String:
	return str(get_meta("interaction_message", "%s is %s." % [display_name, "secured" if freeze else "released"]))

func _on_sensor_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		player_nearby = true
		queue_redraw()

func _on_sensor_body_exited(body: Node2D) -> void:
	if body is PlayerController:
		player_nearby = false
		queue_redraw()

func _physics_process(delta: float) -> void:
	if freeze:
		return
	var speed := linear_velocity.length()
	if speed >= NOISE_SPEED:
		_noise_clock += delta
		if _noise_clock >= NOISE_INTERVAL:
			_noise_clock = 0.0
			noise_emitted.emit(global_position, noise_radius, "OBJECT_IMPACT")
	else:
		_noise_clock = 0.0
	if global_position.distance_to(_last_noise_position) > 0.75:
		_last_noise_position = global_position
		queue_redraw()

func _draw() -> void:
	# Top-down crate silhouette, kept inside the four-colour project palette.
	draw_rect(Rect2(-13, -10, 26, 20), PALETTE.deep)
	draw_rect(Rect2(-11, -8, 22, 16), PALETTE.shadow)
	draw_line(Vector2(-10, -7), Vector2(10, 7), PALETTE.mid, 2.0)
	draw_line(Vector2(10, -7), Vector2(-10, 7), PALETTE.mid, 2.0)
	draw_rect(Rect2(-13, -10, 26, 20), PALETTE.light if not freeze else PALETTE.mid, false, 1.0)
	if player_nearby:
		var nearest := true
		var player_node: Node2D
		for candidate in get_tree().get_nodes_in_group("player"):
			if candidate is Node2D:
				player_node = candidate
				break
		if player_node != null:
			var own_distance := global_position.distance_to(player_node.global_position)
			for group_name in ["interactables", "noise_distractions", "environmental_props", "pushable_props"]:
				for candidate in get_tree().get_nodes_in_group(group_name):
					if candidate == self or not candidate.has_method("can_interact") or not candidate.can_interact():
						continue
					if player_node.global_position.distance_to(candidate.global_position) < own_distance:
						nearest = false
						break
				if not nearest:
					break
		if nearest:
			var cue := Color("#D8E2DC", 0.85)
			draw_line(Vector2(-16, -15), Vector2(-9, -15), cue, 1.0)
			draw_line(Vector2(-16, -15), Vector2(-16, -8), cue, 1.0)
			draw_line(Vector2(9, -15), Vector2(16, -15), cue, 1.0)
			draw_line(Vector2(16, -15), Vector2(16, -8), cue, 1.0)
