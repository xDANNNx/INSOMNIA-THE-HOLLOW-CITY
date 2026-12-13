extends Area2D
class_name Interactable

signal activated(interactable_id: String)

@export var interactable_id := "omnicorp_record"
@export_multiline var observation := "The incident records contain conflicting dates and amendments."
@export var evidence_id := "omnicorp_water_record"
@export var one_shot := true

var completed := false
var player_ref: PlayerController
const INTERACTION_RADIUS := 28.0

func _ready() -> void:
	add_to_group("interactables")
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func can_interact() -> bool:
	return player_ref != null and not completed and global_position.distance_to(player_ref.global_position) <= INTERACTION_RADIUS

func interact() -> void:
	if not can_interact():
		return
	activated.emit(interactable_id)
	if not evidence_id.is_empty():
		GameState.add_evidence(evidence_id)
	if one_shot:
		completed = true
		queue_redraw()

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
	draw_rect(Rect2(-7, -5, 14, 10), Color("#D8E2DC"))
	draw_line(Vector2(-4, 0), Vector2(4, 0), Color("#5C6B73"), 1.0)
	var is_nearest := true
	var nearest_distance := global_position.distance_to(player_ref.global_position) if player_ref else INF
	for candidate in get_tree().get_nodes_in_group("interactables"):
		if candidate != self and candidate is Interactable and candidate.can_interact():
			var candidate_distance: float = candidate.global_position.distance_to(player_ref.global_position)
			if candidate_distance < nearest_distance:
				is_nearest = false
				break
	if can_interact() and is_nearest:
		var c := Color("#D8E2DC", 0.72)
		draw_line(Vector2(-12, -10), Vector2(-7, -10), c, 1.0)
		draw_line(Vector2(-12, -10), Vector2(-12, -5), c, 1.0)
		draw_line(Vector2(7, -10), Vector2(12, -10), c, 1.0)
		draw_line(Vector2(12, -10), Vector2(12, -5), c, 1.0)
