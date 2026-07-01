class_name GameDirector
extends Node
## Ties the loops into a completable game. Registers the discovery quest (sized to the
## number of POIs), advances it as places are found, and watches for the win condition —
## every place discovered AND every wandering spirit dissolved — then triggers the zen
## ending. Reaches the world only through the Pois/Spirits/Quests singletons + the menus
## reference; the win check itself is a pure static so it's unit-testable.

const DISCOVER_QUEST := "discover"
const COLLECT_QUEST := "collect"

var menus: Node = null
var _won := false


func _ready() -> void:
	# Deferred so landmarks have registered all their POIs first.
	call_deferred("_setup")


func _setup() -> void:
	# Traversal loop: a side quest to gather the scattered wisps (does not gate the
	# ending — some perch on high ledges only the chained jump reaches). Added BEFORE
	# the discovery quest so the HUD tracker keeps the main quest primary (tracked() =
	# most-recently-added incomplete), then falls to the wisps once discovery is done.
	if Wisps.total() > 0:
		Quests.add(COLLECT_QUEST, "Fuochi Fatui", "Raccogli i fuochi fatui", Wisps.total())
		Wisps.collected.connect(_on_collected)
	Quests.add(DISCOVER_QUEST, "I Luoghi Sacri", "Scopri i luoghi del lago", Pois.total())
	Pois.discovered.connect(_on_discovered)
	Spirits.count_changed.connect(_on_spirits)
	_check_win()


func _on_collected(id: String, _count: int, _total: int) -> void:
	if id != "": # "" is a restore nudge
		Quests.advance(COLLECT_QUEST)


func _on_discovered(poi_name: String, _count: int, _total: int) -> void:
	if poi_name != "": # "" is a restore nudge, not a fresh discovery
		Quests.advance(DISCOVER_QUEST)
	_check_win()


func _on_spirits(_remaining: int) -> void:
	_check_win()


# Pure win rule: all places found and all spirits gone.
static func is_won(discovered: int, total: int, spirits_left: int) -> bool:
	return total > 0 and discovered >= total and spirits_left <= 0


func _check_win() -> void:
	if _won:
		return
	if is_won(Pois.discovered_count(), Pois.total(), Spirits.remaining()):
		_won = true
		if menus and menus.has_method("show_ending"):
			menus.show_ending("La quiete è tornata a Monte Pelatos.")
