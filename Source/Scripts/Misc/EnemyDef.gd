extends Node
# script js kinda there, sets the GAME.ENEMIES table up

func registerEnemy(id:String, definition = {}):	# def = { req={forced,min,max,achievements{}, gameinfo{},} boss=func or bool}
	definition["id"] = id
	definition["scene"] = load("res://Source/Scenes/obj/Enemies/" + id + ".tscn")
	definition["icon"] = load("res://Assets/Images/obj/Enemies/" + id + ".png") # could move to GameAssets
	definition["objType"] = "enemy"
	
	GAME.ImplementObject(definition)
	
# Enemy registry
func _init():
	registerEnemy("torp", {
		req = {
			max = 20,
		}
	})
	
	#registerEnemy("Cthulu", {
		#req = {
			#forced = 150,
		#},
		#boss = true
	#})
