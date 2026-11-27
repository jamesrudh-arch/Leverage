# LEVERAGE: CINDER CITY — Game Manager (Autoload)
# Controls the opening flow: studio identity -> title -> cinematic ->
# automatic phone call -> player control -> warehouse -> city.
#
# LOCKED: opening order per brief Section 5.
# The first call is AUTOMATIC and does NOT require a tap.
extends Node
# GameManager is an autoload singleton — accessed as 'GameManager' globally.
# No class_name (would conflict with singleton instance).

# --- Game flow states ---
enum FlowState {
        STUDIO_IDENTITY,
        TITLE_SCREEN,
        CINEMATIC,
        PHONE_CALL_AUTO,
        TRANSITION_TO_PLAY,
        WAREHOUSE,
        CITY_TRAVERSAL,
        COMBAT_ENCOUNTER,
        CHECKPOINT_SAVE,
        PAUSED,
}

signal flow_state_changed(old_state: FlowState, new_state: FlowState)
signal player_control_granted()
signal player_control_revoked()

var current_flow_state: FlowState = FlowState.STUDIO_IDENTITY
var _player_node: Node3D = null
var _current_scene_root: Node = null

# Context priority — LOCKED by brief Section 13.
# Higher number = higher priority.
const CONTEXT_PRIORITY: Dictionary = {
        "system_interruption": 100,
        "cinematic": 90,
        "required_choice": 80,
        "phone_dialogue": 70,
        "menu_map": 60,
        "exploration": 50,
        "combat": 40,
        "vehicle": 30,
}

var _active_contexts: Dictionary = {}  # context_name -> priority

func _ready() -> void:
        # Connect to OS interruption signals — LOCKED by brief Section 26.
        # On iOS, NOTIFICATION_WM_CLOSE_REQUEST fires when the OS wants to background us.
        # The save system must write before suspension.
        process_mode = Node.PROCESS_MODE_ALWAYS
        _apply_frame_rate_governor()
        _apply_render_scale()
        # Start at studio identity — the run/main_scene in project.godot points there.

func _apply_frame_rate_governor() -> void:
        # Frame-rate governor — LOCKED by brief Section 27 (performance and device validation).
        # Without this, iPhone 15 Pro Max overheats at 120 FPS (documented in Gate 1 Section 2.3).
        # Cap at 30 FPS on minimum spec, 60 FPS on ideal spec.
        var target_fps: int = 60
        if OS.has_feature("mobile"):
                # On mobile, default to 30 FPS for thermal safety; bump to 60 if the device supports it.
                target_fps = 30
        Engine.max_fps = target_fps
        # Note: low-power mode is handled by the OS power management, not Engine.max_fps_low_power_mode (not in Godot 4.4).

func _apply_render_scale() -> void:
        # Render-scale setting — PROPOSED per Upgrade Plan recommendation 3.
        # Scale 3D resolution down on minimum-spec devices for performance.
        # 1.0 = native, 0.75 = three-quarter, 0.5 = half.
        var rs: float = Settings.render_scale
        get_viewport().scaling_3d_scale = rs

func set_flow_state(new_state: FlowState) -> void:
        if new_state == current_flow_state:
                return
        var old := current_flow_state
        current_flow_state = new_state
        flow_state_changed.emit(old, new_state)
        match new_state:
                FlowState.PHONE_CALL_AUTO:
                        # The automatic call does NOT require a tap.
                        # This is LOCKED by brief Section 5.4.
                        _revoke_player_control()
                FlowState.TRANSITION_TO_PLAY:
                        # Brief Section 5.5: hand control without an unexplained spatial jump.
                        # A single 'Move' prompt fades after first touch.
                        _grant_player_control()
                FlowState.PAUSED:
                        _revoke_player_control()
                FlowState.WAREHOUSE, FlowState.CITY_TRAVERSAL, FlowState.COMBAT_ENCOUNTER:
                        _grant_player_control()

func _grant_player_control() -> void:
        if _player_node:
                _player_node.set_process_input(true)
                _player_node.set_process(true)
        player_control_granted.emit()

func _revoke_player_control() -> void:
        if _player_node:
                _player_node.set_process_input(false)
        player_control_revoked.emit()

func register_player(player: Node3D) -> void:
        _player_node = player

func register_scene_root(root: Node) -> void:
        _current_scene_root = root

# --- Context priority system ---
func push_context(context_name: String) -> void:
        var priority: int = CONTEXT_PRIORITY.get(context_name, 0)
        if priority > 0:
                _active_contexts[context_name] = priority

func pop_context(context_name: String) -> void:
        _active_contexts.erase(context_name)

func highest_active_context() -> String:
        var highest_name := ""
        var highest_priority := -1
        for ctx in _active_contexts:
                if _active_contexts[ctx] > highest_priority:
                        highest_priority = _active_contexts[ctx]
                        highest_name = ctx
        return highest_name

# --- iOS interruption handling ---
func _notification(what: int) -> void:
        # LOCKED by brief Section 26 — must save before suspension.
        if what == NOTIFICATION_WM_CLOSE_REQUEST:
                SaveSystem.save_game(true)
        elif what == MainLoop.NOTIFICATION_APPLICATION_PAUSED:
                # App backgrounded on iOS.
                SaveSystem.save_game(true)
        elif what == MainLoop.NOTIFICATION_APPLICATION_RESUMED:
                # App returned to foreground — verify save integrity.
                SaveSystem.verify_save_integrity()
