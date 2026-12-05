extends Control

@onready var high_scores: Label = $HighScores

signal return_requested

const XLSX_MIME := "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
const TEMP_PATH := "user://high_scores.xlsx"

func _ready() -> void:
	ScoreTracker._load()
	var scores = ScoreTracker.scores.high_scores
	high_scores.text = scoreSetup(scores)

func _on_return_pressed() -> void:
	return_requested.emit()

func scoreSetup(data):
	var leaderboard = ""
	for i in range(5):
		var currentScore
		if i < len(data):
			currentScore = str(data[i])
		else:
			currentScore = "---"
		leaderboard = leaderboard + str(i + 1) + ": " + currentScore + "\n"
	return leaderboard

func _on_download_pressed() -> void:
	var scores = ScoreTracker.scores.high_scores
	if not _build_xlsx(TEMP_PATH, scores):
		push_error("Could not build high_scores.xlsx")
		return

	var bytes := FileAccess.get_file_as_bytes(TEMP_PATH)

	if OS.has_feature("web"):
		# Behaves like a normal website download
		JavaScriptBridge.download_buffer(bytes, "high_scores.xlsx", XLSX_MIME)
	else:
		# Desktop: save into the user's Downloads folder
		var dest := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS).path_join("high_scores.xlsx")
		var file := FileAccess.open(dest, FileAccess.WRITE)
		if file == null:
			push_error("Could not write to " + dest)
			return
		file.store_buffer(bytes)
		file.close()
		print("Saved to ", dest)

# ---------- XLSX building ----------

func _build_xlsx(path: String, data: Array) -> bool:
	var zip := ZIPPacker.new()
	if zip.open(path) != OK:
		return false

	_zip_add(zip, "[Content_Types].xml",
		'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
		'<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">' +
		'<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
		'<Default Extension="xml" ContentType="application/xml"/>' +
		'<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>' +
		'<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>' +
		'</Types>')

	_zip_add(zip, "_rels/.rels",
		'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
		'<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
		'<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>' +
		'</Relationships>')

	_zip_add(zip, "xl/workbook.xml",
		'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
		'<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" ' +
		'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">' +
		'<sheets><sheet name="High Scores" sheetId="1" r:id="rId1"/></sheets></workbook>')

	_zip_add(zip, "xl/_rels/workbook.xml.rels",
		'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
		'<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
		'<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>' +
		'</Relationships>')

	_zip_add(zip, "xl/worksheets/sheet1.xml", _sheet_xml(data))

	zip.close()
	return true

func _sheet_xml(data: Array) -> String:
	var rows := '<row r="1">' + _text_cell("A1", "Rank") + _text_cell("B1", "Score") + '</row>'
	for i in range(data.size()):
		var r := i + 2
		var score = data[i]
		var score_cell: String
		if typeof(score) == TYPE_INT or typeof(score) == TYPE_FLOAT:
			score_cell = '<c r="B%d"><v>%s</v></c>' % [r, str(score)]
		else:
			score_cell = _text_cell("B%d" % r, str(score))
		rows += '<row r="%d"><c r="A%d"><v>%d</v></c>%s</row>' % [r, r, i + 1, score_cell]

	return ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
		'<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">' +
		'<sheetData>' + rows + '</sheetData></worksheet>')

func _text_cell(ref: String, text: String) -> String:
	return '<c r="%s" t="inlineStr"><is><t>%s</t></is></c>' % [ref, text.xml_escape()]

func _zip_add(zip: ZIPPacker, name: String, content: String) -> void:
	zip.start_file(name)
	zip.write_file(content.to_utf8_buffer())
	zip.close_file()
