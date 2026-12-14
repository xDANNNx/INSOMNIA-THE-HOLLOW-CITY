extends Node
class_name GuardBehaviorMemory
## Short-lived security memory. It stores reported events, never the player's live position.

@export_range(20.0, 300.0, 5.0) var memory_lifetime := 150.0
@export_range(0.0, 1.0, 0.01) var decay_per_second := 0.12
var _events: Array[Dictionary] = []
var _hiding_risk: Dictionary = {}

func _process(delta: float) -> void:
	for i in range(_events.size() - 1, -1, -1):
		var event: Dictionary = _events[i]
		event["age"] = float(event.get("age", 0.0)) + delta
		event["weight"] = maxf(0.0, float(event.get("weight", 0.0)) - decay_per_second * delta)
		if float(event["age"]) >= memory_lifetime or float(event["weight"]) < 0.04:
			_events.remove_at(i)
		else:
			_events[i] = event
	for key in _hiding_risk.keys():
		var risk := maxf(0.0, float(_hiding_risk[key]) - delta * 0.055)
		if risk < 0.04:
			_hiding_risk.erase(key)
		else:
			_hiding_risk[key] = risk

func record_event(world_position: Vector2, event_kind: String, strength: float = 0.5, source_id: String = "") -> void:
	var kind := event_kind.to_lower()
	var weight := clampf(strength, 0.0, 1.0)
	if weight <= 0.0:
		return
	if kind == "hiding_use":
		if source_id.is_empty():
			return
		_hiding_risk[source_id] = minf(1.0, float(_hiding_risk.get(source_id, 0.0)) + 0.24 * weight)
	# Merge nearby reports of the same class to prevent an unbounded event list.
	for i in range(_events.size()):
		var event: Dictionary = _events[i]
		if str(event.get("kind", "")) == kind and world_position.distance_to(event.get("position", world_position)) < 42.0:
			event["weight"] = minf(1.0, float(event.get("weight", 0.0)) + weight * 0.28)
			event["age"] = 0.0
			_events[i] = event
			return
	_events.append({"position": world_position, "kind": kind, "weight": weight, "age": 0.0})
	if _events.size() > 48:
		_events.pop_front()

func get_hiding_risk(spot_id: String) -> float:
	return clampf(float(_hiding_risk.get(spot_id, 0.0)), 0.0, 1.0)

func get_best_hotspot(origin: Vector2, max_distance: float = 190.0) -> Dictionary:
	var best: Dictionary = {}
	var best_score := 0.0
	for event in _events:
		var point: Vector2 = event.get("position", Vector2.ZERO)
		var distance := origin.distance_to(point)
		if distance > max_distance:
			continue
		var age_factor := 1.0 - clampf(float(event.get("age", 0.0)) / memory_lifetime, 0.0, 1.0)
		var proximity := 1.0 - distance / max_distance
		var score := float(event.get("weight", 0.0)) * age_factor * (0.58 + proximity * 0.42)
		if score > best_score:
			best_score = score
			best = {"position": point, "confidence": clampf(score, 0.0, 1.0), "kind": str(event.get("kind", "unknown"))}
	return best
