extends Node

var running: bool = false

func _ready() -> void:
	initialize()
	run()

func initialize() -> void:
	running = true
	SettingsManager.load_settings()
func run() -> void:
	if not running:
		return
	print("Application running")
func shutdown() -> void:
	running = false
	SettingsManager.save_settings()
	GameManager.end_game()
	print("Application shut down")
