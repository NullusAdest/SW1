
extends Node2D

@export var orb_scene: PackedScene
@export var orb_textures: Array[Texture2D]

@export var spawn_interval: float = 3.0
@export var max_orbs: int = 5

@export var spawn_margin: float = 80.0
@export var min_spawn_height: float = 100.0
@export var max_spawn_height: float = 450.0

signal orb_popped
signal orb_expired

var active_orbs: Array = []
var spawn_timer: Timer


func _ready() -> void:
	randomize()
	print("Orb Spawner started!")
	print("Orb scene: ", orb_scene)
	print("Number of textures: ", orb_textures.size())
	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)
	spawn_orb()
	spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	if active_orbs.size() >= max_orbs:
		print("Maximum orbs reached!")
		return
	spawn_orb()


func spawn_orb() -> void:
	print("Attempting to spawn orb...")
	if orb_scene == null:
		print("ERROR: Orb scene is not assigned!")
		return
	if orb_textures.is_empty():
		print("ERROR: No orb textures assigned!")
		return
	if active_orbs.size() >= max_orbs:
		return
	var orb = orb_scene.instantiate()
	add_child(orb)

	var random_index = randi_range(0,orb_textures.size() - 1)
	orb.setup(random_index,orb_textures[random_index])
	var screen_size = get_viewport_rect().size
	var random_x = randf_range(spawn_margin,(screen_size.x - spawn_margin)*0.5)
	var random_y = randf_range(spawn_margin,screen_size.y * 0.5)
	orb.position = Vector2(random_x, random_y)
	active_orbs.append(orb)
	orb.popped.connect(_on_orb_popped.bind(orb))
	orb.expired.connect(_on_orb_expired.bind(orb))
	print("SUCCESS: Orb spawned at ", orb.position)

func _on_orb_popped(orb: Area2D) -> void:
	active_orbs.erase(orb)
	orb_popped.emit()

func _on_orb_expired(orb: Area2D) -> void:
	active_orbs.erase(orb)
	orb_expired.emit()
