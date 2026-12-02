
extends Node

const FRACTIONS = [
	{"question": "1/2 + 1/4", "answer": "3/4"},
	{"question": "1/3 + 1/3", "answer": "2/3"},
	{"question": "1/4 + 1/4", "answer": "1/2"},
	{"question": "1/2 - 1/4", "answer": "1/4"},
	{"question": "3/4 - 1/4", "answer": "1/2"},
	{"question": "2/3 - 1/3", "answer": "1/3"},
	{"question": "1/4 + 2/4", "answer": "3/4"},
	{"question": "1/2 + 1/2", "answer": "1"}
]

static func get_fraction(id: int) -> Dictionary:
	return FRACTIONS[id]

static func get_all_fractions() -> Array:
	return FRACTIONS.duplicate(true)
