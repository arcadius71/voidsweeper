extends Node
# script js kinda there, sets the GAME.ENEMIES table up

func registerEnemy(id:String, Path:String, requirements:Dictionary, postWin = null):
	GAME.ImplementObject({
		id = id,
		
		scene = load("res://Source/Scenes/obj/Enemies/" + Path + ".tscn"), 
		icon = load("res://Assets/Images/obj/Enemies/" + Path + ".png"), # could move to GameAssets
		objType = "enemy",
		
		req = requirements, 
		postWin = postWin
	})
	
# Enemy registry
func _init():
	registerEnemy("shark", "GreatWhite", {
		maxGAMERound	=20,
	})
	registerEnemy("sharkier shark", "GreatWhite", {
		minGAMERound	=15,
		unlocked	=true,
	})
	
	# Bosses
	registerEnemy("sharkiest shark", "GreatWhite", {
		minGAMERound	=10,
		unlocked	=true,
		boss		=true,
	})
	
	# the bigger bosses
	registerEnemy("shark god", "GreatWhite", {
		GAMERound	=30,
		unlocked	=true,
		boss		=true,
		priority	=true,
	})
	registerEnemy("Cthulu", "GreatWhite", {
		GAMERound	=60,
		unlocked	=true,
		boss		=true,
		priority	=true,
	}, {
		#Achievements = [""] # eventually!! this will allow unlocking future extra bossees like tboi :3
	})
