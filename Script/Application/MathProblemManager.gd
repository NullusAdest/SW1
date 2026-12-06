extends Node

signal active_problems_changed

const DENOMINATORS_BY_DIFFICULTY = [
	[2, 3, 4],
	[2, 3, 4, 5, 6],
	[3, 4, 5, 6, 8],
	[4, 5, 6, 8, 10, 12],
	[5, 6, 8, 10, 12, 15]
]

var difficulty: int = 1
var _session_started_msec: int = 0
var _solved_problems: int = 0
var _next_problem_id: int = 0
var _active_problems: Array[Dictionary] = []


func start_session() -> void:
	_session_started_msec = Time.get_ticks_msec()
	_solved_problems = 0
	_next_problem_id = 0
	difficulty = 1
	_active_problems.clear()
	active_problems_changed.emit()


func generate_problem() -> Dictionary:
	difficulty = get_current_difficulty()
	var denominators: Array = DENOMINATORS_BY_DIFFICULTY[difficulty - 1]
	var left_denominator: int = denominators.pick_random()
	var right_denominator: int = denominators.pick_random()
	var left_numerator: int = randi_range(1, left_denominator - 1)
	var right_numerator: int = randi_range(1, right_denominator - 1)
	var operator: String = "+" if randf() < 0.5 else "-"

	if operator == "-" and left_numerator * right_denominator < right_numerator * left_denominator:
		var previous_numerator := left_numerator
		var previous_denominator := left_denominator
		left_numerator = right_numerator
		left_denominator = right_denominator
		right_numerator = previous_numerator
		right_denominator = previous_denominator

	var answer_numerator: int
	var answer_denominator: int = left_denominator * right_denominator
	if operator == "+":
		answer_numerator = left_numerator * right_denominator + right_numerator * left_denominator
	else:
		answer_numerator = left_numerator * right_denominator - right_numerator * left_denominator
	var answer := _reduce_fraction(answer_numerator, answer_denominator)
	var problem := {
		"id": _next_problem_id,
		"question": "%d/%d %s %d/%d" % [
			left_numerator,
			left_denominator,
			operator,
			right_numerator,
			right_denominator
		],
		"answer": _format_fraction(answer[0], answer[1]),
		"answer_key": "%d/%d" % [answer[0], answer[1]],
		"difficulty": difficulty
	}
	_next_problem_id += 1
	return problem


func get_current_difficulty() -> int:
	if _session_started_msec == 0:
		return difficulty
	@warning_ignore_start("integer_division")
	var elapsed_steps := int((Time.get_ticks_msec() - _session_started_msec) / 30000)
	var solved_steps := int(_solved_problems / 3)
	@warning_ignore_restore("integer_division")
	return mini(1 + elapsed_steps + solved_steps, DENOMINATORS_BY_DIFFICULTY.size())


func get_elapsed_seconds() -> float:
	if _session_started_msec == 0:
		return 0.0
	return float(Time.get_ticks_msec() - _session_started_msec) / 1000.0


func get_target_lifetime() -> float:
	return maxf(7.0, 15.0 - float(get_current_difficulty() - 1) * 1.5)


func register_active_problem(problem: Dictionary) -> void:
	_active_problems.append(problem.duplicate(true))
	active_problems_changed.emit()


func unregister_active_problem(problem_id: int) -> void:
	for index in range(_active_problems.size()):
		if _active_problems[index]["id"] == problem_id:
			_active_problems.remove_at(index)
			active_problems_changed.emit()
			return


func get_random_active_problem() -> Dictionary:
	if _active_problems.is_empty():
		return {}
	return _active_problems.pick_random().duplicate(true)


func record_solved_problem() -> void:
	_solved_problems += 1


func _reduce_fraction(numerator: int, denominator: int) -> Array[int]:
	if numerator == 0:
		return [0, 1]
	var divisor := _greatest_common_divisor(absi(numerator), denominator)
	@warning_ignore("integer_division")
	return [int(numerator / divisor), int(denominator / divisor)]


func _greatest_common_divisor(left: int, right: int) -> int:
	while right != 0:
		var remainder := left % right
		left = right
		right = remainder
	return left


func _format_fraction(numerator: int, denominator: int) -> String:
	if denominator == 1:
		return str(numerator)
	return "%d/%d" % [numerator, denominator]
