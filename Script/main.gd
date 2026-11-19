extends Control

@onready var main_menu = $MainMenu
@onready var options_menu = $OptionsMenu

func _ready() -> void:
	options_menu.hide()

	main_menu.settings_requested.connect(open_options)
	options_menu.return_requested.connect(close_options)

func open_options() -> void:
	main_menu.hide()
	options_menu.show()

func close_options() -> void:
	options_menu.hide()
	main_menu.show()
