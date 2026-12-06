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
		'<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>' +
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
		'<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>' +
		'</Relationships>')

	_zip_add(zip, "xl/styles.xml", _styles_xml())
	_zip_add(zip, "xl/worksheets/sheet1.xml", _sheet_xml(data))

	zip.close()
	return true

func _styles_xml() -> String:
	# Style indexes: 0 = default, 1 = header (bold, 14pt, border), 2 = data (border)
	return ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
		'<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">' +
		'<fonts count="2">' +
			'<font><sz val="11"/><name val="Calibri"/></font>' +
			'<font><b/><sz val="14"/><name val="Calibri"/></font>' +
		'</fonts>' +
		'<fills count="2">' +
			'<fill><patternFill patternType="none"/></fill>' +
			'<fill><patternFill patternType="gray125"/></fill>' +
		'</fills>' +
		'<borders count="2">' +
			'<border><left/><right/><top/><bottom/><diagonal/></border>' +
			'<border>' +
				'<left style="thin"><color auto="1"/></left>' +
				'<right style="thin"><color auto="1"/></right>' +
				'<top style="thin"><color auto="1"/></top>' +
				'<bottom style="thin"><color auto="1"/></bottom>' +
				'<diagonal/>' +
			'</border>' +
		'</borders>' +
		'<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>' +
		'<cellXfs count="3">' +
			'<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>' +
			'<xf numFmtId="0" fontId="1" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyAlignment="1">' +
				'<alignment horizontal="center" vertical="center"/></xf>' +
			'<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1">' +
				'<alignment horizontal="center" vertical="center"/></xf>' +
		'</cellXfs>' +
		'<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>' +
		'</styleSheet>')

func _sheet_xml(data: Array) -> String:
	var rows := '<row r="1" ht="24" customHeight="1">' + _text_cell("A1", "Rank", 1) + _text_cell("B1", "Score", 1) + '</row>'
	for i in range(data.size()):
		var r := i + 2
		var score = data[i]
		var score_cell: String
		if typeof(score) == TYPE_INT or typeof(score) == TYPE_FLOAT:
			score_cell = '<c r="B%d" s="2"><v>%s</v></c>' % [r, str(score)]
		else:
			score_cell = _text_cell("B%d" % r, str(score), 2)
		rows += '<row r="%d"><c r="A%d" s="2"><v>%d</v></c>%s</row>' % [r, r, i + 1, score_cell]

	return ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
		'<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">' +
		'<cols><col min="1" max="2" width="16" customWidth="1"/></cols>' +
		'<sheetData>' + rows + '</sheetData></worksheet>')

func _text_cell(ref: String, text: String, style: int = 0) -> String:
	return '<c r="%s" s="%d" t="inlineStr"><is><t>%s</t></is></c>' % [ref, style, text.xml_escape()]

func _zip_add(zip: ZIPPacker, _name: String, content: String) -> void:
	zip.start_file(_name)
	zip.write_file(content.to_utf8_buffer())
	zip.close_file()
