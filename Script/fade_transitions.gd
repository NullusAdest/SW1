extends CanvasLayer

signal Timeout()



func _on_fade_timer_timeout() -> void:
	emit_signal("Timeout")
