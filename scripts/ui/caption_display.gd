# LEVERAGE: CINDER CITY — Caption Display
# Shows the current speaker and their line, with accessibility-driven styling.
# LOCKED by brief Section 22 — captions on by default, adjustable size and background.
extends CanvasLayer
class_name CaptionDisplay

var _label: Label = null
var _background: ColorRect = null
var _speaker_label: Label = null
var _container: VBoxContainer = null

func _ready() -> void:
        layer = 15  # above HUD
        _build_ui()

func _build_ui() -> void:
        _background = ColorRect.new()
        _background.color = Color(0, 0, 0, 0.5)  # semi-transparent by default
        _background.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(_background)

        _container = VBoxContainer.new()
        _container.mouse_filter = Control.MOUSE_FILTER_IGNORE
        _container.alignment = BoxContainer.ALIGNMENT_END
        add_child(_container)

        _speaker_label = Label.new()
        _speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _speaker_label.add_theme_color_override("font_color", Color("D87A2A"))
        _container.add_child(_speaker_label)

        _label = Label.new()
        _label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        _label.add_theme_color_override("font_color", Color("F2E6C2"))
        _container.add_child(_label)

        _apply_settings()
        _reposition()

func _apply_settings() -> void:
        # Subtitle size: 0=small, 1=medium, 2=large, 3=extra-large
        var size_pt: int = Settings.get_subtitle_size_pt()
        _label.add_theme_font_size_override("font_size", size_pt)
        _speaker_label.add_theme_font_size_override("font_size", size_pt - 4)
        # Background
        match Settings.subtitle_background:
                0: _background.color = Color(0, 0, 0, 0)
                1: _background.color = Color(0, 0, 0, 0.5)
                2: _background.color = Color(0, 0, 0, 0.85)
        _speaker_label.visible = Settings.speaker_labels

func _reposition() -> void:
        var vp_size := get_viewport().get_visible_rect().size
        var safe := Settings.get_safe_area(vp_size)
        # Position captions at the bottom of the safe area, centered
        var container_width: float = min(safe.size.x * 0.8, 800.0)
        _container.position = Vector2(
                safe.position.x + (safe.size.x - container_width) / 2.0,
                safe.position.y + safe.size.y - 200
        )
        _container.size = Vector2(container_width, 160)
        _background.position = _container.position - Vector2(20, 20)
        _background.size = _container.size + Vector2(40, 40)

func show_caption(speaker: String, text: String) -> void:
        _apply_settings()
        _reposition()
        _speaker_label.text = speaker if Settings.speaker_labels else ""
        _label.text = text
        _container.visible = true
        _background.visible = true

func hide_caption() -> void:
        _container.visible = false
        _background.visible = false

func show_sound_caption(text: String) -> void:
        # Important sound captions (phone rings, door opens, etc.)
        if not Settings.important_sound_captions:
                return
        show_caption("[sound]", text)
        # Auto-hide after 2 seconds
        await get_tree().create_timer(2.0).timeout
        hide_caption()
