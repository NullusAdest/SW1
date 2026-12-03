extends Area2D

class_name Orb

signal popped
signal failed_pop
signal expired

@export var lifetime: float = 20.0

var orb_type: int = 0

@onready var timer: Timer = $Timer
@onready var sprite: Sprite2D = $Sprite2D
@onready var success_sfx: AudioStreamPlayer2D = $SuccessSfx
@onready var failure_sfx: AudioStreamPlayer2D = $FailureSfx

func _ready() -> void:
	print("Orb created!")
	timer.wait_time = lifetime
	timer.one_shot = true
	timer.start()
	body_entered.connect(_on_body_entered)


func setup(type: int, texture: Texture2D) -> void:
	orb_type = type
	sprite.texture = texture
	print("Orb texture assigned: ", type)


func get_orb_type() -> int:
	return orb_type

func get_time_left() -> float:
	return timer.time_left

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("get_orb_type"):
		if body.get_orb_type() == orb_type:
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
	failure_sfx.play()
	expired.emit()
	queue_free()
