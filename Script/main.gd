extends Control

@onready var main_menu = $MainMenu
@onready var options_menu = $OptionsMenu
@onready var score_menu = $ScoreMenu

func _ready() -> void:
	options_menu.hide()
	score_menu.hide()
	main_menu.show()

	main_menu.settings_requested.connect(open_options)
	options_menu.return_requested.connect(close_options)
	main_menu.score_requested.connect(open_score)
	score_menu.return_requested.connect(close_score)

func open_options() -> void:
	main_menu.hide()
	options_menu.show()

func close_options() -> void:
	options_menu.hide()
	main_menu.show()

func open_score() -> void:
	main_menu.hide()
	score_menu.show()

func close_score() -> void:
	score_menu.hide()
	main_menu.show()
