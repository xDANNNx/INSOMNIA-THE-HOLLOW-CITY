extends CanvasLayer
## Subtle, non-interactive perception treatment driven only by the narrative Insomnia value.

const CALM_COLOR := Color("#253237")
const MAX_LEVEL := 100.0

var _overlay: ColorRect
var _material: ShaderMaterial
var _intensity := 0.0
var _target_intensity := 0.0
var _insomnia_level := 0.0
var _pulse_clock := 0.0

func _ready() -> void:
	layer = 1
	call_deferred("_initialize_effects")

func _initialize_effects() -> void:
	_build_overlay()
	if not GameState.state_changed.is_connected(_refresh_from_state):
		GameState.state_changed.connect(_refresh_from_state)
	_refresh_from_state()

func _process(delta: float) -> void:
	_pulse_clock += delta
	var target := _target_intensity
	var reduced := bool(SettingsManager.get_setting("reduced_motion",false)) or not bool(SettingsManager.get_setting("screen_flash", true)) or not bool(SettingsManager.get_setting("camera_shake", true))
	var scene := get_tree().current_scene
	var gameplay := scene != null and scene.scene_file_path.get_file().get_basename() not in ["title_menu", "intro_cinematic", "MainMenu"]
	if not gameplay or not bool(SettingsManager.get_setting("ambient_effects", true)):
		target = 0.0
	if target > 0.0 and _insomnia_level >= 75.0 and not reduced:
		# Slow, restrained modulation; no rapid flashing or forced camera movement.
		target += 0.012 * (0.5 + 0.5 * sin(_pulse_clock * 0.42))
	_intensity = move_toward(_intensity, target, delta * 0.22)
	if is_instance_valid(_material):
		var strength := _intensity * (3.4 if SettingsManager.get_setting("post_processing",false) else 1.8)
		_material.set_shader_parameter("strength", strength)
		_material.set_shader_parameter("reduced_motion",reduced)
		_overlay.visible = _intensity > 0.001

func get_insomnia_level() -> float:
	return _insomnia_level

func _refresh_from_state() -> void:
	_insomnia_level = clampf(float(GameState.values.get("Insomnia", 0.0)), 0.0, MAX_LEVEL)
	if _insomnia_level < 25.0:
		_target_intensity = 0.0
	elif _insomnia_level < 50.0:
		_target_intensity = 0.045
	elif _insomnia_level < 75.0:
		_target_intensity = 0.085
	elif _insomnia_level < 91.0:
		_target_intensity = 0.125
	else:
		_target_intensity = 0.165

func _build_overlay() -> void:
	_overlay = ColorRect.new()
	_overlay.name = "InsomniaPerceptionOverlay"
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.color = Color.WHITE
	_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_material = ShaderMaterial.new()
	_material.shader = load("res://insomnia_vfx/noise.gdshader") as Shader
	_material.set_shader_parameter("strength",0.0)
	_overlay.material = _material
	add_child(_overlay)
