extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var names := ["Alex", "Kai", "Maya", "Vance", "Cross", "Marcus", "Hollow", "HollowLong"]
	var directions := [Vector2.DOWN, Vector2(1, 1), Vector2.RIGHT, Vector2(1, -1), Vector2.UP, Vector2(-1, -1), Vector2.LEFT, Vector2(-1, 1)]
	var labels := ["s", "se", "e", "ne", "n", "nw", "w", "sw"]
	var sprite := AnimatedSprite2D.new()
	root.add_child(sprite)
	for style in ["noir", "detail"]:
		for actor in names:
			sprite.sprite_frames = load("res://insomnia_cast/" + style + "/" + actor + ".tres") as SpriteFrames
			assert(sprite.sprite_frames != null)
			for i in range(8):
				var dir: Vector2 = directions[i]
				var clip := StringName("idle_" + labels[i])
				CastMotion.pose(sprite, "idle", dir, true)
				assert(sprite.animation == clip and not sprite.flip_h)
				var tex := sprite.sprite_frames.get_frame_texture(clip, 0) as AtlasTexture
				assert(tex != null and tex.region == Rect2(i * 192, 0, 192, 192))
				for action in ["walk", "run", "sneak", "guard", "punch", "hit", "down", "rise", "dodge", "crouch"]:
					var expected := CastMotion.clip_for(action, dir)
					assert(sprite.sprite_frames.has_animation(expected))
					CastMotion.pose(sprite, action, dir, true)
					assert(sprite.animation == expected)
					assert(sprite.flip_h == (i in [5, 6, 7]))
					assert(sprite.sprite_frames.get_frame_count(expected) > 0)
	sprite.queue_free()
	print("Cast motion resource validation passed")
	quit()
