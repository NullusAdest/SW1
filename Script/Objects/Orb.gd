extends Area2D

class_name Orb

signal popped
signal failed_pop
signal expired

@export var lifetime: float = 20.0

var problem_id: int = -1
var answer_key: String = ""
var problem_difficulty: int = 1

@onready var timer: Timer = $Timer
@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

func _ready() -> void:
	print("Orb created!")
	timer.wait_time = lifetime
	timer.one_shot = true
	timer.start()
	body_entered.connect(_on_body_entered)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.08, 0.08, 0.08))
	label.add_theme_font_size_override("font_size", 20)


func setup(problem: Dictionary, texture: Texture2D) -> void:
	problem_id = problem["id"]
	answer_key = problem["answer_key"]
	problem_difficulty = problem["difficulty"]
	sprite.texture = texture
	label.text = problem["question"]


func get_answer_key() -> String:
	return answer_key


func get_problem_id() -> int:
	return problem_id


func get_problem_difficulty() -> int:
	return problem_difficulty

func get_time_left() -> float:
	return timer.time_left


func get_time_alive() -> float:
	return maxf(0.0, lifetime - timer.time_left)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("get_answer_key"):
		if body.get_answer_key() == answer_key:
			print("MATCH! Orb popped!")
			timer.stop()
			popped.emit()
			queue_free()
			body.queue_free()
		else:
			print("Wrong orb!")
			failed_pop.emit()
			body.queue_free()

func _on_timer_timeout() -> void:
	print("Orb expired!")
	expired.emit()
	queue_free()
