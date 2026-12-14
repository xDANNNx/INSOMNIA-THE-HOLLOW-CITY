extends Area2D
class_name HidingSpot
## Close-range hiding interaction. Guards can inspect the known hiding location during a search.

signal hiding_state_changed(spot_id: String, occupied: bool)

@export var spot_id := "office_storage"
@export var display_name := "Storage alcove"
@export var interaction_radius := 28.0
var player_ref: PlayerController
var occupied := false

func _ready() -> void:
	add_to_group("hiding_spots")
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()

func can_interact() -> bool:
	return player_ref != null and is_instance_valid(player_ref) and global_position.distance_to(player_ref.global_position) <= interaction_radius

func interact() -> void:
	if not can_interact():
		return
	if occupied and player_ref.is_hidden_in_spot:
		player_ref.leave_hiding_spot()
		occupied = false
	else:
		if player_ref.is_hidden_in_spot:
			player_ref.leave_hiding_spot()
		player_ref.enter_hiding_spot(self)
		occupied = true
	hiding_state_changed.emit(spot_id, occupied)
	queue_redraw()

func get_interaction_message() -> String:
	return "Leave %s." % display_name if occupied else "Hide in %s." % display_name

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		player_ref = body
		queue_redraw()

func _on_body_exited(body: Node2D) -> void:
	if body is PlayerController and not body.is_hidden_in_spot:
		player_ref = null
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-12, -9, 24, 18), Color("#253237"))
	draw_rect(Rect2(-10, -7, 20, 14), Color("#5C6B73"))
	draw_rect(Rect2(-7, -5, 14, 10), Color("#253237") if occupied else Color("#9DB4C0"))
	draw_rect(Rect2(-12, -9, 24, 18), Color("#9DB4C0"), false, 1.0)
	if can_interact():
		draw_line(Vector2(-15, -13), Vector2(-9, -13), Color("#D8E2DC"), 1.0)
		draw_line(Vector2(9, -13), Vector2(15, -13), Color("#D8E2DC"), 1.0)
