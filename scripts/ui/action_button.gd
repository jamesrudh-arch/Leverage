# LEVERAGE: CINDER CITY — Action Button (X/Y/A/B)
# Fixed-position button in the bottom-right cluster. Respects safe area.
# LOCKED by brief Section 13: labels are X/Y/A/B and not remappable.
extends Control
class_name ActionButton

@export var action: String = "punch"
@export var label_text: String = "X"
@export var layout_offset: Vector2 = Vector2.ZERO

var _button: Button = null
var _pressed: bool = false

signal pressed()
signal released()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(90, 90)
	_button = Button.new()
	_button.text = label_text
	_button.size = Vector2(90, 90)
	_button.position = Vector2.ZERO
	_button.add_theme_font_size_override("font_size", 28)
	_button.add_theme_color_override("font_color", Color("F2E6C2"))
	_button.add_theme_color_override("font_pressed_color", Color("D87A2A"))
	_button.modulate = Color(1, 1, 1, 0.85)
	add_child(_button)
	_button.button_down.connect(_on_down)
	_button.button_up.connect(_on_up)

func _on_down() -> void:
	_pressed = true
	# Emit the action via Input — so the player's _unhandled_input receives it
	_simulate_action(true)
	pressed.emit()

func _on_up() -> void:
	_pressed = false
	_simulate_action(false)
	released.emit()

func _simulate_action(p: bool) -> void:
	# Use Input.action_press / action_release so the player's _unhandled_input gets it
	if p:
		Input.action_press(action)
	else:
		Input.action_release(action)

func set_highlight(on: bool) -> void:
	if on:
		_button.modulate = Color(1.2, 1.2, 1.2, 1.0)
	else:
		_button.modulate = Color(1, 1, 1, 0.85)
