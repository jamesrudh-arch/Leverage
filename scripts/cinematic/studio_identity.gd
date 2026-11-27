# LEVERAGE: CINDER CITY — Studio Identity controller
# Loads on game launch. D'YOUNGS GAMES studio identity, then transitions to title.
# LOCKED by brief Section 5.1: polished studio presentation, not default text.
extends Control
class_name StudioIdentity

@onready var fade_rect: ColorRect = $FadeRect
@onready var studio_label: Label = $StudioLabel
@onready var subtitle: Label = $Subtitle

const DURATION: float = 3.5  # total studio identity duration
const FADE_TIME: float = 0.6

func _ready() -> void:
        GameManager.set_flow_state(GameManager.FlowState.STUDIO_IDENTITY)
        # Animate the studio identity: fade in, hold, fade out
        _animate_in()
        await get_tree().create_timer(DURATION - FADE_TIME * 2).timeout
        _animate_out()
        await get_tree().create_timer(FADE_TIME).timeout
        _transition_to_title()

func _animate_in() -> void:
        # Play the approved D'YOUNGS GAMES studio sting
        AudioManager.play_sfx("studio_sting")
        studio_label.modulate.a = 0.0
        subtitle.modulate.a = 0.0
        var tween := create_tween()
        tween.tween_property(studio_label, "modulate:a", 1.0, FADE_TIME)
        tween.tween_property(subtitle, "modulate:a", 1.0, FADE_TIME)

func _animate_out() -> void:
        var tween := create_tween()
        tween.tween_property(fade_rect, "color:a", 1.0, FADE_TIME)

func _transition_to_title() -> void:
        # Brief Section 5: studio identity -> LEVERAGE title and CINDER CITY presentation
        get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
