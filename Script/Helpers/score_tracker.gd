extends Node

const save_location = "user://scoreData.tres"

var scores = SaveData.new()

func _save():
	ResourceSaver.save(scores, save_location)

func _load():
	if FileAccess.file_exists(save_location):
		scores = ResourceLoader.load(save_location).duplicate(true)
