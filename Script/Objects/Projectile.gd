
extends RigidBody2D

@export var projectile_lifetime: float = 3.0

var answer_key: String = ""

var lifetime_timer: Timer


func _ready() -> void:
	gravity_scale = 0.0

	lifetime_timer = Timer.new()
	lifetime_timer.wait_time = projectile_lifetime
	lifetime_timer.one_shot = true

	add_child(lifetime_timer)

	lifetime_timer.timeout.connect(_on_lifetime_timeout)
	lifetime_timer.start()


func setup(problem: Dictionary, texture: Texture2D) -> void:
	answer_key = problem["answer_key"]
	$Sprite2D.texture = texture
	$Label.text = problem["answer"]


func get_answer_key() -> String:
	return answer_key


func _on_lifetime_timeout() -> void:
	print("Projectile expired!")
	queue_free()
