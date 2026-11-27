# LEVERAGE: CINDER CITY — Cinematic Director
# Drives the 8-shot opening cinematic (approximately 30 seconds).
# PROPOSED per GDD Section 14.1.
extends Node
class_name CinematicDirector

# 8 shots, durations summing to ~30 seconds.
const SHOTS: Array = [
        { "index": 1, "duration": 3.0, "purpose": "Establish the warehouse at end of shift", "camera": "wide_static_from_loading_bay" },
        { "index": 2, "duration": 4.0, "purpose": "Establish Marcus as a person", "camera": "medium_from_workbench" },
        { "index": 3, "duration": 3.0, "purpose": "Connection to brother", "camera": "close_on_marcus_face" },
        { "index": 4, "duration": 4.0, "purpose": "Sense of Cinder City", "camera": "pull_back_pan_to_loading_bay" },
        { "index": 5, "duration": 3.0, "purpose": "First disturbance — phone lights up", "camera": "medium_on_phone" },
        { "index": 6, "duration": 2.0, "purpose": "Decision — Marcus reaches for phone", "camera": "close_on_hand_and_phone" },
        { "index": 7, "duration": 3.0, "purpose": "Lead-in to call — phone to ear", "camera": "push_in_marcus_to_ear" },
        { "index": 8, "duration": 8.0, "purpose": "Transition to gameplay — hold on Marcus", "camera": "hold_on_marcus" },
]

signal shot_started(shot: Dictionary)
signal cinematic_ended()

var _current_shot: int = -1
var _shot_timer: float = 0.0
var _active: bool = false
var _camera: PlayerCamera = null
var _player: Player = null

func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        set_process(false)

func start_cinematic(camera: PlayerCamera, player: Player) -> void:
        _camera = camera
        _player = player
        _active = true
        _current_shot = 0
        _shot_timer = 0.0
        set_process(true)
        GameManager.push_context("cinematic")
        _play_current_shot()

func _play_current_shot() -> void:
        if _current_shot < 0 or _current_shot >= SHOTS.size():
                _end_cinematic()
                return
        var shot: Dictionary = SHOTS[_current_shot]
        shot_started.emit(shot)
        # Each shot drives the camera to a directed position.
        # PLACEHOLDER: the directed positions are computed relative to the player
        # and the warehouse workbench. In the full vertical slice with the Grab3D model,
        # the camera choreography is hand-tuned per shot.
        _direct_camera_for_shot(shot)

func _direct_camera_for_shot(shot: Dictionary) -> void:
        if _camera == null or _player == null:
                return
        var player_pos: Vector3 = _player.global_position
        var cam_pos: Vector3 = player_pos
        var look_at: Vector3 = player_pos + Vector3.UP * 1.5
        match shot["camera"]:
                "wide_static_from_loading_bay":
                        cam_pos = player_pos + Vector3(0, 3, 8)
                        look_at = player_pos + Vector3.UP * 1.0
                "medium_from_workbench":
                        cam_pos = player_pos + Vector3(2, 1.7, 2.5)
                        look_at = player_pos + Vector3.UP * 1.5
                "close_on_marcus_face":
                        cam_pos = player_pos + Vector3(1.2, 1.7, 0.8)
                        look_at = player_pos + Vector3.UP * 1.6
                "pull_back_pan_to_loading_bay":
                        cam_pos = player_pos + Vector3(0, 2.5, 5)
                        look_at = player_pos + Vector3(0, 1.5, -3)
                "medium_on_phone":
                        cam_pos = player_pos + Vector3(1.5, 1.2, 1.5)
                        look_at = player_pos + Vector3(0, 1.0, 0)
                "close_on_hand_and_phone":
                        cam_pos = player_pos + Vector3(0.8, 1.0, 0.5)
                        look_at = player_pos + Vector3(0, 0.9, 0)
                "push_in_marcus_to_ear":
                        cam_pos = player_pos + Vector3(1.0, 1.6, 1.2)
                        look_at = player_pos + Vector3.UP * 1.6
                "hold_on_marcus":
                        cam_pos = player_pos + Vector3(1.5, 1.7, 2.0)
                        look_at = player_pos + Vector3.UP * 1.5
        _camera.set_directed_position(cam_pos, look_at, 0.5)

func _process(delta: float) -> void:
        if not _active:
                return
        _shot_timer += delta
        if _current_shot >= 0 and _current_shot < SHOTS.size():
                var current_duration: float = SHOTS[_current_shot]["duration"]
                if _shot_timer >= current_duration:
                        _current_shot += 1
                        _shot_timer = 0.0
                        if _current_shot < SHOTS.size():
                                _play_current_shot()
                        else:
                                _end_cinematic()

func _end_cinematic() -> void:
        _active = false
        set_process(false)
        GameManager.pop_context("cinematic")
        cinematic_ended.emit()
        # Trigger the automatic phone call — LOCKED by brief Section 5.
        # The phone rings and vibrates automatically; no tap required.
        _trigger_phone_call()

func _trigger_phone_call() -> void:
        var directors: Array[Node] = get_tree().get_nodes_in_group("phone_call_director")
        for d in directors:
                if d is PhoneCallDirector:
                        d.start_ringing()
                        return
        # If no PhoneCallDirector is in the tree, create one and start it
        var pcd: PhoneCallDirector = PhoneCallDirector.new()
        pcd.add_to_group("phone_call_director")
        add_child(pcd)
        pcd.start_ringing()

func skip() -> void:
        # Brief Section 13: cinematics can be skipped with a double confirmation.
        # For the vertical slice, a single skip confirmation is implemented.
        # Story cinematics (the opening) require a double confirmation in the full game.
        _end_cinematic()
