extends Node

const SAVE_PATH := "user://savegame.save"

var gameRound := 0
var depth := 0
var lives := 3
var points := 0

var CELL_ROWS := 5
var CELL_COLUMNS := 5
var MINE_COUNT := 3

var currentCells: Array[int] = []
var revealedCells: Array[bool] = []
var flaggedCells: Array[bool] = []

var ShopState := "E"
var enemy_items := []
var shop_items := []
var bait_items := []
var selected_enemy := ""
var selected_items := {}

var minesPlaced = false
var fromcontinue = false

var owned_baits := []
var owned_items := []
var enemies := []
var Biome := "Base"
var State := "G"
var gameTime := 0

func _ready() -> void:
	loadData()

func saveData() -> void:
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if save_file == null:
		push_error("GameData: could not open save file for writing (%s)" % error_string(FileAccess.get_open_error()))
		return

	var data := {
		"gameRound": gameRound,
		"depth": depth,
		"gameTime": gameTime,
		"lives": lives,
		
		"currentCells": currentCells,
		"revealedCells": revealedCells,
		"flaggedCells": flaggedCells,
		"minesPlaced": minesPlaced,
		
		"enemy_items" : enemy_items,
		"shop_items" : shop_items,
		"bait_items" : bait_items,
		
		"enemies": enemies,
		"baits" : owned_baits,
		
		"Biome": Biome,
	}

	save_file.store_line(JSON.stringify(data))
	save_file.close()

func loadData() -> bool:
	print("Hello")
	if not FileAccess.file_exists(SAVE_PATH):
		print('agerfv')
		return false

	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if save_file == null:
		push_error("GameData: could not open save file for reading (%s)" % error_string(FileAccess.get_open_error()))
		return false

	var line := save_file.get_line()
	save_file.close()

	var parsed = JSON.parse_string(line)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("GameData: save file was empty or corrupt, ignoring it.")
		return false

	gameRound = parsed.get("gameRound", 0)
	depth = parsed.get("depth", 0)

	currentCells.clear()
	for v in parsed.get("currentCells", []):
		currentCells.append(int(v))

	revealedCells.clear()
	for v in parsed.get("revealedCells", []):
		revealedCells.append(bool(v))

	flaggedCells.clear()
	for v in parsed.get("flaggedCells", []):
		flaggedCells.append(bool(v))

	minesPlaced = parsed.get("minesPlaced", false)
	
	enemies = parsed.get("enemies", [])
	owned_baits = parsed.get("baits", [])
	
	gameTime = parsed.get("gameTime", 0)
	lives = parsed.get("lives", 1)
	#Biome = parsed.get("Biome", "Base")
	#pastBiomes = parsed.get("pastBiomes", ["Base"])
	
	return true

func hasSaveFile() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func deleteSaveFile() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func resetData() -> void:
	gameRound = 0
	depth = 0
	lives = 3
	points = 0

	currentCells = []
	revealedCells = []
	flaggedCells = []

	minesPlaced = false
	fromcontinue = false

	for enemy in enemies:
		if typeof(enemy) != 4:
			enemy.queue_free()
	enemies = []
	owned_baits = []
	Biome = "Base"
	State = "G"
	ShopState = "E"
	gameTime = 0
	#if Bool:
	saveData() # gotta save so u cant just go back to old save
