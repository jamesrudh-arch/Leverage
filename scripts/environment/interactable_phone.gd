# LEVERAGE: CINDER CITY — Interactable Phone (the workbench phone)
# The phone that rings automatically during the opening.
# Marcus picks it up via the PhoneCallDirector; this node is the physical prop
# that the pickup animation targets.
extends RigidBody3D
class_name InteractablePhone

var _picked_up: bool = false

func _ready() -> void:
	add_to_group("interactable")
	# The phone is kinematic during the opening (it sits on the workbench)
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	freeze = true

func interact(_player: Player) -> void:
	# This is a fallback. The first call is AUTOMATIC and does not require a tap.
	# Brief Section 5.4: "The player must not be required to tap an answer button for this first call."
	# This interact() exists only for outgoing calls after Act II.
	pass

func pick_up_by(player: Player) -> void:
	if _picked_up:
		return
	_picked_up = true
	# Attach to the player's hand bone (PLACEHOLDER: parent to player visual)
	# In the full vertical slice with the Grab3D model, this attaches to the
	# right-hand bone with IK and the hand-keyed finger contact animation.
	var hand := player.visual.get_node_or_null("RightHandAttachment")
	if hand:
		# Reparent to the hand attachment
		var current_parent := get_parent()
		current_parent.remove_child(self)
		hand.add_child(self)
		global_position = hand.global_position
	# Lock to the hand
	freeze = true

func ring() -> void:
	# Visual: emit a glow / screen light effect
	# PLACEHOLDER: scale pulse
	var tween := create_tween()
	tween.tween_property(self, "scale", scale * 1.1, 0.2)
	tween.tween_property(self, "scale", scale, 0.2)
	tween.set_loops(0)  # ring until picked up
