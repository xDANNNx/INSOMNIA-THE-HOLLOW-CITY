extends CharacterBody2D
class_name PlayerController

signal noise_emitted(world_position: Vector2, radius: float, stimulus_kind: String)
signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal damaged(amount: float)
signal defeated

const WALK_SPEED := 104.0
const SPRINT_SPEED := 154.0
const CROUCH_SPEED := 54.0
const FOOTSTEP_INTERVAL := {"walk": 0.58, "sprint": 0.34, "crouch": 0.90}
const NOISE_RADIUS := {"walk": 88.0, "sprint": 165.0, "crouch": 38.0}
const PALETTE := {
	"light": Color("#94B0B7"),
	"mid": Color("#4A707A"),
	"shadow": Color("#1C3144"),
	"deep": Color("#0B131E")
}

var movement_mode := "walk"
var is_crouching := false
var is_sprinting := false
var _footstep_clock := 0.0
var _facing := Vector2.RIGHT
var _animation_clock := 0.0
var _moving := false

const MAX_HEALTH := 100.0
const MAX_STAMINA := 100.0
const STAMINA_RECOVERY := 18.0
const SPRINT_STAMINA_DRAIN := 24.0
const MIN_SPRINT_STAMINA := 8.0
const DAMAGE_INVULNERABILITY := 0.72
var health := 100.0
var stamina := 100.0
var is_defeated := false
var is_hidden_in_spot := false
var active_hiding_spot: Node2D = null
var _invulnerability_timer := 0.0
var _knockback_velocity := Vector2.ZERO
var _last_saved_stamina := -1
var _art_sprite: AnimatedSprite2D
var _flashlight: PointLight2D
var _flashlight_on := true

func _ready() -> void:
	add_to_group("player")
	_build_character_art()
	_build_flashlight()
	defeated.connect(SaveManager.show_death_screen)
	health = clampf(float(GameState.values.get("Health", MAX_HEALTH)), 0.0, MAX_HEALTH)
	stamina = clampf(float(GameState.values.get("Stamina", MAX_STAMINA)), 0.0, MAX_STAMINA)
	_last_saved_stamina = roundi(stamina)
	health_changed.emit(health, MAX_HEALTH)
	stamina_changed.emit(stamina, MAX_STAMINA)
	_update_character_art()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("flashlight") and not event.is_echo():
		_flashlight_on = not _flashlight_on
		_flashlight.enabled = _flashlight_on
		_update_character_art()
		get_viewport().set_input_as_handled()

func _build_character_art() -> void:
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.add_frame("idle", load("res://insomnia_hollow_city_assets_godot48/assets/sprites/characters/char_detective_idle.png"))
	frames.set_animation_speed("idle", 1.0)
	frames.set_animation_loop("idle", true)
	frames.add_animation("walk")
	frames.add_frame("walk", load("res://insomnia_hollow_city_assets_godot48/assets/sprites/characters/char_detective_walk.png"))
	frames.add_frame("walk", frames.get_frame_texture("idle",0))
	frames.set_animation_speed("walk", 5.5)
	frames.add_animation("away")
	frames.add_frame("away",preload("res://insomnia_hollow_city_assets_godot48/assets/sprites/characters/char_detective_back_phone.png"))
	frames.set_animation_loop("walk", true)
	frames.add_animation("flashlight")
	frames.add_frame("flashlight", load("res://insomnia_hollow_city_assets_godot48/assets/sprites/characters/char_detective_flashlight.png"))
	frames.set_animation_speed("flashlight", 1.0)
	frames.set_animation_loop("flashlight", true)
	_art_sprite = AnimatedSprite2D.new()
	_art_sprite.name = "DetectiveSprite"
	_art_sprite.sprite_frames = frames
	_art_sprite.animation = "idle"
	_art_sprite.position = Vector2(0, -23)
	_art_sprite.scale = Vector2(0.30, 0.30)
	_art_sprite.z_index = 1
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://scripts/detective.gdshader")
	_art_sprite.material = ink
	add_child(_art_sprite)

func _build_flashlight() -> void:
	_flashlight = PointLight2D.new()
	_flashlight.name = "HardEdgeFlashlight"
	_flashlight.texture = _make_flashlight_mask()
	_flashlight.texture_scale = 1.6
	_flashlight.color = PALETTE.light
	_flashlight.energy = 0.85
	_flashlight.shadow_enabled = true
	_flashlight.shadow_filter = 0
	_flashlight.range_item_cull_mask = 1
	_flashlight.shadow_item_cull_mask = 1
	_flashlight.enabled = _flashlight_on
	add_child(_flashlight)

func _make_flashlight_mask() -> Texture2D:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var offset := Vector2(x - 32, y - 32)
			var in_cone := offset.y >= 0.0 and offset.length() <= 31.0 and absf(offset.x) <= maxf(2.0, offset.y * 0.42)
			image.set_pixel(x, y, Color.WHITE if in_cone else Color.TRANSPARENT)
	return ImageTexture.create_from_image(image)

func _update_character_art() -> void:
	if not is_instance_valid(_art_sprite):
		return
	_art_sprite.visible = not is_hidden_in_spot
	_art_sprite.flip_h = _facing.x < -0.15
	var next_animation := "walk" if _moving else "flashlight" if _flashlight_on else "idle"
	if _facing.y < -0.7:
		next_animation = "away"
	_art_sprite.position.y = -24.0 - (roundf(absf(sin(_animation_clock))*2) if _moving else 0.0)
	_art_sprite.speed_scale = 1.45 if is_sprinting else 1.0
	if _art_sprite.animation != next_animation:
		_art_sprite.play(next_animation)
	if is_instance_valid(_flashlight):
		_flashlight.rotation = _facing.angle() - PI * 0.5

