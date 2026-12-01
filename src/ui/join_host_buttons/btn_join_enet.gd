extends Button


@export var ip_textbox: LineEdit
@export var port_textbox: LineEdit
@export var name_textbox: LineEdit

@export_group("Load Scene on Success")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var load_scene_on_success: bool = false
@export_file("*.tscn *.scn") var scene_path: String = ""

func _ready() -> void:
	pressed.connect(_on_pressed)
	if ip_textbox == null or port_textbox == null or name_textbox == null:
		disabled = true
		tooltip_text += "\nDISABLED: Not configured correctly!"

	# TODO MAKE WARNING APPEAR AND DISABLE WHEN INPUT PARAMETERS ARE BAD!


func _on_pressed() -> void:
	if not _is_target_valid():
		return

	var lobby: EnetMultiplayerLobby = _try_create_lobby_instance()
	if lobby == null:
		return

	var success: bool = Lobby.initiate_lobby(lobby)
	if success:
		get_tree().change_scene_to_file.call_deferred(scene_path)	# NOTE Call deffered to avoid complaints when connecting through launch args
	else:
		Log.pprint("join enet btn attempt got aborted (figure out why yourself. bad args?)")


func _try_create_lobby_instance() -> EnetMultiplayerLobby:
	var ishost: bool = false
	var ip: IPAddress = IPAddress.try_create(ip_textbox.text)
	var port: IPPort = IPPort.try_create_as_recommended(port_textbox.text.to_int())
	var username: String = name_textbox.text 		# TODO Make into it's own type

	if ip == null or port == null:
		return null

	return EnetMultiplayerLobby.new(ishost, ip, port, username)


func _is_target_valid() -> bool:
	return ResourceLoader.exists(scene_path)
