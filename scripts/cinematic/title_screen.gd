# LEVERAGE: CINDER CITY — Title Screen
# LEVERAGE and CINDER CITY presentation with a distinctive, legible treatment.
# LOCKED by brief Section 5.2 — not default text.
extends Control
class_name TitleScreen

@onready var fade_rect: ColorRect = $FadeRect
@onready var title_main: Label = $TitleMain
@onready var title_subtitle: Label = $TitleSubtitle
@onready var continue_prompt: Label = $ContinuePrompt

const FADE_TIME: float = 0.8

func _ready() -> void:
        GameManager.set_flow_state(GameManager.FlowState.TITLE_SCREEN)
        # Play the approved LEVERAGE title sting, then ambient music
        AudioManager.play_sfx("title_sting")
        await get_tree().create_timer(1.5).timeout
        AudioManager.play_music_mode("title_ambient")
        title_main.modulate.a = 0.0
        title_subtitle.modulate.a = 0.0
        continue_prompt.modulate.a = 0.0
        _animate_in()
        # After the title settles, pulse the continue prompt and wait for input
        await get_tree().create_timer(FADE_TIME * 2 + 0.5).timeout
        _show_continue_prompt()

func _animate_in() -> void:
        var tween := create_tween()
        # Title slides up from below and fades in
        title_main.position.y += 30
        tween.tween_property(title_main, "modulate:a", 1.0, FADE_TIME)
        tween.parallel().tween_property(title_main, "position:y", title_main.position.y - 30, FADE_TIME)
        # Subtitle appears with amber accent
        tween.tween_property(title_subtitle, "modulate:a", 1.0, FADE_TIME * 0.6)

func _show_continue_prompt() -> void:
        continue_prompt.modulate.a = 1.0
        var tween := create_tween()
        tween.tween_property(continue_prompt, "modulate:a", 0.3, 0.8)
        tween.tween_property(continue_prompt, "modulate:a", 1.0, 0.8)
        tween.set_loops()

func _input(event: InputEvent) -> void:
        if event is InputEventScreenTouch and event.pressed:
                _proceed()
        elif event is InputEventKey and event.pressed:
                _proceed()
        elif event is InputEventJoypadButton and event.pressed:
                _proceed()

func _proceed() -> void:
        set_process_input(false)
        var tween := create_tween()
        tween.tween_property(fade_rect, "color:a", 1.0, FADE_TIME)
        await get_tree().create_timer(FADE_TIME).timeout
        # Brief Section 5: title -> story cinematic -> automatic phone call -> player control
        get_tree().change_scene_to_file("res://scenes/warehouse.tscn")
