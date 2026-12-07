@tool
extends Button

@export var error_icon: TextureRect:
	set(val):
		error_icon = val
		update_configuration_warnings()

@export var join_mode_options: OptionButton:
	set(val):
		join_mode_options = val
		update_configuration_warnings()

@export var require_password_check_button: CheckBox:
	set(val):
		require_password_check_button = val
		update_configuration_warnings()

@export var password_line_edit: LineEdit:
	set(val):
		password_line_edit = val
		update_configuration_warnings()

@export var max_players_line_edit: LineEdit:
	set(val):
		max_players_line_edit = val
		update_configuration_warnings()


func _ready() -> void:
	if Engine.is_editor_hint():
		update_configuration_warnings()
		return

	button_down.connect(_on_button_down)

	if not Steamworks.is_online():
		disabled = true
		tooltip_text = "Cannot host when steam is disabled or inactive!"



func _get_host_errors() -> String:
	var errorText: String = ""
	if not Steamworks.is_online():
		errorText += "\n\tSteam is not connected or user is not logged in."


	return errorText


func _update_errors() -> void:
	var errorText: String = _get_host_errors()

	if errorText.is_empty():
		disabled = false
		tooltip_text = "Press to Host"
		if error_icon:
			error_icon.hide()
	else:
		disabled = true
		errorText = "Unable to host: " + errorText
		tooltip_text = errorText
		if error_icon:
			error_icon.tooltip_text = errorText
			error_icon.show()



func _on_button_down() -> void:
	if disabled:
		return

	if Lobby.initiate_lobby(SteamMultiplayerLobby.new(0, true)):
		Log.pprint("Successfully initiated SteamMultiplayerLobby")
	else:
		Log.pprint("Failed to initiate SteamMultiplayerLobby")


#
# ---- Editor ----
#

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if not error_icon:
		warnings.append("error_icon not set")
	if not join_mode_options:
		warnings.append("join_mode_options not set")
	if not require_password_check_button:
		warnings.append("require_password_check_button not set")
	if not password_line_edit:
		warnings.append("password_line_edit not set")
	if not max_players_line_edit:
		warnings.append("max_players_line_edit not set")

	return warnings
