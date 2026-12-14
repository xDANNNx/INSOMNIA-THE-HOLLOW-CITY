extends Area2D
class_name Interactable

signal activated(interactable_id: String)

@export var interactable_id := "omnicorp_record"
@export_multiline var observation := "The incident records contain conflicting dates and amendments."
@export var evidence_id := "omnicorp_water_record"
@export var evidence_title := "OmniCorp Water-Quality Record"
@export var quest_id := ""
@export var objective_id := ""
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
		GameState.add_evidence(evidence_id, evidence_title, observation)
	if not quest_id.is_empty() and not objective_id.is_empty():
		QuestManager.complete_objective(quest_id, objective_id)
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
	if not can_interact():
		return
	var is_nearest := true
	var nearest_distance := global_position.distance_to(player_ref.global_position) if player_ref else INF
	for group_name in ["interactables", "noise_distractions", "environmental_props", "pushable_props"]:
		for candidate in get_tree().get_nodes_in_group(group_name):
			if candidate == self or not candidate.has_method("can_interact") or not candidate.can_interact():
				continue
			var candidate_distance: float = candidate.global_position.distance_to(player_ref.global_position)
			if candidate_distance < nearest_distance:
				is_nearest = false
				break
		if not is_nearest:
			break
	if can_interact() and is_nearest:
		var c := Color("#94B0B7")
		draw_rect(Rect2(-7,-26,14,14), Color("#0B131E"))
		draw_string(ThemeDB.fallback_font, Vector2(-3,-15), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, c)
		draw_line(Vector2(-12, -10), Vector2(-7, -10), c, 1.0)
		draw_line(Vector2(-12, -10), Vector2(-12, -5), c, 1.0)
		draw_line(Vector2(7, -10), Vector2(12, -10), c, 1.0)
		draw_line(Vector2(12, -10), Vector2(12, -5), c, 1.0)
