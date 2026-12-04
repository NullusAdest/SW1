extends Node2D

signal ammo_changed(type, texture)

@export var projectile_scene: PackedScene
@export var orb_textures: Array[Texture2D]

@export var launch_speed: float = 700.0

@onready var launch_point: Marker2D = $Launchpoint
@onready var loaded_orb: Sprite2D = $LoadedOrb
@onready var answer_label: Label = $AnswerLabel
@onready var throw_sfx_player: AudioStreamPlayer2D = $ThrowSfxPlayer

var current_orb_type: int = 0


func _ready() -> void:
	randomize()
	reload_orb()


func reload_orb() -> void:
	if orb_textures.is_empty():
		return

	var spawner = get_tree().current_scene.get_node("OrbSpawner")

	var all_fractions = FractionData.get_all_fractions()

	if all_fractions.is_empty():
		return

	var needed_answers: Array = []

	# Find answers required by active orbs.
	for orb in spawner.active_orbs:
		if not is_instance_valid(orb):
			continue
		var question_id = orb.question_id
		var fraction = FractionData.get_fraction(question_id)
		needed_answers.append(fraction["answer"])

	var selected_answer: String

	# 10% chance to select an answer currently needed.
	if not needed_answers.is_empty() and randf() < 0.1:
		var random_index = randi_range(0, needed_answers.size() - 1)
		selected_answer = needed_answers[random_index]
	else: # 90% chance for a random answer.
		var random_index = randi_range(0, all_fractions.size() - 1)
		selected_answer = all_fractions[random_index]["answer"]

	# Find a fraction with the selected answer.
	var matching_fractions = []

	for fraction in all_fractions:
		if fraction["answer"] == selected_answer:
			matching_fractions.append(fraction)

	var selected_fraction = matching_fractions[randi_range(0, matching_fractions.size() - 1)]

	current_orb_type = FractionData.get_answer_type(selected_answer)
	loaded_orb.texture = orb_textures[current_orb_type]
	loaded_orb.show()

	answer_label.text = selected_answer
	ammo_changed.emit(current_orb_type, orb_textures[current_orb_type])


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var target_position = get_global_mouse_position()
			shoot_orb(target_position)


func shoot_orb(target_position: Vector2) -> void:
	if projectile_scene == null:
		print("ERROR: Projectile scene not assigned!")
		return

	if orb_textures.is_empty():
		print("ERROR: No orb textures assigned!")
		return

	if answer_label.text == "DONE!":
		return

	var projectile = projectile_scene.instantiate()

	get_tree().current_scene.add_child(projectile)

	projectile.setup(current_orb_type, orb_textures[current_orb_type])
	projectile.global_position = launch_point.global_position

	var direction = (target_position - launch_point.global_position).normalized()
	projectile.linear_velocity = direction * launch_speed

	print("ORB FIRED!")
	throw_sfx_player.play()
	reload_orb()
