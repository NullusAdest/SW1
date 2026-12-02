
extends Node2D

const MAX_SPAWN_ATTEMPTS = 10

@export var orb_scene: PackedScene
@export var orb_textures: Array[Texture2D]

@export var spawn_interval: float = 3.0
@export var max_orbs: int = 5

signal orb_popped
signal orb_expired

var active_orbs: Array = []
var spawn_timer: Timer

var available_questions: Array = []


func _ready() -> void:
	randomize()

	available_questions = FractionData.get_all_fractions()

	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)

	spawn_orb()
	spawn_timer.start()


func _on_spawn_timer_timeout() -> void:
	if active_orbs.size() >= max_orbs:
		return

	spawn_orb()


func spawn_orb() -> void:
	if orb_scene == null or orb_textures.is_empty():
		return

	if active_orbs.size() >= max_orbs:
		return

	if available_questions.is_empty():
		print("All questions currently in use!")
		return

	var random_index = randi_range(
		0,
		available_questions.size() - 1
	)

	var fraction = available_questions.pop_at(random_index)

	var question_id = FractionData.FRACTIONS.find(fraction)

	var orb = orb_scene.instantiate()
	add_child(orb)

	var texture_index = question_id % orb_textures.size()

	orb.setup(question_id, orb_textures[texture_index])

	orb.position = Vector2(
		randf_range(100.0, 1000.0),
		randf_range(50.0, 400.0)
	)

	active_orbs.append(orb)

	orb.popped.connect(_on_orb_popped.bind(orb))
	orb.expired.connect(_on_orb_expired.bind(orb))

	print("Spawned: ", fraction["question"])


func _on_orb_popped(orb: Area2D) -> void:
	active_orbs.erase(orb)
	orb_popped.emit()

	print("Orb popped!")


func _on_orb_expired(orb: Area2D) -> void:
	active_orbs.erase(orb)
	var question_id = orb.get_question_id()
	if question_id >= 0:
		var fraction = FractionData.get_fraction(question_id)
		if not available_questions.has(fraction):
			available_questions.append(fraction)
	orb_expired.emit()
	print("Question returned to pool!")
