extends Node
# Game Globals?
var WindowSettings = {
	'size': {
		'x': 960,
		'y': 540
	}
}

# Funny balatro reference
const C = {
	BLACK = Color("222034"),
	DEEP_BLACK = Color("1C1A2E"),
	BLUE = Color("5957FF"),
	GREEN = Color("3D8D3C"),
	RED = Color("FF4242"),
	
	ARCANGLE = Color("81FFAD")
}

var OBJECTS = {
	item = {},
	enemy = {},
}

enum object { # ordered for UI
	enemy,
	item,
	#bait,
	#charm,
}

enum states {
	game,
	intermission,
	end,
}

# 	vvvv  current game values 
var INFO = {}

var Events = []
	
var lang = "en_us"
	
# Game objects
func ImplementObject(obj:Dictionary):
	## add to el list
	OBJECTS[obj.objType] = OBJECTS[obj.objType] if OBJECTS.has(obj.objType) else {}
	OBJECTS[obj.objType][obj.id] = obj

func AddObject(objType, objID:String):
	# Add Modifiers
	var obj = OBJECTS[objType].get(objID) if OBJECTS.has(objType) else null
	if not obj: return
	if obj.has("addMod"):	# addMod = {plus = {lives = 1}, times, set}
		obj["addMod"].call(obj,1)
					
	INFO.Objects[obj.objType] = INFO.Objects[obj.objType] if INFO.Objects.has(obj.objType) else {}
	INFO.Objects[obj.objType][obj.id] = obj
	GameCalculate("GAME", {"objAdd":true, "object":obj})

func RemoveObject(objType, objID:String):
	# Add Modifiers
	var obj = OBJECTS[objType].get(objID) if OBJECTS.has(objType) else null
	
	if (not obj or 
		not INFO.Objects[obj.objType] or 
		not INFO.Objects[obj.objType][obj.id]): 
		return
		
		
	if obj.has("addMod"):
		obj["addMod"].call(obj,-1)
				
	INFO.Objects[obj.objType].erase(obj.id)
	GameCalculate("GAME", {"objRemove":true, "objID":objID})

func getNewObject(objType, layer := 0):
	if layer == 50: return
	
	var object = OBJECTS[objType]
	if not object: return
	
	var randItem = object[object.keys()[randi_range(0,len(object)-1)]]
	if INFO.Objects.get(objType) and INFO.Objects.get(objType).get(randItem.id):
		return getNewObject(objType, layer+1)
	
	return randItem

# Calculations are ONLY for objects, not the actual minesweeper
func GameCalculate(source:String, context:Dictionary): # e.g; game, {tileOpen: true, pos: {x=0,y=0}, type: clear}
	for objType in INFO.Objects: # "item"
		for object in INFO.Objects[objType]: # for object in {}
			if INFO.Objects[objType][object].get("calculate"):
				INFO.Objects[objType][object]["calculate"].call(INFO.Objects[objType][object], source, context) # i think this does thte check for me
	
	
	
# Game resetting and starting
func HardReset():
	INFO = {
		Round = {
			maxReached = 0,
			newRound = true,
			lastshop = 0,
			
			wonBoards = 0,
			roundCount = 0
		},
		REALRound = 0,
		GAMERound = 0,
		justDied = false,
		Lives = 3,
		
		BoardSize = [0,0],
		BombCount = 0,
		
		Stats = {
			ShopsReached = 0
		},
		Modifiers = {
			timeScale = 1,
			
			mapScaling = 1, # times
			mapSize = [0,0], # plus
			
			bombScaling = 1, # times
			bombCount = 0, # plus
		},
		
		Objects = {	# easier navigation, also must be a name of an object from the enum
			item = {},
			enemy = {},
		}
	}
	
func LoadFromSave():	# eventually will check for a save, if it doesnt exist just use HardReset()
	HardReset()
	return true

func Reset():
	var Round = INFO.Round.roundCount
	
	var mod = INFO.Modifiers
	var mapScale = mod.mapScaling
	var isntUniform = mapScale is Array
	
	var xmod = mapScale[0] if isntUniform else mapScale
	var ymod = mapScale[1] if isntUniform else mapScale
	#set
	INFO.BoardSize = [
		randi_range(floor(5 + Round * .16), floor(5 + Round * .22)) * xmod,
		randi_range(floor(5 + Round * .16), floor(5 + Round * .22)) * xmod,
	]
	#add
	INFO.BoardSize = [
		INFO.BoardSize[0] + mod.mapSize[0],
		INFO.BoardSize[1] + mod.mapSize[1]
	]
	# floor
	INFO.BoardSize = [
		int(floor(INFO.BoardSize[0])),
		int(floor(INFO.BoardSize[1]))
	]
	
	INFO.BombCount = randi_range(2 + Round * 0.4, 4 + Round * 0.4)
	INFO.BombCount *= mod.bombScaling
	INFO.BombCount += mod.bombCount

func _ready():
	HardReset()
