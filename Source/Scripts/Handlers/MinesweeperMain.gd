extends TileMapLayer

@onready var GameNode = get_node("../")
@onready var sfxManager = GameNode.get_node("Sounds")

# example dictionary | {pos[x,y], type, state, ...}
@export var tileArray:Array
var minesPlaced:bool
var placedMines:int
var openTiles:int

func Reset():
	tileArray = []
	minesPlaced = false
	placedMines = 0
	openTiles = 0

var tileAtlas: Dictionary = { # title : [x,y]
	"close" : Vector2i(0,0),
	"flagged" : Vector2i(1,0),
	"bombStale" : Vector2i(2,0),
	"bombExploded" : Vector2i(0,3),
	"wrongFlag" : Vector2i(1,3),
	
	0 : Vector2i(3,0),
	1 : Vector2i(0,1),
	2 : Vector2i(1,1),
	3 : Vector2i(2,1),
	4 : Vector2i(3,1),
	5 : Vector2i(0,2),
	6 : Vector2i(1,2),
	7 : Vector2i(2,2),
	8 : Vector2i(3,2)
}

enum TileTypes {
	clear,
	protected, # Clear but cant be overwriten
	bomb,
}

enum TileStates {
	close,
	open,
	flagged,
	exploded,
}


# Helper Funcs
var surroundingTiles = [
	[-1, -1], [-1, 0], [-1, 1],
	[0, -1], [0, 1],
	[1, -1], [1, 0], [1, 1],
]

func getSurround(tileData):
	var tiles = []
	for cell in surroundingTiles:
		var tile = getTileData(Vector2i(tileData.pos[0]+cell[0], tileData.pos[1]+cell[1]))
		if not tile: continue
		tiles.append(tile)
	return tiles

func getMockBombs(tileData):
	var bombs = 0
	for cell in surroundingTiles:
		var tile = getTileData(Vector2i(tileData.pos[0]+cell[0], tileData.pos[1]+cell[1]))
		var check = tile and (tile.state == TileStates.flagged or tile.state == TileStates.exploded)
		if not check: continue
		
		bombs +=1
	return bombs

func getSurroundBombs(tileData):
	var bombs = 0
	for cell in surroundingTiles:
		var tile = getTileData(Vector2i(tileData.pos[0]+cell[0], tileData.pos[1]+cell[1]))
		var check = tile and tile.type == TileTypes.bomb
		if not check: continue
		
		bombs +=1
	return bombs

func getTileData(pos):
	var tile
	for v in tileArray: # could also get x and y from undoing x=n%size.x and y=n/size.x
		if v and Vector2i(v.pos[0], v.pos[1]) == pos:
			tile = v
	return tile


# Setup / Board Manipulation
func AddMines():
	if placedMines < GAME.INFO.BombCount:
		var chosen = tileArray[randi_range(0,tileArray.size()-1)]
		var isFree = (chosen["type"] != TileTypes.bomb and
			chosen["type"] != TileTypes.protected and
			chosen["state"] != TileStates.open
		)
		
		if not isFree: return AddMines()
		chosen["type"] = TileTypes.bomb
		placedMines += 1
		AddMines()
		ReBoard()

func SetupBlank(): # Sets the board to specifications set... suuum where
	clear()
	tileArray.clear()
	minesPlaced = false
	placedMines = 0
	
	var size = GAME.INFO.BoardSize
	for n in size[0] * size[1]:
		var x = n % size[0]
		var y = floori(n / size[0])
		set_cell(Vector2i(x, y), 0, tileAtlas["close"])
		tileArray.append({"pos": [x,y], "type": TileTypes.clear, "state": TileStates.close})
	
	ReBoard() # le magical reposition used everywhere

func ReBoard():
	# Positioning
	var WindowSize = GAME.WindowSettings.size
	var boardSize = get_used_rect().size
	var tilesize = tile_set.tile_size
	
	position.x = (WindowSize.x - boardSize.x * tilesize.x) / 2
	position.y = (WindowSize.y - boardSize.y * tilesize.y) / 2
	
	#Size


