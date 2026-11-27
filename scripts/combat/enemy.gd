# LEVERAGE: CINDER CITY — Enemy (Yard Hand, Brawler type)
# The basic Obstacle enemy from GDD Section 5.2.
# Weak individually; dangerous in groups. Committed strikes with slow recovery.
# Difficulty scales by composition and timing, NOT by inflated HP.
extends CharacterBody3D
class_name Enemy

@export var max_health: int = 30  # constant across campaign — difficulty is NOT HP
var current_health: int = 30

@export var move_speed: float = 2.0
@export var attack_range: float = 1.8
@export var attack_cooldown: float = 1.5
@export var damage: int = 8  # per hit

enum State { IDLE, APPROACHING, ATTACKING, HIT_REACT, DEFEATED }
var current_state: int = State.IDLE
var _state_timer: float = 0.0
var _target: Player = null
var _last_attack_time: float = 0.0
var _pursuit_range: float = 15.0  # bounded per RE4 Remake research

@onready var detection_area: Area3D = $DetectionArea
@onready var attack_area: Area3D = $AttackArea

func _ready() -> void:
	add_to_group("enemy")
	current_health = max_health
	# Detect player
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body is Player and _target == null:
		_target = body as Player
		_enter_state(State.APPROACHING)

func _on_body_exited(body: Node) -> void:
	if body == _target:
		# Bounded pursuit — give up if player escapes detection range
		if global_position.distance_to(_target.global_position) > _pursuit_range:
			_target = null
			_enter_state(State.IDLE)

func _physics_process(delta: float) -> void:
	_state_timer += delta
	match current_state:
		State.IDLE:
			velocity = velocity.move_toward(Vector3.ZERO, 10.0 * delta)
		State.APPROACHING:
			if _target == null:
				_enter_state(State.IDLE)
				return
			var to_player: Vector3 = _target.global_position - global_position
			var dist := to_player.length()
			if dist <= attack_range:
				_enter_state(State.ATTACKING)
			elif dist < _pursuit_range:
				var dir := to_player.normalized()
				dir.y = 0
				velocity = dir * move_speed
				# Face the player
				var target_yaw := atan2(dir.x, dir.z)
				$Visual.rotation.y = lerp_angle($Visual.rotation.y, target_yaw, 8.0 * delta)
			else:
				# Player escaped pursuit — give up (RE4 Remake pattern)
				_target = null
				_enter_state(State.IDLE)
		State.ATTACKING:
			velocity = velocity.move_toward(Vector3.ZERO, 10.0 * delta)
			if _state_timer > 0.4 and _state_timer < 0.6:
				# Active attack frame — check for hit
				_try_damage_player()
			if _state_timer > attack_cooldown:
				if _target and global_position.distance_to(_target.global_position) <= attack_range:
					_enter_state(State.ATTACKING)
				else:
					_enter_state(State.APPROACHING)
		State.HIT_REACT:
			velocity = velocity.move_toward(Vector3.ZERO, 10.0 * delta)
			if _state_timer > 0.5:
				_enter_state(State.APPROACHING)
		State.DEFEATED:
			velocity = velocity.move_toward(Vector3.ZERO, 10.0 * delta)

	move_and_slide()

func _enter_state(new_state: int) -> void:
	current_state = new_state
	_state_timer = 0.0
	match new_state:
		State.ATTACKING:
			# Telegraph: raise arms, telegraph the strike for 0.3s before active frame
			# LOCKED by brief: attack warnings must be readable
			_play_telegraph()
		State.HIT_REACT:
			AudioManager.play_sfx("heavy_hit")
		State.DEFEATED:
			_play_defeat()

func _play_telegraph() -> void:
	# PLACEHOLDER: animation. In full production, this is a wind-up animation.
	pass

func _play_defeat() -> void:
	# PLACEHOLDER: animation. Stagger and fall.
	$Visual.visible = false  # simple vanish for the vertical slice
	# Remove from scene after a delay
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _try_damage_player() -> void:
	if _target == null:
		return
	if attack_area.has_method("get_overlapping_bodies"):
		var bodies := attack_area.get_overlapping_bodies()
		for b in bodies:
			if b is Player:
				# Apply damage in the direction from enemy to player
				var dir: Vector3 = (b.global_position - global_position).normalized()
				b.take_damage(damage, dir)
				return

func take_damage(amount: int, _from_direction: Vector3 = Vector3.ZERO) -> void:
	if current_state == State.DEFEATED:
		return
	current_health = max(0, current_health - amount)
	AudioManager.play_sfx("punch_hit")
	if current_health <= 0:
		_enter_state(State.DEFEATED)
	else:
		_enter_state(State.HIT_REACT)
