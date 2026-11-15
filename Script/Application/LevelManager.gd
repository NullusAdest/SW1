extends Node

var currentLevelid: int

func Load_Level(id: int) -> void:
	return
func Advance_Level() -> void:
	Load_Level(currentLevelid+1)
