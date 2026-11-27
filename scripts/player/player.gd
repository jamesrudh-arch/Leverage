# LEVERAGE: CINDER CITY — Player Controller
# Marcus. State-machine driven. Five combat disciplines.
# X = punch, Y = heavy attack, A = kick, B = dodge (combat) / interact (exploration).
# LOCKED by brief Section 13: fixed action mapping.
extends CharacterBody3D
class_name Player

# --- Movement ---
@export var walk_speed: float = 3.0
@export var run_speed: float = 6.0
@export var acceleration: float = 12.0
@export var deceleration: float = 18.0
@export var rotation_speed: float = 10.0

# --- Combat ---
@export var max_health: int = 100
var current_health: int = 100

# --- Disciplines ---
enum Discipline { BRAWLER, KICKBOXING, GRAPPLING, DRUNKEN, WEAPON }
var current_discipline: int = Discipline.BRAWLER

# --- State machine ---
enum State {
        IDLE,
        WALKING,
        RUNNING,
        PUNCH,         # X — light strike
        HEAVY_ATTACK,  # Y — committed strike
        KICK,          # A — spacing / interrupt
        DODGE,         # B — dodge in combat
        INTERACT,      # B — contextual, outside combat
        HIT_REACT,     # taking damage
        GRAPPLE_ATTEMPT,
        GRAPPLED,
        KNOCKED_DOWN,
}

var current_state: int = State.IDLE
var _state_timer: float = 0.0
var _state_lock_until: float = 0.0  # can't change state before this time
var _input_buffer: Array = []  # buffered inputs during state lock

# --- Combat context ---
var _in_combat: bool = false
var _nearest_enemy: Node = null
var _weapon_node: Node3D = null  # null = unarmed

# --- Visuals ---
# Marcus character. The Grab3D Casual Man model (CC0) drops in here.
# PLACEHOLDER: a CSG capsule is used until the owner supplies the model.
@onready var visual: Node3D = $Visual
@onready var animation_player: AnimationPlayer = $Visual/AnimationPlayer

# --- Camera reference ---
var _camera_node: Node3D = null

func _ready() -> void:
        GameManager.register_player(self)
        current_health = max_health
        _enter_state(State.IDLE)

func set_camera(cam: Node3D) -> void:
        _camera_node = cam

func _physics_process(delta: float) -> void:
        _state_timer += delta
        match current_state:
                State.IDLE, State.WALKING, State.RUNNING:
                        _process_movement(delta)
                State.PUNCH, State.HEAVY_ATTACK, State.KICK, State.DODGE:
                        _process_combat_state(delta)
                State.INTERACT:
                        _process_interact(delta)
                State.HIT_REACT:
                        _process_hit_react(delta)
                _:
                        pass

        # Process buffered inputs if state lock has expired
        if Time.get_ticks_msec() / 1000.0 >= _state_lock_until:
                _drain_input_buffer()

# --- Movement ---
func _process_movement(delta: float) -> void:
        var input_vector := _get_movement_input()
        if input_vector == Vector2.ZERO:
                _enter_state(State.IDLE)
                _apply_deceleration(delta)
        else:
                var is_running := _is_run_input(input_vector)
                var target_speed := run_speed if is_running else walk_speed
                var desired_velocity := _camera_relative_direction(input_vector) * target_speed
                velocity = velocity.move_toward(desired_velocity, acceleration * delta)
                if current_state != State.RUNNING and is_running:
                        _enter_state(State.RUNNING)
                elif current_state != State.WALKING and not is_running:
                        _enter_state(State.WALKING)
                # Rotate visual toward movement direction
                if velocity.length() > 0.1:
                        var target_yaw := atan2(velocity.x, velocity.z)
                        visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, rotation_speed * delta)

        move_and_slide()

func _get_movement_input() -> Vector2:
        # Reads from InputMap (keyboard/controller) AND from the touch joystick
        # (which writes to a shared Input vector via TouchControls).
        var v := Vector2.ZERO
        v.x = Input.get_axis("move_left", "move_right")
        v.y = Input.get_axis("move_forward", "move_back")
        # TouchControls updates Input via _set_movement_input()
        if v == Vector2.ZERO:
                v = _touch_movement_vector
        return v