func _process(delta: float) -> void:
	_invulnerability_timer = maxf(0.0, _invulnerability_timer - delta)
	_update_stamina(delta)

func _update_stamina(delta: float) -> void:
	if is_sprinting and _moving:
		stamina = maxf(0.0, stamina - SPRINT_STAMINA_DRAIN * delta)
		if stamina <= 0.0:
			is_sprinting = false
			movement_mode = "walk"
	else:
		stamina = minf(MAX_STAMINA, stamina + STAMINA_RECOVERY * delta)
	var rounded_stamina := roundi(stamina)
	if rounded_stamina != _last_saved_stamina:
		_last_saved_stamina = rounded_stamina
		GameState.set_value("Stamina", stamina)
	stamina_changed.emit(stamina, MAX_STAMINA)

func _physics_process(delta: float) -> void:
	if is_defeated or is_hidden_in_spot:
		velocity = Vector2.ZERO
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var isometric_input := Vector2(input_vector.x - input_vector.y, (input_vector.x + input_vector.y) * 0.5)
	if not isometric_input.is_zero_approx():
		isometric_input = isometric_input.normalized() * input_vector.length()
	is_crouching = Input.is_action_pressed("crouch")
	is_sprinting = Input.is_action_pressed("sprint") and not is_crouching and stamina >= MIN_SPRINT_STAMINA
	movement_mode = "sprint" if is_sprinting else ("crouch" if is_crouching else "walk")
	var speed := WALK_SPEED
	if movement_mode == "sprint":
		speed = SPRINT_SPEED
	elif movement_mode == "crouch":
		speed = CROUCH_SPEED
	_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, 520.0 * delta)
	velocity = isometric_input * speed + _knockback_velocity
	_moving = input_vector.length_squared() > 0.01
	if _moving:
		_facing = isometric_input.normalized()
		_animation_clock += delta * (13.0 if movement_mode == "sprint" else 8.0 if movement_mode == "walk" else 4.0)
	else:
		_animation_clock = fposmod(_animation_clock, TAU)
	move_and_slide()
	_update_footsteps(delta, _moving)
	_update_character_art()
	queue_redraw()

func enter_hiding_spot(spot: Node2D) -> void:
	if is_defeated or spot == null:
		return
	active_hiding_spot = spot
	is_hidden_in_spot = true
	is_crouching = true
	is_sprinting = false
	if not is_in_group("hidden"):
		add_to_group("hidden")
	velocity = Vector2.ZERO
	_update_character_art()
	queue_redraw()

func leave_hiding_spot() -> void:
	if active_hiding_spot is HidingSpot:
		active_hiding_spot.occupied = false
		active_hiding_spot.queue_redraw()
	is_hidden_in_spot = false
	active_hiding_spot = null
	if is_in_group("hidden"):
		remove_from_group("hidden")
	_update_character_art()
	queue_redraw()

func spend_stamina(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if stamina < amount:
		return false
	stamina = maxf(0.0, stamina - amount)
	GameState.set_value("Stamina", stamina)
	stamina_changed.emit(stamina, MAX_STAMINA)
	return true

func apply_damage(amount: float, source_position: Vector2 = Vector2.ZERO, knockback_strength: float = 115.0) -> bool:
	if is_defeated or amount <= 0.0 or _invulnerability_timer > 0.0:
		return false
	health = maxf(0.0, health - amount)
	GameState.set_value("Health", health)
	_invulnerability_timer = DAMAGE_INVULNERABILITY
	if source_position != Vector2.ZERO:
		var direction := global_position - source_position
		if direction.length_squared() > 0.001:
			_knockback_velocity = direction.normalized() * knockback_strength
	damaged.emit(amount)
	health_changed.emit(health, MAX_HEALTH)
	if health <= 0.0:
		is_defeated = true
		defeated.emit()
	return true

func restore_health(amount: float) -> void:
	health = minf(MAX_HEALTH, health + maxf(0.0, amount))
	GameState.set_value("Health", health)
	health_changed.emit(health, MAX_HEALTH)

func reset_combat_state() -> void:
	health = MAX_HEALTH
	stamina = MAX_STAMINA
	GameState.set_value("Stamina", stamina)
	is_defeated = false
	_invulnerability_timer = 0.0
	_knockback_velocity = Vector2.ZERO
	GameState.set_value("Health", health)
	health_changed.emit(health, MAX_HEALTH)
	stamina_changed.emit(stamina, MAX_STAMINA)

func _update_footsteps(delta: float, moving: bool) -> void:
	if not moving:
		_footstep_clock = 0.0
		return
	_footstep_clock += delta
	if _footstep_clock >= float(FOOTSTEP_INTERVAL[movement_mode]):
		_footstep_clock = 0.0
		var stimulus_kind := "FOOTSTEP_CROUCH" if movement_mode == "crouch" else "FOOTSTEP_SPRINT" if movement_mode == "sprint" else "FOOTSTEP_WALK"
		noise_emitted.emit(global_position, float(NOISE_RADIUS[movement_mode]), stimulus_kind)

func _draw() -> void:
	if is_hidden_in_spot:
		return
	# Contact shadow stays hard-edged beneath the imported detective sprite.
	draw_set_transform(Vector2(0, 1), 0.0, Vector2(1.35, 0.52))
	draw_circle(Vector2.ZERO, 9.0, PALETTE.deep)
	draw_set_transform(Vector2.ZERO)
