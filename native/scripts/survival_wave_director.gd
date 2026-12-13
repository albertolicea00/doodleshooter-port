class_name SurvivalWaveDirector
extends RefCounted

const RANGED = ["grunt", "sentry"]
const CLOSE_RANGE = ["rusher", "bomber", "skater", "scrap_spider"]
const SPECIALISTS = [
	"sniper", "flyer", "heavy", "shield", "slinger", "blotter",
	"moth", "ram", "medic", "splitter", "pocket_picker", "chalk_puffer",
]

var random := RandomNumberGenerator.new()
var ranged_bag: Array[String] = []
var close_bag: Array[String] = []
var specialist_bag: Array[String] = []
var boss_bag: Array[String] = []
var previous_bosses: Array[String] = []

func _init() -> void:
	random.randomize()

func enemies(wave: int, difficulty: int, count: int) -> Array[String]:
	var roster: Array[String] = []
	var share := minf(0.45, 0.15 + wave * 0.025 + difficulty * 0.025)
	var specials := mini(count, maxi(1, roundi(count * share)))
	if wave == 1:
		specials = mini(specials, 1)
	var core_count := count - specials
	var core_types: Array[String] = []
	if core_count > 0:
		core_types.append(draw(ranged_bag, RANGED, []))
	for slot in mini(2 if wave < 5 else 3, core_count - core_types.size()):
		core_types.append(draw(close_bag, CLOSE_RANGE, core_types))
	if wave >= 5 and core_count > core_types.size():
		core_types.append(draw(ranged_bag, RANGED, core_types))
	var core_bag: Array[String] = []
	var previous_core := ""
	for slot in core_count:
		previous_core = draw(core_bag, core_types, [previous_core])
		roster.append(previous_core)
	var previous_specialist := ""
	for slot in specials:
		var specialist := draw(specialist_bag, SPECIALISTS, [previous_specialist])
		previous_specialist = specialist
		# Give each specialist its own section of the wave, with a varying position inside it.
		var start := int(float(slot * count) / specials)
		var end := int(float((slot + 1) * count) / specials) - 1
		roster.insert(mini(roster.size(), random.randi_range(start, end)), specialist)
	return roster

func bosses(wave: int, difficulty: int) -> Array[String]:
	var roster: Array[String] = []
	var count := 1
	if (difficulty == 2 and wave >= 25) or (difficulty == 3 and wave >= 20):
		count = 2
	if difficulty == 3 and wave >= 40:
		count = 3
	for slot in count:
		if boss_bag.is_empty():
			boss_bag.assign(PortBossDesigns.BOSS_IDS)
		var eligible := boss_bag.filter(func(id: String) -> bool: return not roster.has(id))
		var fresh := eligible.filter(func(id: String) -> bool: return not previous_bosses.has(id))
		var picks := fresh if not fresh.is_empty() else eligible
		var id: String = picks[random.randi_range(0, picks.size() - 1)]
		boss_bag.erase(id)
		roster.append(id)
	previous_bosses = roster
	return roster

func draw(bag: Array[String], choices: Array, avoid: Array[String]) -> String:
	if bag.is_empty():
		bag.assign(choices)
	var eligible := bag.filter(func(id: String) -> bool: return not avoid.has(id))
	var picks := eligible if not eligible.is_empty() else bag
	var id: String = picks[random.randi_range(0, picks.size() - 1)]
	bag.erase(id)
	return id