# TouchControls writes here — left floating joystick
var _touch_movement_vector: Vector2 = Vector2.ZERO
func set_touch_movement(v: Vector2) -> void:
        _touch_movement_vector = v.limit_length(1.0)

func _is_run_input(input_vector: Vector2) -> bool:
        # Push past threshold to run (GDD Section 10.1)
        # Keeps the left thumb free — no run button needed.
        return input_vector.length() > 0.85

func _camera_relative_direction(input_vector: Vector2) -> Vector3:
        if _camera_node == null:
                return Vector3(input_vector.x, 0, -input_vector.y)
        var cam_basis := _camera_node.global_transform.basis
        var forward := -cam_basis.z
        forward.y = 0
        forward = forward.normalized()
        var right := cam_basis.x
        right.y = 0
        right = right.normalized()
        return (forward * -input_vector.y + right * input_vector.x).normalized()

func _apply_deceleration(delta: float) -> void:
        velocity = velocity.move_toward(Vector3.ZERO, deceleration * delta)

# --- Combat states ---
func _process_combat_state(delta: float) -> void:
        # During a combat action, movement is reduced or zero.
        # The state machine auto-transitions back to IDLE when the action completes.
        match current_state:
                State.PUNCH:
                        velocity = velocity.move_toward(Vector3.ZERO, deceleration * 2.0 * delta)
                        move_and_slide()
                        if _state_timer >= 0.4:
                                _enter_state(State.IDLE)
                State.HEAVY_ATTACK:
                        velocity = velocity.move_toward(Vector3.ZERO, deceleration * 1.5 * delta)
                        move_and_slide()
                        if _state_timer >= 0.7:
                                _enter_state(State.IDLE)
                State.KICK:
                        velocity = velocity.move_toward(Vector3.ZERO, deceleration * 2.0 * delta)
                        move_and_slide()
                        if _state_timer >= 0.5:
                                _enter_state(State.IDLE)
                State.DODGE:
                        # Dodge applies a burst of velocity in the input direction
                        if _state_timer < 0.2:
                                move_and_slide()
                        else:
                                velocity = velocity.move_toward(Vector3.ZERO, deceleration * 3.0 * delta)
                                move_and_slide()
                                if _state_timer >= 0.45:
                                        _enter_state(State.IDLE)

func _process_interact(delta: float) -> void:
        velocity = velocity.move_toward(Vector3.ZERO, deceleration * delta)
        move_and_slide()
        if _state_timer >= 0.3:
                _enter_state(State.IDLE)

func _process_hit_react(delta: float) -> void:
        velocity = velocity.move_toward(Vector3.ZERO, deceleration * delta)
        move_and_slide()
        if _state_timer >= 0.4:
                _enter_state(State.IDLE)

# --- State transitions ---
func _enter_state(new_state: int) -> void:
        if new_state == current_state:
                return
        current_state = new_state
        _state_timer = 0.0
        match new_state:
                State.PUNCH:
                        AudioManager.play_sfx("punch_swing")
                        _state_lock_until = Time.get_ticks_msec() / 1000.0 + 0.2
                        _play_discipline_animation("punch")
                State.HEAVY_ATTACK:
                        _state_lock_until = Time.get_ticks_msec() / 1000.0 + 0.4
                        _play_discipline_animation("heavy")
                State.KICK:
                        _state_lock_until = Time.get_ticks_msec() / 1000.0 + 0.25
                        _play_discipline_animation("kick")
                State.DODGE:
                        AudioManager.play_sfx("dodge")
                        _state_lock_until = Time.get_ticks_msec() / 1000.0 + 0.25
                        _play_discipline_animation("dodge")
                        # Apply dodge burst
                        var input_vector := _get_movement_input()
                        if input_vector != Vector2.ZERO:
                                var dir := _camera_relative_direction(input_vector)
                                velocity = dir * run_speed * 1.5
                State.HIT_REACT:
                        _state_lock_until = Time.get_ticks_msec() / 1000.0 + 0.3
                        _play_discipline_animation("hit_react")
                State.INTERACT:
                        _state_lock_until = Time.get_ticks_msec() / 1000.0 + 0.2
                State.IDLE:
                        _play_discipline_animation("idle")
                State.WALKING:
                        _play_discipline_animation("walk")
                State.RUNNING:
                        _play_discipline_animation("run")

