extends Node

@onready var click_sfx: AudioStreamPlayer = $ClickSfx

func _enter_tree() -> void:
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node:Node) -> void:
	if node is Button:
		node.mouse_entered.connect(_play_hover)
		node.pressed.connect(_play_pressed)
	elif node is HSlider:
		node.drag_ended.connect(_play_dragged)

func _play_hover() -> void:
	pass
func _play_dragged(_value_changed: bool) -> void:
	click_sfx.play()
func _play_pressed() -> void:
	click_sfx.play()
