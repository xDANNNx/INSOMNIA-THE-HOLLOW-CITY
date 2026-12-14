extends Area2D
class_name EnvironmentalProp
## Reusable stateful environmental interaction. No narrative effects unless explicitly configured.

signal activated(prop_id: String, is_open: bool)

const INTERACTION_RADIUS := 28.0
const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}

@export var prop_id := "office_drawer"
@export_enum("inspect", "drawer", "cabinet") var interaction_type := "inspect"
@export var display_name := "Office drawer"
@export_multiline var observation := "A plain office storage unit."
@export var starts_open := false

var is_open := false
var player_ref: PlayerController

func _ready() -> void:
	is_open = starts_open
	add_to_group("environmental_props")
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()

func can_interact() -> bool:
	return player_ref != null and global_position.distance_to(player_ref.global_position) <= INTERACTION_RADIUS

func interact() -> void:
	if not can_interact():
		return
	if interaction_type == "inspect":
		activated.emit(prop_id, is_open)
		return
	is_open = not is_open
	activated.emit(prop_id, is_open)
	queue_redraw()

func get_interaction_message() -> String:
	if interaction_type == "inspect":
		return observation
	var state_text := "open" if is_open else "closed"
	return "%s: %s." % [display_name, state_text.capitalize()]

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		player_ref = body
		queue_redraw()

func _on_body_exited(body: Node2D) -> void:
	if body is PlayerController:
		player_ref = null
		queue_redraw()

func _process(_delta: float) -> void:
	if player_ref != null:
		queue_redraw()

func _draw() -> void:
	# Compact four-colour pixel-art cabinet; the dark inset changes when opened.
	draw_rect(Rect2(-11, -8, 22, 17), PALETTE.deep)
	draw_rect(Rect2(-9, -7, 18, 14), PALETTE.shadow)
	if interaction_type == "inspect":
		draw_rect(Rect2(-6, -4, 12, 7), PALETTE.mid)
	elif is_open:
		draw_rect(Rect2(-7, -5, 14, 9), PALETTE.deep)
		draw_rect(Rect2(-5, -3, 10, 5), PALETTE.mid)
		draw_line(Vector2(-10, 8), Vector2(10, 8), PALETTE.light, 1.0)
	else:
		draw_rect(Rect2(-7, -5, 14, 9), PALETTE.shadow)
		draw_rect(Rect2(-1, -2, 2, 3), PALETTE.light)
	draw_rect(Rect2(-11, -8, 22, 17), PALETTE.mid, false, 1.0)

	if not can_interact():
		return
	var nearest := true
	for group_name in ["interactables", "noise_distractions", "environmental_props", "pushable_props"]:
		for candidate in get_tree().get_nodes_in_group(group_name):
			if candidate == self or not candidate.has_method("can_interact") or not candidate.can_interact():
				continue
			if player_ref.global_position.distance_to(candidate.global_position) < global_position.distance_to(player_ref.global_position):
				nearest = false
				break
		if not nearest:
			break
	if nearest:
		var c := Color("#94B0B7", 0.78)
		draw_line(Vector2(-14, -13), Vector2(-8, -13), c, 1.0)
		draw_line(Vector2(-14, -13), Vector2(-14, -7), c, 1.0)
		draw_line(Vector2(8, -13), Vector2(14, -13), c, 1.0)
		draw_line(Vector2(14, -13), Vector2(14, -7), c, 1.0)
