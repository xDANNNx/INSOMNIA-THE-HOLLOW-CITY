extends RefCounted
class_name CastMotion
## Eight original standing cells; moving/combat clips use the supplied front/rear
## artwork and horizontal mirroring. No claim of eight independently drawn gaits.
const SECTORS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]

static func sector(direction: Vector2) -> String:
	if direction.is_zero_approx():
		return "s"
	return SECTORS[posmod(roundi(direction.angle() / (PI / 4.0)), 8)]

static func clip_for(action: String, direction: Vector2) -> StringName:
	var facing := sector(direction)
	if action == "idle":
		return StringName("idle_" + facing)
	return StringName(("rear_" if facing in ["n", "ne", "nw"] else "") + action)

static func pose(sprite: AnimatedSprite2D, action: String, direction: Vector2, restart: bool = false) -> void:
	if not is_instance_valid(sprite) or sprite.sprite_frames == null:
		return
	var clip := clip_for(action, direction)
	if not sprite.sprite_frames.has_animation(clip):
		clip = &"idle"
	# Standing directions use actual distinct atlas cells; do not mirror them.
	sprite.flip_h = action != "idle" and sector(direction) in ["w", "nw", "sw"]
	if restart or sprite.animation != clip:
		sprite.stop()
		sprite.play(clip)
