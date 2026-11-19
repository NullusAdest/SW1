extends Control

signal settings_requested
signal score_requested

var button_type = null

func _ready() -> void:
	$Fade_transitions.show()
	$Fade_transitions/AnimationPlayer.play("Fade_out")
	$Fade_transitions/Fade_Timer.start()

func _on_start_pressed() -> void:
	button_type = "Start"
	$Fade_transitions.show()
	$Fade_transitions/Fade_Timer.start()
	$Fade_transitions/AnimationPlayer.play("Fade_in")

func _on_settings_pressed() -> void:
	settings_requested.emit()

func _on_quit_pressed() -> void:
	button_type = "Quit"
	$Fade_transitions.show()
	$Fade_transitions/Fade_Timer.start()
	$Fade_transitions/AnimationPlayer.play("Fade_in")
func _on_score_pressed()-> void:
	score_requested.emit()

func _on_fade_timer_timeout() -> void:
	if button_type == "Start":
		get_tree().change_scene_to_file("res://Scenes/Levels/Basic_Level.tscn")
		return
	elif button_type == "settings":
		#get_tree().change_scene_to_file()
		return
	elif button_type == null:
		$Fade_transitions.hide()
	elif button_type == "Quit":
		get_tree().quit()
