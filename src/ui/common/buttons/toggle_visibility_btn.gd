@tool
extends Button

@export var target: CanvasItem:
	set(val):
		target = val
		update_configuration_warnings()

@export var hide_if_targeting_scene_root: bool = true:
	set(val):
		hide_if_targeting_scene_root = val
		_hide_if_targeting_root()

## TODO ADD OPTION TO SET DISABLED INSTEAD OF HIDING, AND ALSO OPTION FOR LOADING SCENE
## enum for actions

func _ready() -> void:
	# NOTE is OK even in editor!
	pressed.connect(toggle_vis)
	_hide_if_targeting_root()
	

func toggle_vis() -> void:
	if target:
		target.visible = not target.visible


func _hide_if_targeting_root() -> void:
	if target and target == get_tree().current_scene:
		hide()
	else: 
		show()


#
# ---- Editor ----
#

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if not target or not target.is_inside_tree():
		warnings.append("target not set")

	return warnings
