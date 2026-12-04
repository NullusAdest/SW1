extends Node2D

const MIN_ORB_DISTANCE = 220.0
const SPAWN_ANGLES = [210.0, 240.0, 270.0, 300.0, 330.0]

@export var orb_scene: PackedScene
@export var orb_textures: Array[Texture2D]

@export var spawn_interval: float = 3.0
@export var max_orbs: int = 3

signal orb_popped(problem_difficulty: int, time_on_screen: float)
signal orb_failed_pop
signal orb_expired

var active_orbs: Array = []
var spawn_timer: Timer


func _ready() -> void:
	randomize()
	MathProblemManager.start_session()

	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)

	for index in range(max_orbs):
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
	var available_positions := _get_available_spawn_positions()
	if available_positions.is_empty():
		return

	var problem: Dictionary = MathProblemManager.generate_problem()
	var orb = orb_scene.instantiate()
	orb.lifetime = MathProblemManager.get_target_lifetime()
	orb.position = available_positions[0]
	add_child(orb)

	var texture_index = randi_range(0, orb_textures.size() - 1)
	orb.setup(problem, orb_textures[texture_index])

	active_orbs.append(orb)
	MathProblemManager.register_active_problem(problem)

	orb.popped.connect(_on_orb_popped.bind(orb))
	orb.failed_pop.connect(_on_orb_failed_pop)
	orb.expired.connect(_on_orb_expired.bind(orb))
	print("Spawned: ", problem["question"])


func _get_available_spawn_positions() -> Array[Vector2]:
	var available_positions: Array[Vector2] = []
	var viewport_size := get_viewport_rect().size
	var arc_center := Vector2(viewport_size.x * 0.5, viewport_size.y + 70.0)
	var arc_radius := minf(viewport_size.x * 0.39, viewport_size.y * 0.7)
	var arc_apex := arc_center + Vector2.UP * arc_radius

	for angle in SPAWN_ANGLES:
		var position = arc_center + Vector2.RIGHT.rotated(deg_to_rad(angle)) * arc_radius
		if _is_position_clear(position):
			available_positions.append(position)

	var elevated_edge_positions = [
		Vector2(viewport_size.x * 0.12, viewport_size.y * 0.28),
		Vector2(viewport_size.x * 0.88, viewport_size.y * 0.28)
	]
	for position in elevated_edge_positions:
		if _is_position_clear(position) and _is_path_clear(arc_apex, position):
			available_positions.append(position)

	available_positions.shuffle()
	return available_positions


func _is_position_clear(position: Vector2) -> bool:
	for orb in active_orbs:
		if orb.position.distance_to(position) < MIN_ORB_DISTANCE:
			return false
	return true


func _is_path_clear(start: Vector2, end: Vector2) -> bool:
	var path := end - start
	var path_length_squared := path.length_squared()
	for orb in active_orbs:
		var progress := clampf((orb.position - start).dot(path) / path_length_squared, 0.0, 1.0)
		var closest_point := start + path * progress
		if orb.position.distance_to(closest_point) < MIN_ORB_DISTANCE:
			return false
	return true


func _on_orb_popped(orb: Area2D) -> void:
	active_orbs.erase(orb)
	MathProblemManager.unregister_active_problem(orb.get_problem_id())
	MathProblemManager.record_solved_problem()
	orb_popped.emit(orb.get_problem_difficulty(), orb.get_time_alive())
	call_deferred("spawn_orb")


func _on_orb_failed_pop() -> void:
	orb_failed_pop.emit()


func _on_orb_expired(orb: Area2D) -> void:
	active_orbs.erase(orb)
	MathProblemManager.unregister_active_problem(orb.get_problem_id())
	orb_expired.emit()
	call_deferred("spawn_orb")
