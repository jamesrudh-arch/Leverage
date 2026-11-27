# LEVERAGE: CINDER CITY — Floating Touch Joystick
# The thumb lands anywhere in the zone; the joystick recenters under the touch
# and tracks relative movement. Modern mobile expectation.
# PROPOSED per GDD Section 9.1.
extends Control
class_name TouchJoystick

enum Side { LEFT, RIGHT }
@export var side: int = Side.LEFT

var _active: bool = false
var _origin: Vector2 = Vector2.ZERO
var _current: Vector2 = Vector2.ZERO
var _max_radius: float = 120.0
var _prompt_label: Label = null
var _has_been_touched: bool = false

signal moved(vector: Vector2)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # use _input instead, so we own the touch
	set_anchors_preset(Control.PRESET_FULL_RECT)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)
	elif event is InputEventMouseButton and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		# Desktop testing — emulate touch from mouse
		if event.pressed and not _active:
			_origin = event.position
			_current = event.position
			_active = true
			_hide_prompt()
		elif event.pressed and _active:
			_current = event.position
			_emit_vector()
		elif not event.pressed and _active:
			_active = false
			moved.emit(Vector2.ZERO)
			# Also clear the player's touch movement
			_set_player_movement(Vector2.ZERO)

func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed and not _active:
		# Check if the touch is on our side of the screen
		var vp_size := get_viewport().get_visible_rect().size
		var on_our_side := false
		if side == Side.LEFT and event.position.x < vp_size.x / 2.0:
			on_our_side = true
		elif side == Side.RIGHT and event.position.x >= vp_size.x / 2.0:
			on_our_side = true
		if on_our_side:
			_origin = event.position
			_current = event.position
			_active = true
			_hide_prompt()
	elif not event.pressed and _active and event.position == _current:
		# Release
		_active = false
		moved.emit(Vector2.ZERO)
		_set_player_movement(Vector2.ZERO)

func _handle_drag(event: InputEventScreenDrag) -> void:
	if not _active:
		return
	if event.position.distance_to(_origin) > _max_radius * 2.0:
		# Touch moved too far — recenter under the new position
		_origin = event.position
	_current = event.position
	_emit_vector()

func _emit_vector() -> void:
	var delta: Vector2 = _current - _origin
	var clamped := delta.limit_length(_max_radius)
	var normalized: Vector2 = clamped / _max_radius
	moved.emit(normalized)
	_set_player_movement(normalized)

func _set_player_movement(v: Vector2) -> void:
	# Forward to the player node
	var players := get_tree().get_nodes_in_group("player")
	for p in players:
		if p is Player:
			p.set_touch_movement(v)
			return

func show_prompt(text: String) -> void:
	if _prompt_label == null:
		_prompt_label = Label.new()
		_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(_prompt_label)
	_prompt_label.text = text + "\n(thumbstick icon)"
	_prompt_label.size = size
	_prompt_label.position = Vector2.ZERO
	_prompt_label.visible = true
	if _has_been_touched:
		_prompt_label.visible = false

func _hide_prompt() -> void:
	_has_been_touched = true
	if _prompt_label:
		_prompt_label.visible = false
