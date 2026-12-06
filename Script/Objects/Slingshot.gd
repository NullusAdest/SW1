
extends Node2D

signal ammo_changed(problem, texture)

@export var projectile_scene: PackedScene
@export var projectile_textures: Array[Texture2D]

@export var launch_speed: float = 700.0

@onready var launch_point: Marker2D = $Launchpoint
@onready var loaded_projectile: Sprite2D = $LoadedProjectile
@onready var answer_label: Label = $LoadedProjectile/AnswerLabel
@onready var throw_sfx_player: AudioStreamPlayer2D = $ThrowSfxPlayer

var current_problem: Dictionary = {}
var current_texture: Texture2D


func _ready() -> void:
	randomize()
	MathProblemManager.active_problems_changed.connect(_on_active_problems_changed)
	reload_projectile()

func reload_projectile() -> void:
	if projectile_textures.is_empty():
		return
	current_problem = MathProblemManager.get_random_active_problem()
	if current_problem.is_empty():
		current_texture = null
		loaded_projectile.texture = null
		answer_label.text = ""
		ammo_changed.emit({}, null)
		return
	current_texture = projectile_textures[randi_range(0, projectile_textures.size() - 1)]
	loaded_projectile.texture = current_texture
	answer_label.text = current_problem["answer"]
	ammo_changed.emit(current_problem, current_texture)


func _on_active_problems_changed() -> void:
	# Prevents deletion of projectiles that solve present problems
	for problem in MathProblemManager._active_problems:
		if problem["answer"] == current_problem["answer"]:
			return
	reload_projectile()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var target_position = get_global_mouse_position()
			shoot_projectile(target_position)


func shoot_projectile(target_position: Vector2) -> void:
	if projectile_scene == null:
		print("ERROR: Projectile scene not assigned!")
		return
	if projectile_textures.is_empty():
		print("ERROR: No projectile textures assigned!")
		return
	if current_problem.is_empty():
		return

	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.setup(current_problem, current_texture)
	projectile.global_position = launch_point.global_position
	var direction = (target_position - launch_point.global_position).normalized()
	projectile.linear_velocity = direction * launch_speed
	print("PROJECTILE FIRED!")
	throw_sfx_player.play()
	reload_projectile()
