extends AnimatedSprite2D

func pose(action: String, direction: Vector2, restart := false) -> void:
    flip_h = direction.x < 0
    var clip := action
    if direction.y < 0 and action != "turn":
        clip = "rear_" + action
    if sprite_frames.has_animation(clip) and (restart or animation != StringName(clip)):
        stop()
        play(clip)
