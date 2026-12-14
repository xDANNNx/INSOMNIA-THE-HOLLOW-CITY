extends SceneTree

const AudioSystem = preload("res://insomnia_audio/audio.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var audio := root.get_node("InsomniaAudio")
	audio.set_process(false)
	assert(audio.spatial_voices.size() == 8)
	assert(audio.voices.size() == 16)
	for file in DirAccess.get_files_at("res://scenes"):
		if file.begins_with("chapter_") and file.ends_with(".tscn"):
			var clip: String = AudioSystem.resolve_ambience(file.get_basename())
			assert(not clip.is_empty())
			assert(ResourceLoader.exists("res://insomnia_audio/ambience/" + clip + ".ogg"))
	assert(AudioSystem.resolve_ambience("chapter_05_hunting_ghosts", 1) == "Metro")
	assert(AudioSystem.resolve_ambience("chapter_05_hunting_ghosts", 3) == "Control_Room")
	assert(AudioSystem.resolve_ambience("title_menu").is_empty())
	var heart := AudioServer.get_bus_index("Heartbeat")
	assert(heart >= 0 and AudioServer.get_bus_send(heart) == &"SFX")
	var index: int = audio.spatial_cursor
	audio.play_spatial("alert", Vector2(150, 80))
	var speaker: AudioStreamPlayer2D = audio.spatial_voices[index]
	assert(speaker.stream != null and speaker.global_position == Vector2(150, 80))
	assert(speaker.bus == &"SFX" and speaker.max_distance > 0.0)
	audio.stop_all()
	assert(speaker.stream == null and not speaker.playing)
	print("Audio integration validation passed")
	quit()
