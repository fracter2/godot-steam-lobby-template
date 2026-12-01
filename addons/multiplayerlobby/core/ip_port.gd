class_name IPPort
extends Resource
## Type-safe IP port value container. Reassigns the value when set with anything invalid. [br]
##


const DEFAULT: int = 8080
const MINIMUM: int = 0
const MINIMUM_RECOMMENDED: int = 1024	## Values below this are reserved for system use.
const MAXIMUM: int = 65535
const MAXIMUM_RECOMMENDED: int = 49151	## Values above this are dynamic and/or private.

@export var value: int = DEFAULT:
	set(new_value):
		if is_valid_port(new_value):
			value = new_value


func _init(port: int = DEFAULT) -> void:
	value = port


func is_in_recommended_range() -> bool:
	return is_recomended_port(value)


static func is_valid_port(num: int) -> bool:
	return (MINIMUM <= num and num <= MAXIMUM)


static func is_recomended_port(num: int) -> bool:
	return (MINIMUM_RECOMMENDED <= num and num <= MAXIMUM_RECOMMENDED)


static func try_create(num: int) -> IPPort:
	if is_valid_port(num):
		var r: IPPort = IPPort.new(num)
		return r
	else:
		return null


static func try_create_as_recommended(num: int) -> IPPort:
	if is_recomended_port(num):
		var r: IPPort = IPPort.new(num)
		return r
	else:
		return null
