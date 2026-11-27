# LEVERAGE: CINDER CITY — Warehouse scene controller
# Loads the cinematic director on ready, which drives the 8-shot opening,
# then triggers the automatic phone call, then grants player control.
# Brief Section 5 opening order LOCKED.
extends Node3D
class_name WarehouseScene

@onready var cinematic_director: CinematicDirector = $CinematicDirector
@onready var phone_call_director: PhoneCallDirector = $PhoneCallDirector
@onready var player: Player = $Player
@onready var camera_rig: PlayerCamera = $CameraRig
@onready var caption_display: CaptionDisplay = $CaptionDisplay
@onready var touch_controls: TouchControls = $TouchControls
@onready var hud: CanvasLayer = $HUD
@onready var exit_trigger: Area3D = $ExitTrigger

func _ready() -> void:
        GameManager.register_scene_root(self)
        GameManager.set_flow_state(GameManager.FlowState.CINEMATIC)
        # Wire up the phone call director with captions
        phone_call_director.set_captions_node(caption_display)
        # Wire up the player with the camera
        player.set_camera(camera_rig)
        # Add the player to the camera follow target
        camera_rig.follow_target = ^"../Player"
        # Hide touch controls during the cinematic
        touch_controls.set_controls_visible(false)
        # Connect the cinematic end signal
        cinematic_director.cinematic_ended.connect(_on_cinematic_ended)
        phone_call_director.call_ended.connect(_on_call_ended)
        # Exit trigger — when the player walks through the loading bay door
        exit_trigger.body_entered.connect(_on_exit_triggered)
        # Start the cinematic
        call_deferred("_start_cinematic")

func _start_cinematic() -> void:
        cinematic_director.start_cinematic(camera_rig, player)

func _on_cinematic_ended() -> void:
        # The cinematic director automatically triggers the phone call.
        # Brief Section 5: cinematic -> automatic incoming phone call
        pass

func _on_call_ended() -> void:
        # Brief Section 5: phone call -> player control begins -> warehouse gameplay
        GameManager.set_flow_state(GameManager.FlowState.WAREHOUSE)
        touch_controls.set_controls_visible(true)
        touch_controls.show_movement_prompt()
        # Start quiet exploration music
        AudioManager.play_music_mode("quiet")
        # Save at the start of warehouse gameplay (checkpoint)
        SaveSystem.save_game()
        # Spawn enemies (the warehouse intruders from GDD Stage 1.1)
        _activate_enemies()

func _activate_enemies() -> void:
        # The two warehouse intruders activate when the player approaches the loading bay
        # or after a 5-second delay, whichever comes first.
        await get_tree().create_timer(3.0).timeout
        player.set_in_combat(true)
        # Switch to action music when enemies appear
        AudioManager.play_music_mode("action")
        var enemies: Array[Node] = $Enemies.get_children()
        for enemy: Node in enemies:
                if enemy is Enemy:
                        enemy.set_process(true)
                        enemy.set_physics_process(true)

func _on_exit_triggered(body: Node) -> void:
        if body is Player:
                # Brief Section 5: warehouse gameplay -> connected city traversal
                GameManager.set_flow_state(GameManager.FlowState.CITY_TRAVERSAL)
                # Save before scene transition (checkpoint)
                SaveSystem.save_game()
                get_tree().change_scene_to_file("res://scenes/city_edge.tscn")
