extends Node
## Plays localized character voice assets when the matching recorded file exists.
## Missing voice files intentionally fall back to subtitles without interrupting play.

var _player: AudioStreamPlayer

func _ready() -> void:
	_initialize_player()

func _initialize_player() -> void:
	if is_instance_valid(_player):
		return
	_player = AudioStreamPlayer.new()
	_player.bus = "Dialogue"
	add_child(_player)

func play_dialogue_line(dialogue_id: String, line_index: int, speaker: String) -> bool:
	if not is_instance_valid(_player):
		return false
	if _player.playing:
		_player.stop()
	var language := LocalizationManager.get_voice_language()
	var relative_path := "%s/%s_%02d.ogg" % [_safe_speaker(speaker), dialogue_id.to_lower(), line_index + 1]
	var path := "res://audio/voice/%s/%s" % [language, relative_path]
	# Use the selected language when its exact recording exists; otherwise fall back to English.
	if not ResourceLoader.exists(path) and language != "en":
		path = "res://audio/voice/en/%s" % relative_path
	if not ResourceLoader.exists(path):
		return false
	var stream: Resource = load(path)
	if not stream is AudioStream:
		push_warning("Voice asset could not be loaded: %s" % path)
		return false
	_player.stream = stream
	var voice_volume := clampf(float(SettingsManager.get_setting("voice_volume", 1.0)), 0.0, 1.0)
	_player.volume_db = linear_to_db(maxf(voice_volume, 0.0001))
	_player.play()
	return true

func stop_voice() -> void:
	if is_instance_valid(_player) and _player.playing:
		_player.stop()

func _safe_speaker(speaker: String) -> String:
	return speaker.strip_edges().to_lower().replace(" ", "_")
