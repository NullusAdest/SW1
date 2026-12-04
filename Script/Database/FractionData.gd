extends Node

const LEVEL_DIR := "res://Levels/"
const LEVEL_FILE := "Lvl%dProblems.xlsx"

var current_level: int = 1
var fractions: Array = []

var _loaded_level: int = -1

func load_level(level: int) -> void:
	current_level = level
	_loaded_level = level
	fractions = _read_xlsx(LEVEL_DIR + LEVEL_FILE % level)
	print("Loaded level ", level, ": ", fractions.size(), " problems")

func _ensure_loaded() -> void:
	if _loaded_level != current_level:
		load_level(current_level)


func get_fraction(id: int) -> Dictionary:
	_ensure_loaded()
	return fractions[id]


func get_all_fractions() -> Array:
	_ensure_loaded()
	return fractions.duplicate(true)

func get_answer_type(answer: String) -> int:
	_ensure_loaded()
	for i in range(fractions.size()):
		if fractions[i]["answer"] == answer:
			return i % 4
	return 0

func _read_xlsx(path: String) -> Array:
	var result: Array = []
	var zip := ZIPReader.new()
	if zip.open(path) != OK:
		push_error("FractionData: could not open " + path)
		return result
	var files := zip.get_files()
	var shared: Array = []
	if files.has("xl/sharedStrings.xml"):
		shared = _parse_shared_strings(zip.read_file("xl/sharedStrings.xml"))
	var sheet_path := "xl/worksheets/sheet1.xml"
	if not files.has(sheet_path):
		push_error("FractionData: no worksheet found in " + path)
		zip.close()
		return result
	var rows := _parse_sheet(zip.read_file(sheet_path), shared)
	zip.close()
	var q_col := ""
	var a_col := ""
	var type_col := ""
	var header_index := -1
	for i in range(rows.size()):
		var found_q := ""
		var found_a := ""
		var found_type := ""
		for col in rows[i]:
			var cell: String = rows[i][col].strip_edges().to_lower()
			if cell == "problem":
				found_q = col
			elif cell == "answer":
				found_a = col
			elif cell == "problem type" or cell == "type":
				found_type = col
		if found_q != "" and found_a != "":
			q_col = found_q
			a_col = found_a
			type_col = found_type
			header_index = i
			break
	if header_index == -1:
		push_error("FractionData: no 'Problem' / 'Answer' header row in " + path)
		return result
	for i in range(header_index + 1, rows.size()):
		var row: Dictionary = rows[i]
		var q: String = row.get(q_col, "").strip_edges()
		var a: String = row.get(a_col, "").strip_edges()
		if q.is_empty() or a.is_empty():
			continue
		var type: String = row.get(type_col, "").strip_edges() if type_col != "" else ""
		result.append({"type": type, "question": q, "answer": a})
	return result

func _parse_shared_strings(data: PackedByteArray) -> Array:
	var strings: Array = []
	var parser := XMLParser.new()
	parser.open_buffer(data)
	var current := ""
	var in_si := false
	var in_t := false
	while parser.read() == OK:
		match parser.get_node_type():
			XMLParser.NODE_ELEMENT:
				var n := parser.get_node_name()
				if n == "si":
					current = ""
					if parser.is_empty():
						strings.append("")
					else:
						in_si = true
				elif n == "t" and in_si and not parser.is_empty():
					in_t = true
			XMLParser.NODE_TEXT:
				if in_t:
					current += parser.get_node_data()
			XMLParser.NODE_ELEMENT_END:
				var n := parser.get_node_name()
				if n == "t":
					in_t = false
				elif n == "si":
					strings.append(current)
					in_si = false

	return strings

func _parse_sheet(data: PackedByteArray, shared: Array) -> Array:
	var rows: Array = []
	var parser := XMLParser.new()
	parser.open_buffer(data)
	var row := {}
	var in_cell := false
	var in_value := false
	var cell_col := ""
	var cell_type := ""
	var cell_value := ""
	while parser.read() == OK:
		match parser.get_node_type():
			XMLParser.NODE_ELEMENT:
				var n := parser.get_node_name()
				if n == "row":
					row = {}
				elif n == "c" and not parser.is_empty():
					in_cell = true
					cell_value = ""
					cell_col = parser.get_named_attribute_value_safe("r").left(1)
					cell_type = parser.get_named_attribute_value_safe("t")
				elif (n == "v" or n == "t") and in_cell and not parser.is_empty():
					in_value = true
			XMLParser.NODE_TEXT:
				if in_value:
					cell_value += parser.get_node_data()
			XMLParser.NODE_ELEMENT_END:
				var n := parser.get_node_name()
				if n == "v" or n == "t":
					in_value = false
				elif n == "c" and in_cell:
					in_cell = false
					var text := cell_value
					if cell_type == "s":
						var idx := int(cell_value)
						text = shared[idx] if idx < shared.size() else ""
					row[cell_col] = text
				elif n == "row":
					if not row.is_empty():
						rows.append(row)
	return rows
