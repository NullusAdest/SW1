extends Control

signal return_requested

func _on_return_pressed() -> void:
	return_requested.emit()
