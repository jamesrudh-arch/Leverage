# LEVERAGE: CINDER CITY — HUD
# Minimal HUD: objective prompt at top, health arc around the button cluster.
# LOCKED by brief Section 22: HUD must not obscure action or controls.
extends CanvasLayer
class_name HUD

var _objective_label: Label = null
var _health_arc: Control = null  # placeholder for a custom-drawn health arc
var _phone_button: Button = null
var _map_button: Button = null

func _ready() -> void:
        layer = 5  # below touch controls and captions
        _build_ui()
        _apply_safe_area()
        get_viewport().size_changed.connect(_apply_safe_area)

func _build_ui() -> void:
        _objective_label = Label.new()
        _objective_label.text = "Find a way out of the warehouse"
        _objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _objective_label.add_theme_color_override("font_color", Color(0.949, 0.9, 0.761, 1))
        _objective_label.add_theme_font_size_override("font_size", 20)
        add_child(_objective_label)

        # Phone and map buttons — top corners
        _phone_button = Button.new()
        _phone_button.text = "[Phone]"
        _phone_button.add_theme_font_size_override("font_size", 16)
        _phone_button.add_theme_color_override("font_color", Color(0.949, 0.9, 0.761, 1))
        _phone_button.size = Vector2(100, 50)
        _phone_button.pressed.connect(_open_phone)
        add_child(_phone_button)

        _map_button = Button.new()
        _map_button.text = "[Map]"
        _map_button.add_theme_font_size_override("font_size", 16)
        _map_button.add_theme_color_override("font_color", Color(0.949, 0.9, 0.761, 1))
        _map_button.size = Vector2(100, 50)
        _map_button.pressed.connect(_open_map)
        add_child(_map_button)

func _apply_safe_area() -> void:
        var vp_size := get_viewport().get_visible_rect().size
        var safe := Settings.get_safe_area(vp_size)
        _objective_label.position = Vector2(safe.position.x + safe.size.x / 2.0 - 150, safe.position.y + 20)
        _objective_label.size = Vector2(300, 40)
        if Settings.left_handed_layout:
                _phone_button.position = Vector2(safe.position.x + safe.size.x - 110, safe.position.y + 20)
                _map_button.position = Vector2(safe.position.x + safe.size.x - 110, safe.position.y + 80)
        else:
                _phone_button.position = Vector2(safe.position.x + 10, safe.position.y + 20)
                _map_button.position = Vector2(safe.position.x + 10, safe.position.y + 80)

func set_objective(text: String) -> void:
        _objective_label.text = text

func _open_phone() -> void:
        GameManager.push_context("phone_dialogue")
        # PLACEHOLDER: open phone screen
        pass

func _open_map() -> void:
        GameManager.push_context("menu_map")
        # PLACEHOLDER: open map screen
        pass

func update_health(current: int, maximum: int) -> void:
        # The health arc around the button cluster — small amber arc that depletes.
        # PLACEHOLDER for the ColorArc node; in the full vertical slice this is a
        # custom-drawn arc that wraps around the bottom-right button cluster.
        if _health_arc:
                _health_arc.set_ratio(float(current) / float(maximum))
