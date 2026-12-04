@tool
extends Control

@export var hide_behaviour: HIDE_BEHAVIOUR = HIDE_BEHAVIOUR.do_nothing

var current_visible_node: CanvasItem = null

enum HIDE_BEHAVIOUR {
	do_nothing,
	show_next_node,
	show_previous_node,
	show_first_node
}

func _enter_tree() -> void:
	child_entered_tree.connect(_connect_signals)
	child_exiting_tree.connect(_disconnect_signals)

#func _physics_process(_delta: float) -> void:
#	if Engine.is_editor_hint():

func _connect_signals(node: Node) -> void:
	if is_ancestor_of(node) and node is CanvasItem:
		var ci: CanvasItem = node as CanvasItem
		ci.visibility_changed.connect(_on_visibibility_changed.bind(ci))
		if ci.visible:
			_set_visible_to(ci)


func _disconnect_signals(node:Node) -> void:
	if is_ancestor_of(node) and node is CanvasItem:
		var ci: CanvasItem = node as CanvasItem

		if ci.visibility_changed.is_connected(_on_visibibility_changed.bind(ci)):
			ci.visibility_changed.disconnect(_on_visibibility_changed.bind(ci))
		if ci == current_visible_node:
			_apply_hide_behaviour()


func _on_visibibility_changed(ci: CanvasItem) -> void:
	if ci == current_visible_node and (not ci.visible):
		_apply_hide_behaviour()
	elif ci != current_visible_node and ci.visible:
		_set_visible_to(ci)


func _apply_hide_behaviour() -> void:
	assert(current_visible_node != null)

	match hide_behaviour:
		HIDE_BEHAVIOUR.do_nothing:
			pass # Lifes gud
		HIDE_BEHAVIOUR.show_next_node:
			_set_visible_to(_get_next_valid_node(current_visible_node))
		HIDE_BEHAVIOUR.show_previous_node:
			_set_visible_to(_get_next_valid_node(current_visible_node, true))
		HIDE_BEHAVIOUR.show_first_node:
			var first_child: CanvasItem = _get_first_valid_child()
			if first_child:
				_set_visible_to(first_child)


func _get_next_valid_node(node: CanvasItem, reverse: bool = false) -> CanvasItem:
	var direction: int = -1 if reverse else 1
	var from_i: int = node.get_index()
	var to_i: int = wrapi(from_i + direction, 0, get_child_count())
	var current: Node = get_child(to_i)

	while current != node:
		if current is CanvasItem:
			return current
		else:
			current = get_child(wrapi(to_i + direction, 0, get_child_count()))

	return node


func _get_first_valid_child() -> CanvasItem:
	for child: Node in get_children():
		if child is CanvasItem:
			return child

	return null


func _set_visible_to(node: CanvasItem) -> void:
	current_visible_node = node
	for child: Node in get_children():
		if child is CanvasItem and (child as CanvasItem).visible and child != current_visible_node:
			(child as CanvasItem).hide()

	# Try to avoid sending visibility_changed signal if not needed (tho not sure if it would)
	if not node.visible:
		node.show()
