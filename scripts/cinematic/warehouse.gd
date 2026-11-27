# LEVERAGE: CINDER CITY — Warehouse scene controller
# This scene loads AFTER the phone call scene ends.
# The phone call (with approved pickup/conversation animations + VO) plays in phone_call.tscn.
# Brief Section 5: phone call -> player control begins -> warehouse gameplay.
extends Node3D
class_name WarehouseScene

@onready var player: Player = $Player
@onready var camera_rig: PlayerCamera = $CameraRig
@onready var touch_controls: TouchControls = $TouchControls
@onready var exit_trigger: Area3D = $ExitTrigger

func _ready() -> void:
	GameManager.register_scene_root(self)
	# The phone call has ended; player control begins now.
	GameManager.set_flow_state(GameManager.FlowState.WAREHOUSE)
	# Wire up the player with the camera
	player.set_camera(camera_rig)
	camera_rig.follow_target = ^"../Player"
	# Show touch controls
	touch_controls.set_controls_visible(true)
	touch_controls.show_movement_prompt()
	# Start quiet exploration music
	AudioManager.play_music_mode("quiet")
	# Save at the start of warehouse gameplay (checkpoint)
	SaveSystem.save_game()
	# Exit trigger
	exit_trigger.body_entered.connect(_on_exit_triggered)
	# Activate enemies after a short delay (the warehouse intruders)
	call_deferred("_activate_enemies")

func _activate_enemies() -> void:
	await get_tree().create_timer(3.0).timeout
	player.set_in_combat(true)
	AudioManager.play_music_mode("action")
	var enemies: Array[Node] = $Enemies.get_children()
	for enemy: Node in enemies:
		if enemy is Enemy:
			enemy.set_process(true)
			enemy.set_physics_process(true)

func _on_exit_triggered(body: Node) -> void:
	if body is Player:
		GameManager.set_flow_state(GameManager.FlowState.CITY_TRAVERSAL)
		SaveSystem.save_game()
		get_tree().change_scene_to_file("res://scenes/city_edge.tscn")
