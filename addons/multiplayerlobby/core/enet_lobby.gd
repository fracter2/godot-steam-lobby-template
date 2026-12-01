class_name EnetMultiplayerLobby
extends MultiplayerLobby

var username: String = "DefaultName"

var init_as_host:bool
var init_ip: IPAddress
var init_port: IPPort
var max_clients: int = 1000	# NOTE limited by ENetMultiplayerPeer.create_server

var backend: EnetLobbyBackend = null

#
# ---- PROCEDURE ----
#

# TODO Replace params with type-safe types (except is_host) to guarante valid
func _init(is_host: bool = false, ip: IPAddress = null, port: IPPort = null, username_: String = "DefaultName") -> void:
	init_as_host = is_host
	username = username_
	init_ip = ip
	init_port = port


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PREDELETE:
			if not multiplayer_peer.get_connection_status() == multiplayer_peer.CONNECTION_DISCONNECTED:
				multiplayer_peer.close()
			if backend != null and not backend.is_queued_for_deletion():
				backend.queue_free()
				backend = null


#
# ---- API ----
#

func is_active() -> bool: return false
func get_user_name() -> String: return username								# NOTE if there is a (non-steam) account system, this would be the account name

func is_lobby_owner() -> bool:
	if multiplayer_peer == null: return false
	return multiplayer_peer.get_unique_id() == 1


func initiate_connection() -> bool:
	_create_multiplayer_peer()
	backend = EnetLobbyBackend.new(self)
	Lobby.add_child(backend)

	if init_as_host:
		return _initiate_as_host()
	else:
		return _initiate_as_client()


#
# ---- INTERNALS ----
#

func _initiate_as_host() -> bool:
	var error: Error = (multiplayer_peer as ENetMultiplayerPeer).create_server(init_port.value, max_clients)
	if error != Error.OK:
		push_warning("error while trying to EnetMultiplayerPeer.create_client(), error: " + str(error))
		return false

	connected_as_host.emit()
	_fill_own_player_info()
	return true


func _initiate_as_client() -> bool:
	var error: Error = (multiplayer_peer as ENetMultiplayerPeer).create_client(init_ip.value, init_port.value)
	if error != Error.OK:
		push_warning("error while trying to EnetMultiplayerPeer.create_client(), error: " + str(error))
		return false

	connected_as_client.emit()	# NOTE Lobby will here create a player_info for each peer
	_fill_own_player_info()
	return true


func _create_multiplayer_peer() -> void:
	multiplayer_peer = ENetMultiplayerPeer.new()


func _fill_own_player_info() -> void:
	assert(Lobby.players.has(multiplayer_peer.get_unique_id()), "Users player info resource should have been created by now!")
	var my_p_info: PlayerInfo = Lobby.players.get(multiplayer_peer.get_unique_id())
	my_p_info.display_name = username
