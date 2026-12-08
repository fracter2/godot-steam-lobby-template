extends Node


const pre_game_lobby_preload: PackedScene = preload(PATHS.PRE_GAME_LOBBY)


func _enter_tree() -> void:
	Lobby.lobby_entered.connect(_load_da_scene)


func _load_da_scene() -> void:
	# NOTE Call deffered to avoid complaints when connecting through launch args
	get_tree().change_scene_to_packed.call_deferred(pre_game_lobby_preload)
