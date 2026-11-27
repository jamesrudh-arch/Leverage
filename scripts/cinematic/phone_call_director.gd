# LEVERAGE: CINDER CITY — Phone Call Director
# Drives the automatic first call. LOCKED by brief Section 6 (verbatim dialogue).
# The call is AUTOMATIC — no tap to answer (brief Section 5.4).
extends Node
class_name PhoneCallDirector

# The approved first-call dialogue, verbatim from brief Section 6.
# Each line has: speaker, text, vo_key, duration (seconds).
const LINES: Array = [
        { "speaker": "MARCUS", "text": "Hey. You all right?", "vo": "marcus_1", "duration": 2.0, "actor": "marcus" },
        { "speaker": "ELI", "text": "Marcus, listen to me. I think someone's following me.", "vo": "brother_1", "duration": 4.0, "actor": "brother" },
        { "speaker": "MARCUS", "text": "Where are you?", "vo": "marcus_2", "duration": 1.5, "actor": "marcus" },
        { "speaker": "ELI", "text": "I don't know. I thought I lost them, but they're here. Marcus, don't come looking for me.", "vo": "brother_2", "duration": 5.0, "actor": "brother" },
        { "speaker": "MARCUS", "text": "What? Tell me what you can see. I'll come get you.", "vo": "marcus_3", "duration": 3.5, "actor": "marcus" },
        { "speaker": "ELI", "text": "Wait. Someone's at the door. I have to go.", "vo": "brother_3", "duration": 3.0, "actor": "brother" },
        { "speaker": "MARCUS", "text": "No, wait. Stay on the line. Hello?", "vo": "marcus_4", "duration": 3.0, "actor": "marcus" },
]

signal line_started(index: int, line: Dictionary)
signal call_ended()
signal phone_picked_up()

var _current_line: int = -1
var _line_timer: float = 0.0
var _ringing: bool = false
var _picked_up: bool = false
var _call_active: bool = false
var _captions_node: CaptionDisplay = null

func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        set_process(false)

func start_ringing() -> void:
        # Brief Section 5.4: phone rings and vibrates automatically.
        # Display shows incoming; white light is visible.
        _ringing = true
        AudioManager.play_sfx("phone_ring")
        AudioManager.vibrate(200)
        # Ring for 2 seconds, then Marcus picks up automatically (no tap required)
        await get_tree().create_timer(2.0).timeout
        if _ringing:
                _perform_pickup()

func _perform_pickup() -> void:
        if _picked_up:
                return
        _picked_up = true
        _ringing = false
        AudioManager.play_sfx("phone_pickup")
        phone_picked_up.emit()
        # Brief Section 5.4: Marcus physically picks up the phone and brings it to ear.
        # This triggers the hand-keyed phone-pickup animation on the player visual.
        _trigger_pickup_animation()
        # Start the conversation after a brief pause for the pickup animation
        await get_tree().create_timer(0.8).timeout
        _start_conversation()

func _trigger_pickup_animation() -> void:
        # PLACEHOLDER: in the full vertical slice with the Grab3D model,
        # this plays the hand-keyed phone-pickup animation on Marcus's rig.
        # For now, signal any listening visual node.
        var players := get_tree().get_nodes_in_group("player")
        for p in players:
                if p is Player and p.visual.has_method("play_phone_pickup"):
                        p.visual.play_phone_pickup()

func _start_conversation() -> void:
        _call_active = true
        _current_line = 0
        _line_timer = 0.0
        set_process(true)
        GameManager.push_context("phone_dialogue")
        _play_current_line()

func _play_current_line() -> void:
        if _current_line < 0 or _current_line >= LINES.size():
                _end_call()
                return
        var line: Dictionary = LINES[_current_line]
        AudioManager.play_vo(line["vo"])
        line_started.emit(_current_line, line)
        if _captions_node:
                _captions_node.show_caption(line["speaker"], line["text"])

func _process(delta: float) -> void:
        if not _call_active:
                return
        _line_timer += delta
        if _current_line >= 0 and _current_line < LINES.size():
                var current_duration: float = LINES[_current_line]["duration"]
                if _line_timer >= current_duration:
                        _current_line += 1
                        _line_timer = 0.0
                        if _current_line < LINES.size():
                                _play_current_line()
                        else:
                                _end_call()

func _end_call() -> void:
        _call_active = false
        set_process(false)
        GameManager.pop_context("phone_dialogue")
        if _captions_node:
                _captions_node.hide_caption()
        call_ended.emit()
        # Transition to play
        GameManager.set_flow_state(GameManager.FlowState.TRANSITION_TO_PLAY)

func set_captions_node(node: CaptionDisplay) -> void:
        _captions_node = node
