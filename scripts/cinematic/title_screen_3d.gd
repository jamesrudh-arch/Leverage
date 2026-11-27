# LEVERAGE: CINDER CITY — Title Screen (3D)
# Uses the APPROVED LEVERAGE 3D title model (leverage_custom_3d.glb).
# Renders the 3D title with key + rim lighting, rotation, and fade transitions.
# Plays the approved title sting + ambient music. Waits for input, then transitions.
# LOCKED by brief Section 5.2: distinctive, legible title treatment, not default text.
extends Node3D
class_name TitleScreen3D

@onready var title_model: Node3D = $TitleModel
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var continue_prompt: Label = $ContinuePrompt
@onready var camera: Camera3D = $Camera3D

const FADE_TIME: float = 1.0

func _ready() -> void:
        GameManager.set_flow_state(GameManager.FlowState.TITLE_SCREEN)
        # Start faded in (black screen)
        fade_overlay.color = Color(0, 0, 0, 1)
        # Play the approved title sting, then ambient music
        AudioManager.play_sfx("title_sting")
        await get_tree().create_timer(1.5).timeout
        AudioManager.play_music_mode("title_ambient")
        # Animate the 3D title: fade in the scene + scale up the title
        title_model.scale = Vector3(0.01, 0.01, 0.01)
        var tween := create_tween()
        tween.set_parallel(true)
        tween.tween_property(fade_overlay, "color:a", 0.0, FADE_TIME)
        tween.tween_property(title_model, "scale", Vector3.ONE, FADE_TIME * 1.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
        # Slow rotation for visual interest
        var rot_tween := create_tween()
        rot_tween.set_loops()
        rot_tween.tween_property(title_model, "rotation:y", deg_to_rad(5), 3.0).set_trans(Tween.TRANS_SINE)
        rot_tween.tween_property(title_model, "rotation:y", deg_to_rad(-5), 3.0).set_trans(Tween.TRANS_SINE)
        # Show continue prompt after the title settles
        await get_tree().create_timer(FADE_TIME * 2 + 0.5).timeout
        _show_continue_prompt()

func _show_continue_prompt() -> void:
        continue_prompt.modulate.a = 1.0
        var tween := create_tween()
        tween.set_loops()
        tween.tween_property(continue_prompt, "modulate:a", 0.3, 0.8)
        tween.tween_property(continue_prompt, "modulate:a", 1.0, 0.8)

func _input(event: InputEvent) -> void:
        if event is InputEventScreenTouch and event.pressed:
                _proceed()
        elif event is InputEventKey and event.pressed:
                _proceed()
        elif event is InputEventJoypadButton and event.pressed:
                _proceed()

func _proceed() -> void:
        set_process_input(false)
        # Fade to black, then transition to the warehouse (which contains the cinematic)
        var tween := create_tween()
        tween.tween_property(fade_overlay, "color:a", 1.0, FADE_TIME)
        await get_tree().create_timer(FADE_TIME).timeout
        AudioManager.stop_music()
        get_tree().change_scene_to_file("res://scenes/phone_call.tscn")
