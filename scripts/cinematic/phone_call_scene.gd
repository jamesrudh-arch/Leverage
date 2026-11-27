# LEVERAGE: CINDER CITY — Phone Call Scene (3D)
# Uses the APPROVED provisional_pickup.glb and provisional_conversation.glb
# — real skinned mesh animations with baked 3D performance.
# Plays the approved ring, then the pickup animation, then the conversation
# animation with the approved VO. No tap required (LOCKED by brief Section 5.4).
extends Node3D
class_name PhoneCallScene

@onready var pickup_model: Node3D = $PickupModel
@onready var conversation_model: Node3D = $ConversationModel
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var camera: Camera3D = $Camera3D

const RING_DURATION: float = 2.0
const PICKUP_DURATION: float = 3.667  # from Jumboo docs
const CONVERSATION_DURATION: float = 24.36  # from Jumboo docs

func _ready() -> void:
	GameManager.set_flow_state(GameManager.FlowState.PHONE_CALL_AUTO)
	GameManager.push_context("phone_dialogue")
	# Start with the pickup model visible, conversation hidden
	pickup_model.visible = true
	conversation_model.visible = false
	# Start the phone ringing automatically — no tap required
	AudioManager.play_sfx("phone_ring")
	AudioManager.vibrate(200)
	# Wait for the ring, then trigger the pickup
	await get_tree().create_timer(RING_DURATION).timeout
	_perform_pickup()

func _perform_pickup() -> void:
	# Play the pickup animation
	AudioManager.play_sfx("phone_pickup")
	AudioManager.vibrate(50)
	# The pickup GLB has a baked animation — play it
	_play_animation_on_model(pickup_model, PICKUP_DURATION)
	# Wait for the pickup to complete, then switch to conversation
	await get_tree().create_timer(PICKUP_DURATION).timeout
	_start_conversation()

func _start_conversation() -> void:
	# Switch from pickup model to conversation model
	pickup_model.visible = false
	conversation_model.visible = true
	# Play the approved VO lines in sequence
	# The conversation GLB has the full baked animation including mouth movement
	_play_animation_on_model(conversation_model, CONVERSATION_DURATION)
	# Play each VO line at the right time (durations match the approved recording)
	_play_vo_sequence()

func _play_vo_sequence() -> void:
	# Line 1: Marcus "Hey. You all right?"
	AudioManager.play_vo("marcus_1")
	await get_tree().create_timer(2.0).timeout
	# Line 2: Eli "Marcus, listen to me. I think someone's following me."
	AudioManager.play_vo("brother_1")
	await get_tree().create_timer(4.0).timeout
	# Line 3: Marcus "Where are you?"
	AudioManager.play_vo("marcus_2")
	await get_tree().create_timer(1.5).timeout
	# Line 4: Eli "I don't know. I thought I lost them..."
	AudioManager.play_vo("brother_2")
	await get_tree().create_timer(5.0).timeout
	# Line 5: Marcus "What? Tell me what you can see..."
	AudioManager.play_vo("marcus_3")
	await get_tree().create_timer(3.5).timeout
	# Line 6: Eli "Wait. Someone's at the door. I have to go."
	AudioManager.play_vo("brother_3")
	await get_tree().create_timer(3.0).timeout
	# Line 7: Marcus "No, wait. Stay on the line. Hello?"
	AudioManager.play_vo("marcus_4")
	await get_tree().create_timer(3.0).timeout
	_end_call()

func _play_animation_on_model(model: Node3D, duration: float) -> void:
	# Find AnimationPlayer in the model and play its animation
	var anim_player := _find_animation_player(model)
	if anim_player and anim_player.has_animation(""):
		anim_player.play("")
	elif anim_player and anim_player.get_animation_list().size() > 0:
		var first_anim: StringName = anim_player.get_animation_list()[0]
		anim_player.play(first_anim)
	# If no AnimationPlayer, the model is static — that's OK for the placeholder

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var result := _find_animation_player(child)
		if result:
			return result
	return null

func _end_call() -> void:
	GameManager.pop_context("phone_dialogue")
	# Fade out, then transition to the warehouse (player control begins)
	var tween := create_tween()
	tween.tween_property(fade_overlay, "color:a", 1.0, 0.8)
	await get_tree().create_timer(0.8).timeout
	# Brief Section 5: phone call -> player control begins -> warehouse gameplay
	get_tree().change_scene_to_file("res://scenes/warehouse.tscn")
