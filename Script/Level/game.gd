
extends Node2D

var score: int = 0
var hearts: int = 3
var game_ended: bool = false

@onready var orb_spawner = $OrbSpawner

@onready var score_label = $HUD/ScoreLabel
@onready var hearts_label = $HUD/HeartsLabel

@onready var end_game_button = $HUD/EndGameButton

@onready var game_over_panel = $HUD/GameOverPanel
@onready var game_over_label = $HUD/GameOverPanel/CenterContainer/VBoxContainer/GameOverLabel
@onready var final_score_label = $HUD/GameOverPanel/CenterContainer/VBoxContainer/FinalScoreLabel
@onready var quit_button = $HUD/GameOverPanel/CenterContainer/VBoxContainer/QuitButton
@onready var main_menu_button = $HUD/GameOverPanel/CenterContainer/VBoxContainer/MainMenuButton


func _ready() -> void:
	orb_spawner.orb_popped.connect(_on_orb_popped)
	orb_spawner.orb_failed_pop.connect(_on_orb_failed_pop)
	orb_spawner.orb_expired.connect(_on_orb_expired)
	end_game_button.pressed.connect(_on_end_game_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	game_over_panel.hide()
	update_hud()

func _on_orb_popped(problem_difficulty: int, time_on_screen: float) -> void:
	if game_ended:
		return
	score += int(
		10 * problem_difficulty
		+ MathProblemManager.get_elapsed_seconds() / 30.0
		+ time_on_screen
	)
	print("Score: ", score)
	update_hud()


func _on_orb_failed_pop() -> void:
	if game_ended:
		return
	hearts -= 1
	print("Hearts remaining: ", hearts)
	update_hud()
	if hearts <= 0:
		game_over()


func _on_orb_expired() -> void:
	if game_ended:
		return
	hearts -= 1
	print("Hearts remaining: ", hearts)
	update_hud()
	if hearts <= 0:
		game_over()

func update_hud() -> void:
	score_label.text = "Score: " + str(score)
	hearts_label.text = "Hearts: " + str(hearts)

func game_over() -> void:
	if game_ended:
		return
	game_ended = true
	print("GAME OVER!")
	orb_spawner.set_process(false)
	orb_spawner.set_physics_process(false)
	if orb_spawner.spawn_timer:
		orb_spawner.spawn_timer.stop()
	update_leaderboard()
	game_over_label.text = "GAME OVER!"
	final_score_label.text = "Final Score: " + str(score)
	game_over_panel.show()
	get_tree().paused = true
	game_over_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED


func _on_end_game_pressed() -> void:
	game_over_label.text = "GAME ENDED!"
	final_score_label.text = "Final Score: " + str(score)
	game_over()


func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_main_menu_pressed() -> void:
	print("Back to main")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/Main.tscn")

func update_leaderboard():
	ScoreTracker._load()
	var scores = ScoreTracker.scores.high_scores
	scores.push_back(score)
	scores.sort_custom(func(a, b): return a > b)
	if scores.size() > 5:
		scores.pop_back()
	ScoreTracker.scores.high_scores = scores
	ScoreTracker._save()
