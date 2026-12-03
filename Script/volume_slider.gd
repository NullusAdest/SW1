extends HSlider
# Code used from YouTue video:
# https://www.youtube.com/watch?v=aFkRmtGiZCw

@export
var bus_name: String

var bus_index: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bus_index = AudioServer.get_bus_index(bus_name)
	value_changed.connect(on_value_changed)
	
	value = db_to_linear(AudioServer.get_bus_volume_db(bus_index))
	pass # Replace with function body.

func on_value_changed(new_value: float) -> void:
	AudioServer.set_bus_volume_db(
		bus_index,
		linear_to_db(new_value)
	)
