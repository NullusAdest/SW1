extends Area2D

class_name Orb

signal popped
signal failed_pop
signal expired

@export var lifetime: float = 20.0

var question_id: int = -1
var orb_type: int = 0

@onready var timer: Timer = $Timer
@onready var sprite: Sprite2D = $Sprite2D
@onready var question_label: Label = $Label

@onready var success_sfx: AudioStreamPlayer2D = $SuccessSfx
@onready var failure_sfx: AudioStreamPlayer2D = $FailureSfx


func _ready() -> void:
	print("Orb created!")
	timer.wait_time = lifetime
	timer.one_shot = true
	timer.start()

	body_entered.connect(_on_body_entered)


func setup(id: int, texture: Texture2D) -> void:
	question_id = id

	var fraction = FractionData.get_fraction(id)

	# The answer determines the required projectile.
	orb_type = get_projectile_type(fraction["answer"])

	sprite.texture = texture
	question_label.text = fraction["question"]
	print("Orb texture assigned: ", orb_type)


func get_projectile_type(answer: String) -> int:
	return FractionData.get_answer_type(answer)


func get_orb_type() -> int:
	return orb_type


func get_question_id() -> int:
	return question_id


func get_answer() -> String:
	return FractionData.get_fraction(question_id)["answer"]


func get_time_left() -> float:
	return timer.time_left


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("get_orb_type"):
		if body.get_orb_type() == orb_type:
			print("CORRECT ANSWER! Orb popped!")
			timer.stop()
			popped.emit()

			body.queue_free()
			queue_free()
		else:
			print("Wrong orb! Incorrect answer!")
			failed_pop.emit()
			body.queue_free()


func _on_timer_timeout() -> void:
	print("Orb expired!")
	failure_sfx.play()
	expired.emit()
	queue_free()
