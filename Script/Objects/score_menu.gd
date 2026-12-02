extends Control

@onready var high_scores: Label = $HighScores

signal return_requested

func _ready() -> void:
	ScoreTracker._load()
	var scores = ScoreTracker.scores.high_scores
	high_scores.text = scoreSetup(scores)

func _on_return_pressed() -> void:
	return_requested.emit()

func scoreSetup(data):
	var leaderboard = ""
	for i in range(5):
		var currentScore
		if i < len(data):
			currentScore = str(data[i])
		else:
			currentScore = "---"
		leaderboard = leaderboard + str(i + 1) + ": " + currentScore + "\n"
	return leaderboard
