# LEVERAGE: CINDER CITY — City Edge scene (Cinder Yards exterior)
# Connected city traversal. Landmark: refinery flare stack.
# Brief Section 5: warehouse -> connected city traversal.
extends Node3D
class_name CityEdge

@onready var player: Player = $Player
@onready var camera_rig: PlayerCamera = $CameraRig
@onready var objective_trigger: Area3D = $ObjectiveTrigger

func _ready() -> void:
	GameManager.register_scene_root(self)
	GameManager.set_flow_state(GameManager.FlowState.CITY_TRAVERSAL)
	player.set_camera(camera_rig)
	# Add groups for camera/touch look discovery
	camera_rig.add_to_group("player_camera")
	player.add_to_group("player")
	objective_trigger.body_entered.connect(_on_objective_reached)
	# Brief Section 7.3: landmark-based navigation. The refinery flare stack
	# is the first landmark navigation cue, visible from this approach.
	# Save at scene entry (checkpoint)
	SaveSystem.save_game()

func _on_objective_reached(body: Node) -> void:
	if body is Player:
		# GDD Stage 1.2: find the delivery manifest with the brother's handwriting.
		# This is where the city edge objective completes and the next stage begins.
		# For the vertical slice, this is the end of the slice — display a completion card.
		_show_completion_card()

func _show_completion_card() -> void:
	# The vertical slice ends here. The full game continues into Kestrel Market (Act II).
	# Brief Section 30: no unrequested concluding remarks — but a vertical-slice completion
	# card is requested by the Gate 4 definition (label unfinished scope honestly).
	var label := Label.new()
	label.text = "Vertical slice — Stage 1.2 reached.\nThe full game continues into Kestrel Market (Act II)."
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color(0.949, 0.9, 0.761, 1))
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(label)
