extends SceneTree
const GameState = preload("res://scripts/game_state.gd")
const GachaRules = preload("res://scripts/gacha_rules.gd")
var failures := 0
func _initialize() -> void:
	_run()
	if failures == 0:
		print("Native gacha regression: rarity catalog, pity, duplicates, compensation, ten-pulls and currency safety; 0 failures.")
		quit(0)
	else:
		push_error("Native gacha regression: %d failure(s)." % failures)
		quit(1)
func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _run() -> void:
	_check(GachaRules.catalog_error().is_empty(), "All seven rarity tiers must have candidates and weights totaling 100%.")
	var state: Dictionary = GameState.fresh_state()
	state["gems"] = 5000
	state["tickets"] = 20
	var first := GachaRules.summon(state, 1, false, [0.0, 0.0])
	_check(not first.has("error") and int(state["gems"]) == 4900 and int(state["pity"]) == 1, "Single summon must deduct 100 gems and advance pity.")
	if not first.has("error"):
		var hero_id := str(first["results"][0]["hero_id"])
		var duplicate := GachaRules.summon(state, 1, false, [0.0, 0.0])
		_check(not duplicate.has("error") and bool(duplicate["results"][0]["duplicate"]), "Repeated hero must be marked as duplicate.")
		var index := -1
		for i in range(state["owned"].size()):
			if str(state["owned"][i]["id"]) == hero_id:
				index = i
				break
		_check(index >= 0 and int(state["owned"][index]["stars"]) >= 2, "Duplicate must increase hero stars.")
		if index >= 0:
			state["owned"][index]["stars"] = 5
			var before_gems := int(state["gems"])
			var before_essence := int(state["essence"])
			var max_duplicate := GachaRules.summon(state, 1, false, [0.0, 0.0])
			_check(not max_duplicate.has("error") and int(max_duplicate["results"][0]["compensation_gems"]) == 50, "Max-star duplicate must return 50 gem compensation.")
			_check(int(state["gems"]) == before_gems - 50 and int(state["essence"]) == before_essence + 1, "Max-star duplicate must add essence and net 50 gems after the 100-gem cost.")
	state["pity"] = GachaRules.PITY_LIMIT
	var mythic := GachaRules.summon(state, 1, false, [0.0, 0.0])
	_check(not mythic.has("error") and str(mythic["results"][0]["rarity"]) == "Mítico" and int(state["pity"]) == 0, "Pity low roll must guarantee Mythic and reset counter.")
	state["pity"] = GachaRules.PITY_LIMIT
	var secret := GachaRules.summon(state, 1, false, [0.999, 0.0])
	_check(not secret.has("error") and str(secret["results"][0]["rarity"]) == "Secreto" and int(state["pity"]) == 0, "Pity upper roll must allow Secret and reset counter.")
	var before_ten := int(state["gems"])
	var rolls: Array = []
	for i in range(20):
		rolls.append(0.0)
	var ten := GachaRules.summon(state, 10, false, rolls)
	var ten_compensation := 0
	if not ten.has("error"):
		for result in ten["results"]:
			ten_compensation += int(result.get("compensation_gems", 0))
	_check(not ten.has("error") and ten["results"].size() == 10 and int(ten["spent"]) == 900 and int(state["gems"]) == before_ten - 900 + ten_compensation, "Ten-pull must grant ten results at the discounted cost, including duplicate compensation.")
	var tickets_before := int(state["tickets"])
	var ticket_ten := GachaRules.summon(state, 10, true, rolls)
	_check(not ticket_ten.has("error") and int(state["tickets"]) == tickets_before - 10, "Ten-ticket summon must spend exactly ten tickets.")
	var poor: Dictionary = GameState.fresh_state()
	poor["gems"] = 99
	var denied := GachaRules.summon(poor, 1, false, [0.0, 0.0])
	_check(denied.has("error") and int(poor["gems"]) == 99 and int(poor["pity"]) == 0, "Insufficient currency must not change balances or pity.")
	var incomplete: Dictionary = GameState.fresh_state()
	var invalid_sequence := GachaRules.summon(incomplete, 10, false, [0.0, 0.0])
	_check(invalid_sequence.has("error") and int(incomplete["gems"]) == 500 and int(incomplete["pity"]) == 0, "Incomplete deterministic input must fail before spending currency.")