func _play_discipline_animation(action: String) -> void:
        # PLACEHOLDER: the Grab3D Casual Man rig has walk and run animations.
        # Combat animations are hand-keyed or adapted from CMU/Mixamo in full production.
        # For the vertical slice, animation names map to a small placeholder set.
        if animation_player == null:
                return
        var anim_name := action
        if current_discipline != Discipline.BRAWLER:
                anim_name = Discipline.keys()[current_discipline].to_lower() + "_" + action
        # Try to play; if the animation doesn't exist, no-op (placeholder).
        if animation_player.has_animation(anim_name):
                animation_player.play(anim_name)
        elif animation_player.has_animation(action):
                animation_player.play(action)
        # Else: silent no-op — documented as a stub in the Gate 4 report.

# --- Input ---
func _unhandled_input(event: InputEvent) -> void:
        if GameManager.highest_active_context() == "cinematic":
                return  # Cinematic context blocks gameplay input
        if current_state in [State.PUNCH, State.HEAVY_ATTACK, State.KICK, State.DODGE, State.HIT_REACT, State.INTERACT]:
                # Buffer the input if we're in a state lock
                if event.is_action_pressed("punch") or event.is_action_pressed("heavy_attack") \
                                or event.is_action_pressed("kick") or event.is_action_pressed("dodge") \
                                or event.is_action_pressed("interact"):
                        _input_buffer.append(event)
                return

        if event.is_action_pressed("punch"):
                _enter_state(State.PUNCH)
        elif event.is_action_pressed("heavy_attack"):
                _enter_state(State.HEAVY_ATTACK)
        elif event.is_action_pressed("kick"):
                _enter_state(State.KICK)
        elif event.is_action_pressed("dodge"):
                if _in_combat:
                        _enter_state(State.DODGE)
                else:
                        # B outside combat = contextual interact
                        _attempt_interact()
        elif event.is_action_pressed("interact"):
                _attempt_interact()

func _drain_input_buffer() -> void:
        while _input_buffer.size() > 0:
                var event: InputEvent = _input_buffer.pop_front()
                _unhandled_input(event)

func _attempt_interact() -> void:
        # Find interactable in range
        var space := get_world_3d().direct_space_state
        var origin := global_position + Vector3.UP * 1.0
        var nearest_interactable: Node = null
        var nearest_dist := 2.0  # max interact distance
        # Use a simple area overlap check
        var area := $InteractionArea as Area3D
        if area:
                var bodies := area.get_overlapping_bodies()
                for b in bodies:
                        if b.has_method("interact"):
                                var d := global_position.distance_to(b.global_position)
                                if d < nearest_dist:
                                        nearest_dist = d
                                        nearest_interactable = b
        if nearest_interactable:
                _enter_state(State.INTERACT)
                nearest_interactable.interact(self)

# --- Damage ---
func take_damage(amount: int, _from_direction: Vector3 = Vector3.ZERO) -> void:
        if current_state == State.DODGE:
                return  # i-frames during dodge
        current_health = max(0, current_health - amount)
        AudioManager.play_sfx("heavy_hit")
        if current_health <= 0:
                # Knocked down — reload from last checkpoint
                _enter_state(State.KNOCKED_DOWN)
                call_deferred("_reload_checkpoint")
        else:
                _enter_state(State.HIT_REACT)

func _reload_checkpoint() -> void:
        # Restore from last save
        var data := SaveSystem.load_game()
        if data.has("player_state"):
                var ps: Dictionary = data["player_state"]
                if ps.has("position"):
                        var pos: Array = ps["position"]
                        global_position = Vector3(pos[0], pos[1], pos[2])
                if ps.has("health"):
                        current_health = int(ps["health"])
        _enter_state(State.IDLE)

# --- Combat context ---
func set_in_combat(value: bool) -> void:
        _in_combat = value

func set_nearest_enemy(enemy: Node) -> void:
        _nearest_enemy = enemy

# --- Save state ---
func get_save_state() -> Dictionary:
        return {
                "position": [global_position.x, global_position.y, global_position.z],
                "health": current_health,
                "current_discipline": current_discipline,
                "weapon": _weapon_node.resource_path if _weapon_node else null,
        }
