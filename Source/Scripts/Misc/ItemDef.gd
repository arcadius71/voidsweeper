extends Node
# script js kinda there, sets the GAME.ENEMIES table up
@onready var Game: Node2D				= get_node("../")
@onready var Minesweeper: TileMapLayer	= Game.get_node("Minesweeper")
@onready var sfxManager 				= Game.get_node("Sounds")
@onready var HUD: Control				= Game.get_node("HUD")

@onready var placeholderImg				= load("res://Assets/Images/placeholder.png")

func registerItem(id:String, Path:String, definition = {}):
	var icon = load("res://Assets/Images/obj/Items/" + Path + ".png")
	var itemTable = definition
	definition["id"] 		= id
	definition["icon"] 		= icon if icon else placeholderImg
	definition["objType"] 	= "item"
	
	# additionally req from EnemyDef can be used in the definition
	
	GAME.ImplementObject(itemTable)
	
# Item registry YES I DID JUST COPY AND PASTE!
func _init():
# Wirecutter
	registerItem("wirecutter", "wirecutter", {
		calculate = func(_self, _source, context):	
			if context.has('boardLoss'):
				if randf() <= .3:
					for a in GAME.Events.count("explode"):
						GAME.Events.erase("explode")
					sfxManager.PlaySound("defuse")
	})

# Solid pole
	registerItem("solidpole", "heavypole", {
		calculate = func(_self, _source, context):	
			if context.has('tileFlag'):
				var tileData = context.tileData
				if tileData.type != Minesweeper.TileTypes.bomb:
					GAME.RemoveObject("item", "solidpole")
					return
				
				var vecPos = Vector2i(tileData.pos[0], tileData.pos[1])
				if Minesweeper.get_cell_atlas_coords(vecPos) == Vector2i(1,0):
					Minesweeper.set_cell( Vector2i(tileData.pos[0], tileData.pos[1]) , 0 , Vector2i(0, 5) )
	})

# Cthulhu's severed Eye
	registerItem("cthuEye", "eyeball", {
		spritesheet = load("res://Assets/Images/TilesArt.png"),
		Uses = 0,
		MaxUses = 1,
		
		objectOpac = 1,
			
		calculate = func(_self, _source, context):	
			if context.has('keyPress'):
				if _self.Uses >= _self.MaxUses: return
				var event = context.inputEvent
				if event is InputEventKey and event.is_released() and event.get_keycode() == KEY_R:
					var ms = Minesweeper # need it smaller
					var size = GAME.INFO.BoardSize
					var tile = ms.local_to_map(ms.get_local_mouse_position())
					if tile.x >= 0 and tile.y >= 0 and tile.x < size[0] and tile.y < size[1]:
						var bombs = ms.getSurroundBombs({pos=[tile.x, tile.y]})
						_self.Uses += 1
						
						# show bomb count
						GAME.Events.append({
							"effect": true, # needed to make the effect man see it
							
							"type": "float",
							"pos": Game.get_global_mouse_position() - Vector2(0,8),
							"dir": Vector2(0,-5),
							"duration": .35,
							
							"image": _self.spritesheet,
							"hframes": 4,
							"vframes": 4,
							"frame": bombs + 3
						})
			if context.has('boardWon'):
				_self.Uses = 0
	})

# Lost Leg
	registerItem("lostleg", "lostleg", {
		calculate = func(_self, _source, context):	
			if context.has('tileOpened'):
				for tile in Minesweeper.tileArray:
					# check if is bomb and is closed
					if tile.type != Minesweeper.TileTypes.bomb or tile.state != Minesweeper.TileStates.close: continue
					
					var freeTile = false
					## check surrounding open tiles
					for otherTile in Minesweeper.getSurround(tile):
						if otherTile.state != Minesweeper.TileStates["open"]: continue
						
						var onlybomb = true
						# then check the opened surrounding tiles of this one if it has only open tiles (minus the target tile)
						for otherotherTile in Minesweeper.getSurround(otherTile):
							# skip if its open or its the original tile
							if otherotherTile.state == Minesweeper.TileStates.open or otherotherTile.pos == tile.pos: continue
							onlybomb = false
							break
						if onlybomb:
							freeTile = true
							break
					
					if not freeTile: continue
					Minesweeper.TileFlag(tile)
	})
	
# Lilium celeritatis | Lily of Speed
	registerItem("celery", "celery", {
		addMod = func(_self, mod = 1):
			GAME.INFO.Modifiers.timeScale += .15*mod
			,
		calculate = func(_self, _source, context):
			if context.has("boardWon"):
				GAME.INFO.Round.roundCount += 1
	})
# Lilium protectionis | Lily of Protection
	registerItem("protection", "protection", {
		calculate = func(_self, _source, context):
			if context.has("boardReset"):
				GAME.INFO.Shield += 1
	})
	
# Experimental Treatment
	registerItem("exptreat", "exptreat", {	# atp i should remove the path part and just make it the id
		addMod = func(_self, mod):
				GAME.INFO.Lives += 3*mod # max i think
				GAME.INFO.Modifiers.timeScale += .33*mod # 1.33x but if its already 2x it'll be like 2.33x
	})
	
# metal detector
	registerItem("metdet", "metdet", {
		spritesheet = load("res://Assets/Images/TilesArt.png"),	
		calculate = func(_self, _source, context):
			if context.has("tileOpen") and randf() <= .25:
				var bombs = []
				for tile in Minesweeper.getSurround(context.tileData):
					if tile.type == Minesweeper.TileTypes.bomb:
						bombs.append(tile)
					
				if bombs.size() > 0:
					var pos = bombs[randi_range(0, bombs.size()-1)].pos
					pos = Minesweeper.to_global(Minesweeper.map_to_local(Vector2i(pos[0],pos[1])))
					GAME.Events.append({
						"effect": true,
						
						"type": "float",
						"pos":  pos,
						"dir": Vector2(0,-5),
						"duration": .65,
						
						"image": _self.spritesheet,
						"hframes": 4,
						"vframes": 4,
						"frame": 2
					})
	})
	
# decryption bait I FUCKING HATE THIS PIECE OF SHIT
	#registerItem("decrypt", "decryptPlacehold", {
		#addMod = func(_self, mod):
			#GAME.INFO.Modifiers.mapScaling  += 0.25 * mod
			#GAME.INFO.Modifiers.bombScaling += 0.5 * mod
			#,
	#})
	
# Corrupted Clock		needs to b balanced i think
	#registerItem("clock", "clock", {
		#title = "Corrupted Clock",
		#text = 	"Safe tiles will open every 5s
				#Round must be beaten in 45s",
		#calculate = func(_self, source, context):
			#if context.has("boardWon"):
				#GAME.INFO.Round.roundCount += 1
	#})
		
	#registerItem("oilcan", "oilcan", {			# no art or code i guess man	
		#calculate = func(_self, source, context):	
			#if context.has('keyPress'):
				#var event:InputEventKey = context.inputEvent
				#if event is InputEventKey and event.is_released() and event.get_keycode() == KEY_B:
					#print("hi :D")
	#})
