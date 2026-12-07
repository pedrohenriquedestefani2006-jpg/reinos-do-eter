extends RefCounted
class_name EterEquipmentRules

const Catalog = preload("res://scripts/equipment_catalog.gd")

static func definition(item_id: String) -> Dictionary:
	return Catalog.ITEMS.get(item_id, {})

static func owned_item(state: Dictionary, uid: String) -> Dictionary:
	for item in state.get("equipment", []):
		if str(item.get("uid", "")) == uid:
			return item
	return {}

static func upgrade_cost(state: Dictionary, uid: String) -> int:
	var item := owned_item(state, uid)
	if item.is_empty():
		return -1
	var def := definition(str(item.get("itemId", "")))
	if def.is_empty() or int(item.get("level", 1)) >= 20:
		return -1
	return maxi(1, roundi(float(def["cost"]) * (0.65 + float(int(item["level"]) - 1) * 0.35)))

static func forge(state: Dictionary, item_id: String, uid: String = "") -> Dictionary:
	var def := definition(item_id)
	if def.is_empty():
		return {"error":"Equipamento não encontrado."}
	for item in state.get("equipment", []):
		if str(item.get("itemId", "")) == item_id:
			return {"error":"Você já possui este equipamento."}
	if int(state.get("gold", 0)) < int(def["cost"]):
		return {"error":"Ouro insuficiente: necessário %d." % int(def["cost"])}
	if uid.is_empty():
		return {"error":"Identificador de equipamento inválido."}
	state["gold"] = int(state["gold"]) - int(def["cost"])
	state["equipment"].append({"uid":uid,"itemId":item_id,"level":1})
	return {"uid":uid,"cost":int(def["cost"])}

static func upgrade(state: Dictionary, uid: String) -> Dictionary:
	var item := owned_item(state, uid)
	var cost := upgrade_cost(state, uid)
	if item.is_empty() or cost < 0:
		return {"error":"Equipamento inválido ou no nível máximo."}
	if int(state.get("gold", 0)) < cost:
		return {"error":"Ouro insuficiente: necessário %d." % cost}
	state["gold"] = int(state["gold"]) - cost
	item["level"] = int(item.get("level", 1)) + 1
	return {"level":int(item["level"]),"cost":cost}

static func equip(state: Dictionary, hero_id: String, uid: String) -> Dictionary:
	var owned_hero := false
	for hero in state.get("owned", []):
		if str(hero.get("id", "")) == hero_id:
			owned_hero = true
			break
	if not owned_hero:
		return {"error":"Herói não desbloqueado."}
	var item := owned_item(state, uid)
	if item.is_empty():
		return {"error":"Equipamento não está no inventário."}
	var def := definition(str(item.get("itemId", "")))
	if def.is_empty():
		return {"error":"Equipamento inválido."}
	var slots: Dictionary = state.get("equipped", {})
	for other_hero in slots.keys():
		var other: Dictionary = slots[other_hero]
		if str(other.get(str(def["slot"]), "")) == uid:
			other.erase(str(def["slot"]))
	if not slots.has(hero_id):
		slots[hero_id] = {}
	slots[hero_id][str(def["slot"])] = uid
	state["equipped"] = slots
	return {"item":def,"hero_id":hero_id}

static func unequip(state: Dictionary, hero_id: String, slot: String) -> Dictionary:
	if not Catalog.SLOTS.has(slot):
		return {"error":"Espaço inválido."}
	var slots: Dictionary = state.get("equipped", {})
	if not slots.has(hero_id) or not slots[hero_id].has(slot):
		return {"error":"Nenhum item equipado nesse espaço."}
	var uid := str(slots[hero_id][slot])
	slots[hero_id].erase(slot)
	return {"uid":uid}

static func hero_gear_bonus(state: Dictionary, hero_id: String) -> float:
	var bonus := 0.0
	var slots: Dictionary = state.get("equipped", {}).get(hero_id, {})
	for slot in slots.keys():
		var item := owned_item(state, str(slots[slot]))
		var def := definition(str(item.get("itemId", "")))
		if not def.is_empty():
			bonus += float(int(def["atk"]) + int(def["hp"])) * (1.0 + float(maxi(0, int(item.get("level", 1)) - 1)) * 0.12)
	return bonus
