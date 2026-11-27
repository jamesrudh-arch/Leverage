# LEVERAGE: CINDER CITY — Touch Look Zone
# Right half of the screen. A single-finger drag rotates the camera.
# Two-finger pinch is reserved for the map screen and is ignored here.
extends Control
class_name TouchLookZone

enum Side { LEFT, RIGHT }
@export var side: int = Side.RIGHT

var _active: bool = false
var _last_position: Vector2 = Vector2.ZERO
signal look_delta(delta: Vector2)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed and not _active:
			var vp_size := get_viewport().get_visible_rect().size
			var on_our_side := false
			if side == Side.LEFT and event.position.x < vp_size.x / 2.0:
				on_our_side = true
			elif side == Side.RIGHT and event.position.x >= vp_size.x / 2.0:
				on_our_side = true
			if on_our_side:
				_active = true
				_last_position = event.position
		elif not event.pressed and _active:
			_active = false
			_forward_look(Vector2.ZERO)
	elif event is InputEventScreenDrag and _active:
		var delta: Vector2 = event.position - _last_position
		_last_position = event.position
		# Normalize: scale by screen size for consistent feel
		var vp_size := get_viewport().get_visible_rect().size
		var normalized_delta := Vector2(delta.x / vp_size.x, delta.y / vp_size.y) * 4.0
		_forward_look(normalized_delta)

func _forward_look(v: Vector2) -> void:
	# Forward to PlayerCamera
	var cameras := get_tree().get_nodes_in_group("player_camera")
	for c in cameras:
		if c is PlayerCamera:
			c.set_touch_look(v)
			return
