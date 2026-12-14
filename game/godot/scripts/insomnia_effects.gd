extends CanvasLayer
## Subtle, non-interactive perception treatment driven only by the narrative Insomnia value.

const CALM_COLOR := Color("#0B131E")
const MAX_LEVEL := 100.0

var _overlay: ColorRect
var _material: ShaderMaterial
var _intensity := 0.0
var _target_intensity := 0.0
var _insomnia_level := 0.0
var _pulse_clock := 0.0

func _ready() -> void:
	layer = 10
	call_deferred("_initialize_effects")

func _initialize_effects() -> void:
	_build_overlay()
	if not GameState.state_changed.is_connected(_refresh_from_state):
		GameState.state_changed.connect(_refresh_from_state)
	_refresh_from_state()

func _process(delta: float) -> void:
	_pulse_clock += delta
	var target := _target_intensity
	var reduced := not bool(SettingsManager.get_setting("screen_flash", true)) or not bool(SettingsManager.get_setting("camera_shake", true))
	var scene := get_tree().current_scene
	var gameplay := scene != null and scene.scene_file_path.get_file().get_basename() not in ["title_menu", "intro_cinematic", "MainMenu"]
	if not gameplay or not bool(SettingsManager.get_setting("ambient_effects", true)):
		target = 0.0
	if target > 0.0 and _insomnia_level >= 75.0 and not reduced:
		# Slow, restrained modulation; no rapid flashing or forced camera movement.
		target += 0.012 * (0.5 + 0.5 * sin(_pulse_clock * 0.42))
	_intensity = move_toward(_intensity, target, delta * 0.22)
	if is_instance_valid(_material):
		_material.set_shader_parameter("strength", _intensity)
		_material.set_shader_parameter("grain_strength", 0.0 if reduced or not bool(SettingsManager.get_setting("post_processing", false)) else _intensity * 0.23)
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

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
render_mode unshaded;
uniform float strength : hint_range(0.0, 0.2) = 0.0;
uniform float grain_strength = 0.0;
void fragment() {
	vec2 centered = (UV - vec2(0.5)) * 2.0;
	float radius = length(centered * vec2(0.82, 1.0));
	float edge = smoothstep(0.34, 1.18, radius);
	float grain = fract(sin(dot(floor(FRAGCOORD.xy / 3.0), vec2(12.9898, 78.233))) * 43758.5453);
	float alpha = clamp(edge * strength + grain * grain_strength, 0.0, 0.22);
	COLOR = vec4(vec3(0.035, 0.055, 0.06), alpha);
}
"""
	_material = ShaderMaterial.new()
	_material.shader = shader
	_material.set_shader_parameter("strength", 0.0)
	_overlay.material = _material
	add_child(_overlay)
