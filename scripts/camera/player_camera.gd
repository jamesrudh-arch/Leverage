# LEVERAGE: CINDER CITY — Player Camera
# Follow camera with collision spheres, soft aim assist in combat, directed blends for cinematics.
# PROPOSED per GDD Section 10.2.
extends Node3D
class_name PlayerCamera

@export var follow_target: NodePath = ^"../Player"
@export var follow_offset: Vector3 = Vector3(0, 2.5, 4.5)
@export var rotation_speed: float = 8.0
@export var min_pitch: float = -1.2  # radians, looking down limit
@export var max_pitch: float = 0.6   # radians, looking up limit
@export var collision_radius: float = 0.4
@export var soft_aim_assist_strength: float = 0.3  # 0 = off, 1 = full lock

var _target_node: Node3D = null
var _camera: Camera3D = null
var _yaw: float = 0.0
var _pitch: float = -0.3
var _current_offset: Vector3 = Vector3.ZERO

func _ready() -> void:
	_camera = $Camera3D as Camera3D
	if _camera == null:
		push_warning("PlayerCamera: no Camera3D child found")
	if follow_target.is_empty():
		# Try to find player by group
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			_target_node = players[0] as Node3D
	else:
		_target_node = get_node(follow_target) as Node3D
	_current_offset = follow_offset

func _physics_process(delta: float) -> void:
	if _target_node == null or _camera == null:
		return

	# Camera look input — right stick (controller) or right touch zone
	var look_input := Vector2.ZERO
	look_input.x = Input.get_axis("camera_left", "camera_right")
	look_input.y = Input.get_axis("camera_up", "camera_down")
	# Touch camera (set by TouchControls)
	if look_input == Vector2.ZERO:
		look_input = _touch_look_vector

	var sensitivity := Settings.camera_sensitivity
	if Settings.camera_invert_x:
		look_input.x = -look_input.x
	if Settings.camera_invert_y:
		look_input.y = -look_input.y

	_yaw += look_input.x * rotation_speed * sensitivity * delta
	_pitch = clamp(_pitch + look_input.y * rotation_speed * sensitivity * delta, min_pitch, max_pitch)

	# Soft aim assist: bias yaw toward nearest enemy during combat
	if soft_aim_assist_strength > 0.0 and _target_node.has_method("set_nearest_enemy"):
		var player := _target_node as Player
		if player._nearest_enemy != null:
			var to_enemy: Vector3 = player._nearest_enemy.global_position - _target_node.global_position
			var desired_yaw := atan2(to_enemy.x, to_enemy.z)
			_yaw = lerp_angle(_yaw, desired_yaw, soft_aim_assist_strength * delta)

	# Compute desired camera position with collision
	var target_pos := _target_node.global_position
	var offset_rotated := _current_offset.rotated(Vector3.UP, _yaw)
	offset_rotated = offset_rotated.rotated(Vector3.RIGHT.rotated(Vector3.UP, _yaw), _pitch)
	var desired_cam_pos := target_pos + offset_rotated

	# Collision check — prevent camera from clipping through walls
	var collision_check_end := target_pos + Vector3.UP * 1.5  # look at player's head
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(collision_check_end, desired_cam_pos, 0xFFFFFFFF, [_target_node])
	var result := space.intersect_ray(query)
	if result.size() > 0:
		var hit_pos: Vector3 = result["position"]
		desired_cam_pos = hit_pos + (collision_check_end - hit_pos).normalized() * collision_radius

	_camera.global_position = _camera.global_position.lerp(desired_cam_pos, 10.0 * delta)

	# Look at player's head
	var look_target := target_pos + Vector3.UP * 1.5
	_camera.look_at(look_target, Vector3.UP)

# TouchControls writes here — right floating look zone
var _touch_look_vector: Vector2 = Vector2.ZERO
func set_touch_look(v: Vector2) -> void:
	_touch_look_vector = v

# --- Directed camera (for cinematics) ---
func set_directed_position(pos: Vector3, look_at: Vector3, blend_time: float = 0.3) -> void:
	# Blend to a directed position over blend_time seconds.
	# Used by the cinematic director for the opening 30 seconds.
	var tween := create_tween()
	tween.tween_property(_camera, "global_position", pos, blend_time)
	tween.parallel().tween_method(_directed_look_at.bind(look_at), 0.0, 1.0, blend_time)

func _directed_look_at(_t: float, target: Vector3) -> void:
	if _camera:
		_camera.look_at(target, Vector3.UP)
