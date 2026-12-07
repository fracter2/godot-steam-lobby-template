@tool
extends Button

@export var target: CanvasItem:
	set(val):
		target = val
		update_configuration_warnings()


func _ready() -> void:
	# NOTE is OK even in editor!
	pressed.connect(toggle_vis)


func toggle_vis() -> void:
	if target:
		target.visible = not target.visible


#
# ---- Editor ----
#

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if not target or not target.is_inside_tree():
		warnings.append("target not set")

	return warnings
