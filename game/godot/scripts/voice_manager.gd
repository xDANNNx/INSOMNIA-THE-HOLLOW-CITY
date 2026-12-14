extends Node
## Plays localized character voice assets when the matching recorded file exists.
## Missing voice files intentionally fall back to subtitles without interrupting play.

var _player: AudioStreamPlayer
var playback_language := ""

func _ready() -> void:
	_initialize_player()

func _initialize_player() -> void:
	if is_instance_valid(_player):
		return
	_player = AudioStreamPlayer.new()
	_player.bus = "Dialogue"
	add_child(_player)

func play_dialogue_line(dialogue_id: String, line_index: int, speaker: String) -> bool:
	playback_language = ""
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
		language = "en"
	if not ResourceLoader.exists(path):
		return false
	var stream: Resource = load(path)
	if not stream is AudioStream:
		push_warning("Voice asset could not be loaded: %s" % path)
		return false
	_player.stream = stream
	_player.volume_db = 0.0 # Dialogue bus owns the user volume setting.
	_player.play()
	playback_language = language
	return true

func stop_voice() -> void:
	playback_language = ""
	if is_instance_valid(_player) and _player.playing:
		_player.stop()

func _safe_speaker(speaker: String) -> String:
	return speaker.strip_edges().to_lower().replace(" ", "_")
