# LEVERAGE: CINDER CITY — Touch Controls
# Left floating joystick (movement) + right floating look zone (camera)
# + four fixed action buttons (Y top, A left, B right, X bottom).
# LOCKED by brief Section 13: X/Y/A/B mapping is fixed.
# PROPOSED layout per GDD Section 9.1.
extends CanvasLayer
class_name TouchControls

signal action_pressed(action: String)
signal action_released(action: String)

var _movement_joystick: TouchJoystick
var _look_zone: TouchLookZone
var _buttons: Dictionary = {}  # action_name -> ActionButton
var _visible: bool = true

func _ready() -> void:
        layer = 10
        _build_controls()
        _apply_safe_area()
        # Re-apply safe area when the viewport resizes (device rotation, etc.)
        get_viewport().size_changed.connect(_apply_safe_area)

func _build_controls() -> void:
        _movement_joystick = TouchJoystick.new()
        _movement_joystick.side = TouchJoystick.Side.LEFT
        add_child(_movement_joystick)

        _look_zone = TouchLookZone.new()
        _look_zone.side = TouchLookZone.Side.RIGHT
        add_child(_look_zone)

        # Diamond layout: Y top, A left, B right, X bottom
        # Bottom-right cluster, sized to a comfortable thumb arc.
        _button("punch", "X", Vector2(0, 60))         # bottom
        _button("heavy_attack", "Y", Vector2(0, -60)) # top
        _button("kick", "A", Vector2(-55, 0))         # left
        _button("dodge", "B", Vector2(55, 0))         # right
        # B outside combat = interact (same button, context-dependent — handled by player.gd)

func _button(action: String, label_text: String, offset: Vector2) -> void:
        var btn := ActionButton.new()
        btn.action = action
        btn.label_text = label_text
        btn.position = offset
        _buttons[action] = btn
        add_child(btn)
        btn.pressed.connect(func(): action_pressed.emit(action))
        btn.released.connect(func(): action_released.emit(action))

func _apply_safe_area() -> void:
        var vp_size := get_viewport().get_visible_rect().size
        var safe := Settings.get_safe_area(vp_size)
        # Movement joystick: left half, vertically centered
        _movement_joystick.anchor_left = safe.position.x
        _movement_joystick.anchor_right = safe.position.x + (safe.size.x / 2.0)
        _movement_joystick.anchor_top = safe.position.y
        _movement_joystick.anchor_bottom = safe.position.y + safe.size.y
        # Look zone: right half (above the buttons)
        _look_zone.anchor_left = safe.position.x + (safe.size.x / 2.0)
        _look_zone.anchor_right = safe.position.x + safe.size.x
        _look_zone.anchor_top = safe.position.y
        _look_zone.anchor_bottom = safe.position.y + safe.size.y - 200  # leave space for buttons

        # Buttons: bottom-right corner, offset into safe area
        var button_cluster_origin := Vector2(
                safe.position.x + safe.size.x - 150,
                safe.position.y + safe.size.y - 150
        )
        if Settings.left_handed_layout:
                button_cluster_origin = Vector2(
                        safe.position.x + 150,
                        safe.position.y + safe.size.y - 150
                )
        for action in _buttons:
                var btn: ActionButton = _buttons[action]
                btn.position = button_cluster_origin + btn.layout_offset

func set_controls_visible(v: bool) -> void:
        _visible = v
        for child: Node in get_children():
                if child is Control:
                        child.visible = v

func show_movement_prompt() -> void:
        # GDD Section 14.3: a single 'Move' prompt fades after the player first touches the movement zone.
        # This is called by GameManager on TRANSITION_TO_PLAY.
        _movement_joystick.show_prompt("Move")
