extends Panel

## TODO CONSIDER ADDING SUPPORT FOR LEVEL-SPECIFIC INFO BUBBLES - like for controlls and author and such
## via exported property... or?

## TODO Consider refactoring to an autoload.

func _input(event: InputEvent) -> void:
	if (event.is_action_pressed(&"ui_menu") or event.is_action_pressed(&"ui_cancel")) and not visible:
		show()
		get_window().set_input_as_handled()
		
