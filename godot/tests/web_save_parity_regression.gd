extends SceneTree
const WebSaveImporter = preload("res://scripts/web_save_importer.gd")
const GameState = preload("res://scripts/game_state.gd")
var failures := 0
func _initialize() -> void:
	_run()
	if failures == 0:
		print("Web save parity: schema 9 mapping, progression, party, pets, gear, snapshot preservation and invalid-save rejection; 0 failures.")
		quit(0)
	else:
		push_error("Web save parity: %d failure(s)." % failures)
		quit(1)
func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _fixture() -> Dictionary:
	return {
		"schemaVersion":9,"gems":2345,"gold":6789,"tickets":12,"essence":31,"petEssence":44,
		"level":17,"xp":4321,"wave":29,"stage":8,"clears":55,"bossWins":2,"bossClears":["elder-dragon","void-matriarch"],
		"pity":23,"team":["golem","crimson","jade",null],
		"owned":[{"id":"golem","level":21,"stars":3,"ascension":1},{"id":"crimson","level":14,"stars":2,"ascension":0},{"id":"jade","level":9,"stars":1,"ascension":0}],
		"pets":["wisp","fox"],"activePet":"fox","petProgress":{"wisp":{"level":4,"stars":1},"fox":{"level":12,"stars":3}},
		"equipment":[{"uid":"gear-a","itemId":"iron-sword","level":7},{"uid":"gear-b","itemId":"traveler-mail","level":4}],
		"equipped":{"golem":{"weapon":"gear-a"},"crimson":{"armor":"gear-b"}},
		"inventory":[{"id":"potion-luck","count":4}],
		"dungeon":{"day":"2026-12-08","entries":2,"floor":5},
		"worldBoss":{"day":"2026-12-08","attempts":1,"bestDamage":456,"totalDamage":789,"defeats":1}
	}
func _run() -> void:
	var fixture := _fixture()
	var raw := JSON.stringify(fixture)
	var parsed := WebSaveImporter.parse_json(raw)
	_check(not parsed.has("error"), "Valid current web save must import.")
	if parsed.has("data"):
		var data: Dictionary = parsed["data"]
		_check(int(data["schema_version"]) == GameState.SAVE_VERSION and int(data["web_import_source_schema"]) == 9, "Web schema 9 must map to the current native save version.")
		for key in ["gems","gold","tickets","essence","pet_essence","level","xp","wave","stage","clears","boss_wins","pity"]:
			var web_key: String = str({"pet_essence":"petEssence","boss_wins":"bossWins"}.get(key,key))
			_check(int(data[key]) == int(fixture[web_key]), "Imported progression field %s must preserve its value." % key)
		_check(data["team"] == fixture["team"] and data["owned"].size() == 3, "Party slots and owned hero progression must be preserved.")
		_check(data["pets"] == fixture["pets"] and data["active_pet"] == "fox" and int(data["pet_progress"]["fox"]["stars"]) == 3, "Pet ownership, active pet and evolution must be preserved.")
		_check(data["equipment"].size() == 2 and data["equipped"]["golem"]["weapon"] == "gear-a" and data["equipped"]["crimson"]["armor"] == "gear-b", "Equipment inventory and per-hero slots must be preserved.")
		_check(data["dungeon"]["day"] == "2026-12-08" and int(data["dungeon"]["floor"]) == 5 and data["boss_clears"].size() == 2, "Dungeon and boss progression must be preserved.")
		_check(str(data["web_import_snapshot_json"]) == raw and int(data["web_import_source_schema"]) == 9, "Full web snapshot, including not-yet-native world boss data, must remain recoverable.")
		var normalized: Dictionary = GameState.new()._normalize(data)
		_check(normalized["equipment"].size() == 2 and normalized["pets"] == fixture["pets"] and normalized["web_import_snapshot_json"] == raw, "Native save normalization must retain imported systems and the original web snapshot.")
	var bad_schema := fixture.duplicate(true)
	bad_schema["schemaVersion"] = 8
	_check(WebSaveImporter.parse_json(JSON.stringify(bad_schema)).has("error"), "Unsupported web schema must be rejected explicitly.")
	var bad_currency := fixture.duplicate(true)
	bad_currency["gems"] = -1
	_check(WebSaveImporter.parse_json(JSON.stringify(bad_currency)).has("error"), "Negative currency must be rejected.")
	var bad_team := fixture.duplicate(true)
	bad_team["team"] = ["golem","golem",null,null]
	_check(WebSaveImporter.parse_json(JSON.stringify(bad_team)).has("error"), "Duplicate party heroes must be rejected.")
	var bad_pet := fixture.duplicate(true)
	bad_pet["activePet"] = "unknown-pet"
	_check(WebSaveImporter.parse_json(JSON.stringify(bad_pet)).has("error"), "Unknown active pet must be rejected.")
	var bad_gear := fixture.duplicate(true)
	bad_gear["equipped"]["golem"]["weapon"] = "gear-b"
	_check(WebSaveImporter.parse_json(JSON.stringify(bad_gear)).has("error"), "Gear assigned to the wrong slot must be rejected.")
	var bad_pity := fixture.duplicate(true)
	bad_pity["pity"] = 50
	_check(WebSaveImporter.parse_json(JSON.stringify(bad_pity)).has("error"), "Out-of-range pity counter must be rejected.")
	_check(WebSaveImporter.parse_json("{").has("error"), "Malformed JSON must be rejected safely.")
	_check(WebSaveImporter.parse_json(JSON.stringify(["not","a","save"])).has("error"), "Non-object JSON must be rejected safely.")
