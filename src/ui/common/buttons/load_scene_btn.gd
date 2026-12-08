extends Button

@export_file("*.tscn") var scene: String

func _enter_tree() -> void:
	pressed.connect(_load_da_scene)


func _load_da_scene() -> void:
	get_tree().change_scene_to_file(scene)
