extends RefCounted
class_name EterEquipmentCatalog

# Catálogo espelhado de src/data.js. IDs e custos são estáveis.
const ITEMS: Dictionary = {
	"iron-sword": {"id":"iron-sword","name":"Lâmina de Ferro","slot":"weapon","rarity":"Comum","atk":12,"hp":0,"cost":180,"emoji":"⚔️","description":"+12 ATQ"},
	"ember-blade": {"id":"ember-blade","name":"Espada das Brasas","slot":"weapon","rarity":"Raro","atk":28,"hp":0,"cost":650,"emoji":"🔥","description":"+28 ATQ"},
	"astral-edge": {"id":"astral-edge","name":"Fio Astral","slot":"weapon","rarity":"Épico","atk":48,"hp":0,"cost":1400,"emoji":"✨","description":"+48 ATQ"},
	"traveler-mail": {"id":"traveler-mail","name":"Cota do Viajante","slot":"armor","rarity":"Comum","atk":0,"hp":35,"cost":180,"emoji":"🛡️","description":"+35 PV"},
	"bastion-plate": {"id":"bastion-plate","name":"Armadura do Bastião","slot":"armor","rarity":"Raro","atk":0,"hp":85,"cost":650,"emoji":"🏰","description":"+85 PV"},
	"celestial-aegis": {"id":"celestial-aegis","name":"Égide Celestial","slot":"armor","rarity":"Épico","atk":0,"hp":140,"cost":1400,"emoji":"💠","description":"+140 PV"},
	"lucky-charm": {"id":"lucky-charm","name":"Amuleto da Fortuna","slot":"relic","rarity":"Incomum","atk":8,"hp":18,"cost":350,"emoji":"🍀","description":"+8 ATQ · +18 PV"},
	"moon-sigil": {"id":"moon-sigil","name":"Selo Lunar","slot":"relic","rarity":"Raro","atk":18,"hp":35,"cost":850,"emoji":"🌙","description":"+18 ATQ · +35 PV"},
	"void-core": {"id":"void-core","name":"Núcleo do Vazio","slot":"relic","rarity":"Lendário","atk":38,"hp":65,"cost":2200,"emoji":"🔮","description":"+38 ATQ · +65 PV"}
}
const SLOTS := ["weapon", "armor", "relic"]
const SLOT_NAMES := {"weapon":"Arma","armor":"Armadura","relic":"Relíquia"}

static func ids() -> Array:
	return ITEMS.keys()
