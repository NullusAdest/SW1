extends Node2D

const MIN_TARGET_DISTANCE = 220.0
const SPAWN_ANGLES = [210.0, 240.0, 270.0, 300.0, 330.0]

@export var target_scene: PackedScene

@export var max_targets: int = 3

signal target_popped(problem_difficulty: int, time_on_screen: float)
signal target_failed_pop
signal target_expired

var active_targets: Array = []


func _ready() -> void:
	randomize()
	MathProblemManager.start_session()

	for index in range(max_targets):
		spawn_target()

func spawn_target() -> void:
	if target_scene == null:
		return

	if active_targets.size() >= max_targets:
		return
	var available_positions := _get_available_spawn_positions()
	if available_positions.is_empty():
		return

	var problem: Dictionary = MathProblemManager.generate_problem()
	var target = target_scene.instantiate()
	target.lifetime = MathProblemManager.get_target_lifetime()
	target.position = available_positions[0]
	add_child(target)
	target.setup(problem)

	active_targets.append(target)
	MathProblemManager.register_active_problem(problem)

	target.popped.connect(_on_target_popped.bind(target))
	target.failed_pop.connect(_on_target_failed_pop)
	target.expired.connect(_on_target_expired.bind(target))
	print("Spawned: ", problem["question"])


func _get_available_spawn_positions() -> Array[Vector2]:
	var available_positions: Array[Vector2] = []
	var viewport_size := get_viewport_rect().size
	var arc_center := Vector2(viewport_size.x * 0.5, viewport_size.y + 70.0)
	var arc_radius := minf(viewport_size.x * 0.39, viewport_size.y * 0.7)
	var arc_apex := arc_center + Vector2.UP * arc_radius

	for angle in SPAWN_ANGLES:
		var _position = arc_center + Vector2.RIGHT.rotated(deg_to_rad(angle)) * arc_radius
		if _is_position_clear(_position):
			available_positions.append(_position)

	var elevated_edge_positions = [
		Vector2(viewport_size.x * 0.12, viewport_size.y * 0.28),
		Vector2(viewport_size.x * 0.88, viewport_size.y * 0.28)
	]
	for _position in elevated_edge_positions:
		if _is_position_clear(_position) and _is_path_clear(arc_apex, _position):
			available_positions.append(_position)

	available_positions.shuffle()
	return available_positions


func _is_position_clear(_position: Vector2) -> bool:
	for target in active_targets:
		if target.position.distance_to(_position) < MIN_TARGET_DISTANCE:
			return false
	return true


func _is_path_clear(start: Vector2, end: Vector2) -> bool:
	var path := end - start
	var path_length_squared := path.length_squared()
	for target in active_targets:
		var progress := clampf((target.position - start).dot(path) / path_length_squared, 0.0, 1.0)
		var closest_point := start + path * progress
		if target.position.distance_to(closest_point) < MIN_TARGET_DISTANCE:
			return false
	return true


func _on_target_popped(target: Area2D) -> void:
	active_targets.erase(target)
	MathProblemManager.unregister_active_problem(target.get_problem_id())
	MathProblemManager.record_solved_problem()
	target_popped.emit(target.get_problem_difficulty(), target.get_time_alive())
	call_deferred("spawn_target")


func _on_target_failed_pop() -> void:
	target_failed_pop.emit()


func _on_target_expired(target: Area2D) -> void:
	active_targets.erase(target)
	MathProblemManager.unregister_active_problem(target.get_problem_id())
	target_expired.emit()
	call_deferred("spawn_target")
