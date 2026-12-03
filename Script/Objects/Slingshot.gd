
extends Node2D

signal ammo_changed(type, texture)

@export var projectile_scene: PackedScene
@export var orb_textures: Array[Texture2D]

@export var launch_speed: float = 700.0

@onready var launch_point: Marker2D = $Launchpoint
@onready var loaded_orb: Sprite2D = $LoadedOrb
@onready var throw_sfx_player: AudioStreamPlayer2D = $ThrowSfxPlayer

var current_orb_type: int = 0


func _ready() -> void:
	randomize()
	reload_orb()

func reload_orb() -> void:
	if orb_textures.is_empty():
		return
	current_orb_type = randi_range(0,orb_textures.size() - 1)
	loaded_orb.texture = orb_textures[current_orb_type]
	ammo_changed.emit(current_orb_type,orb_textures[current_orb_type])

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
	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.setup(current_orb_type,orb_textures[current_orb_type])
	projectile.global_position = launch_point.global_position
	var direction = (target_position - launch_point.global_position).normalized()
	projectile.linear_velocity = direction * launch_speed
	print("ORB FIRED!")
	throw_sfx_player.play()
	reload_orb()
