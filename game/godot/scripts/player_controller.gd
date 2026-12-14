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
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237")
}

var movement_mode := "walk"
var is_crouching := false
var is_sprinting := false
var _footstep_clock := 0.0
var _facing := Vector2.DOWN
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

func _ready() -> void:
	add_to_group("player")
	defeated.connect(SaveManager.show_death_screen)
	health = clampf(float(GameState.values.get("Health", MAX_HEALTH)), 0.0, MAX_HEALTH)
	stamina = clampf(float(GameState.values.get("Stamina", MAX_STAMINA)), 0.0, MAX_STAMINA)
	_last_saved_stamina = roundi(stamina)
	health_changed.emit(health, MAX_HEALTH)
	stamina_changed.emit(stamina, MAX_STAMINA)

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
	is_crouching = Input.is_action_pressed("crouch")
	is_sprinting = Input.is_action_pressed("sprint") and not is_crouching and stamina >= MIN_SPRINT_STAMINA
	movement_mode = "sprint" if is_sprinting else ("crouch" if is_crouching else "walk")
	var speed := WALK_SPEED
	if movement_mode == "sprint":
		speed = SPRINT_SPEED
	elif movement_mode == "crouch":
		speed = CROUCH_SPEED
	_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, 520.0 * delta)
	velocity = input_vector * speed + _knockback_velocity
	_moving = input_vector.length_squared() > 0.01
	if _moving:
		_facing = input_vector.normalized()
		_animation_clock += delta * (13.0 if movement_mode == "sprint" else 8.0 if movement_mode == "walk" else 4.0)
	else:
		_animation_clock = fposmod(_animation_clock, TAU)
	move_and_slide()
	_update_footsteps(delta, _moving)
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
	queue_redraw()

func leave_hiding_spot() -> void:
	if active_hiding_spot is HidingSpot:
		active_hiding_spot.occupied = false
		active_hiding_spot.queue_redraw()
	is_hidden_in_spot = false
	active_hiding_spot = null
	if is_in_group("hidden"):
		remove_from_group("hidden")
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
	var step := sin(_animation_clock) * (2.0 if _moving else 0.0)
	var lean := 1.0 if _facing.x > 0.35 else -1.0 if _facing.x < -0.35 else 0.0
	# Contact shadow and feet.
	draw_set_transform(Vector2(0, 9), 0.0, Vector2(1.0, 0.48))
	draw_circle(Vector2.ZERO, 8.0, Color("#182326", 0.82))
	draw_set_transform(Vector2.ZERO)
	draw_set_transform(Vector2(0, 3 if is_crouching else 0), 0.0, Vector2(1.0, 0.78 if is_crouching else 1.0))
	draw_rect(Rect2(-4 + step, -4, 3, 5), PALETTE.deep)
	draw_rect(Rect2(1 - step, -4, 3, 5), PALETTE.deep)
	# Dark trousers and a tired, slightly hunched shirt silhouette.
	draw_rect(Rect2(-5, -12, 10, 10), PALETTE.deep)
	draw_rect(Rect2(-5 + lean, -17, 10, 9), PALETTE.light)
	draw_rect(Rect2(-6 + lean, -16, 2, 7), PALETTE.shadow)
	draw_rect(Rect2(4 + lean, -16, 2, 7), PALETTE.shadow)
	# Narrow tie, collar and head; facial detail is intentionally minimal at 32x48 scale.
	draw_rect(Rect2(-1, -16, 2, 7), PALETTE.deep)
	draw_rect(Rect2(-3, -20, 6, 5), PALETTE.mid)
	draw_rect(Rect2(-3, -25, 6, 6), PALETTE.shadow)
	draw_rect(Rect2(-2, -24, 4, 2), PALETTE.light)
	# Hair and side profile vary with facing.
	if _facing.y < -0.45:
		draw_rect(Rect2(-4, -27, 8, 3), PALETTE.deep)
	elif _facing.x > 0.35:
		draw_rect(Rect2(-2, -27, 6, 3), PALETTE.deep)
	elif _facing.x < -0.35:
		draw_rect(Rect2(-4, -27, 6, 3), PALETTE.deep)
	else:
		draw_rect(Rect2(-4, -26, 8, 2), PALETTE.deep)
	draw_set_transform(Vector2.ZERO)
