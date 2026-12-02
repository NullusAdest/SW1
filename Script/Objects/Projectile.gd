
extends RigidBody2D

@export var projectile_lifetime: float = 3.0

var orb_type: int = 0

var lifetime_timer: Timer


func _ready() -> void:
	gravity_scale = 0.0

	lifetime_timer = Timer.new()
	lifetime_timer.wait_time = projectile_lifetime
	lifetime_timer.one_shot = true

	add_child(lifetime_timer)

	lifetime_timer.timeout.connect(_on_lifetime_timeout)
	lifetime_timer.start()


func setup(type: int, texture: Texture2D) -> void:
	orb_type = type

	$Sprite2D.texture = texture

	var fraction = FractionData.get_fraction(type)
	$Label.text = fraction["answer"]


func get_orb_type() -> int:
	return orb_type


func _on_lifetime_timeout() -> void:
	print("Projectile expired!")
	queue_free()
