# LEVERAGE: CINDER CITY — Studio Identity (3D)
# Uses the APPROVED D'YOUNGS GAMES 3D studio mark (dyoungs_studio_mark_3d.glb).
# Renders the 3D mark with proper lighting, rotation, and fade transitions.
# Plays the approved studio sting. Then transitions to the title screen.
# LOCKED by brief Section 5.1: polished studio presentation, not default text.
extends Node3D
class_name StudioIdentity3D

@onready var studio_mark: Node3D = $StudioMark
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var camera: Camera3D = $Camera3D
@onready var directional_light: DirectionalLight3D = $DirectionalLight3D

const DURATION: float = 4.0
const FADE_TIME: float = 0.8

func _ready() -> void:
	GameManager.set_flow_state(GameManager.FlowState.STUDIO_IDENTITY)
	# Start fully faded out
	fade_overlay.color = Color(0, 0, 0, 1)
	# Play the approved studio sting
	AudioManager.play_sfx("studio_sting")
	# Fade in the 3D scene
	var tween := create_tween()
	tween.tween_property(fade_overlay, "color:a", 0.0, FADE_TIME)
	# Animate the studio mark: scale up from 0 + slow rotation
	studio_mark.scale = Vector3.ZERO
	var scale_tween := create_tween()
	scale_tween.set_parallel(true)
	scale_tween.tween_property(studio_mark, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	scale_tween.tween_property(studio_mark, "rotation:y", TAU, DURATION).set_trans(Tween.TRANS_LINEAR)
	# Hold, then fade out
	await get_tree().create_timer(DURATION - FADE_TIME).timeout
	var fade_out_tween := create_tween()
	fade_out_tween.tween_property(fade_overlay, "color:a", 1.0, FADE_TIME)
	await get_tree().create_timer(FADE_TIME).timeout
	# Transition to title
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