# Tile Functions	
func BombDetonate(tileData): # Runs once a bomb is open
	openTiles += 1
	GAME.Events.append("explode")
	
	tileData.state = TileStates.exploded
	set_cell(
		Vector2i(tileData.pos[0], tileData.pos[1]), 
		0, tileAtlas["bombExploded"]
	)
	GAME.GameCalculate("GAME", {
		"boardLoss": true,
		"explodedTile": tileData
	})
	if GAME.Events.has("explode"):
		sfxManager.PlaySound("Bomb")
		ReBoard()
		GameNode.LifeLost()
	for a in GAME.Events.count("explode"):
		GAME.Events.erase("explode")

func OpenClear(tileData):
	openTiles += 1
	sfxManager.PlaySound("Click")
	var bombs = getSurroundBombs(tileData)
	
	tileData.state = TileStates.open
	
	if openTiles <= 1:
		for cell in surroundingTiles:
			var tile = getTileData(Vector2i(tileData.pos[0]+cell[0], tileData.pos[1]+cell[1]))
			if not tile: continue
			tile["type"] = TileTypes.protected
		AddMines()
			
	set_cell(
		Vector2i(tileData.pos[0], tileData.pos[1]), 
		0, tileAtlas[bombs]
	)
	
	if bombs == 0:
		TileGroupOpen(tileData)

func TileGroupOpen(tileData):
	for cell in surroundingTiles:
		var newtileData = getTileData(Vector2i(tileData.pos[0]+cell[0], tileData.pos[1]+cell[1]))
		if not newtileData: continue
		if newtileData.state != TileStates.close: continue
		
		TileOpen(newtileData)

func TileOpen(tileData): # Opens Tiles and ignores flagged, if already open near check
	if not tileData: return
	
	match tileData.state:
		TileStates.close:
			GAME.GameCalculate("GAME", {
				"tileOpen": true,
				"tileData": tileData
			})
			
			match tileData.type:
				TileTypes.bomb:
					return BombDetonate(tileData)
				TileTypes.clear or TileTypes.protected:
					return OpenClear(tileData)
			OpenClear(tileData)
				
			GAME.GameCalculate("GAME", {
				"tileOpened": true,
				"tileData": tileData
			})
		TileStates.open:
			
			if getMockBombs(tileData) == getSurroundBombs(tileData):
				TileGroupOpen(tileData)

func TileFlag(tileData): # Flags Tiles and ignores already open
	if not tileData: return
	
	var flag = tileData.state == TileStates.close
	if not flag and tileData.state != TileStates.flagged: return
	
			
	var flagAtlas = "flagged" if flag else "close"
	tileData.state = TileStates.flagged if flag else TileStates.close
	set_cell(
		Vector2i(tileData.pos[0], tileData.pos[1]), 
		0, tileAtlas[flagAtlas]
	)
	sfxManager.PlaySound("Flag")
	GAME.GameCalculate("GAME", {
		"tileFlag": true,
		"tileData": tileData
	})
		
func TileInteract(button_index, tile): # Calls to TileOpen and TileFlag
	var size = GAME.INFO.BoardSize
	if tile.x >= 0 and tile.y >= 0 and tile.x < size[0] and tile.y < size[1]:
		var tileData = getTileData(tile)
		if button_index == MouseButton.MOUSE_BUTTON_LEFT:
			TileOpen(tileData)
		elif button_index == MouseButton.MOUSE_BUTTON_RIGHT:
			TileFlag(tileData)
	isWin()


# Game Functions
func isWin():
	var finished = true
	for tile in tileArray:
		if tile.type == TileTypes.bomb: continue
		if tile.state != TileStates.open: 
			finished = false
			break
	
	if not finished: return
	Win()
	
func Win():
	GAME.GameCalculate("GAME", {
		"boardWon": true,
	})
	GameNode.RoundWin()


# Build-in Functions
func _input(InputEvent):
	if InputEvent is InputEventMouseButton and InputEvent.pressed:
		var Click = InputEvent.button_index == MouseButton.MOUSE_BUTTON_LEFT or InputEvent.button_index == MouseButton.MOUSE_BUTTON_RIGHT
		var tile = local_to_map(to_local(InputEvent.position))
		if Click:
			TileInteract(InputEvent.button_index, tile)
			
	#elif InputEvent is InputEventAction and InputEvent.pressed and InputEventAction.new()
