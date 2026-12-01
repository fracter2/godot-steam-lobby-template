class_name IPAddress
extends Resource

const DEFAULT: String = "0.0.0.0"
const LOOPBACK: String = "127.0.0.1"

@export var value: String = DEFAULT:
	set(new_value):
		if is_valid_address(new_value):
			value = new_value


func _init(address: String = DEFAULT) -> void:
	value = address


# TODO Make sure (unit test) that this is run when value is set
static func is_valid_address(text: String) -> bool:
	return text.is_valid_ip_address()


static func try_create(address: String) -> IPAddress:
	if is_valid_address(address):
		var r: IPAddress = IPAddress.new(address)
		return r
	else:
		return null
