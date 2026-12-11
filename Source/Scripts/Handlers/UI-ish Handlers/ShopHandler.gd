extends Control

@onready var ms:TileMapLayer = get_node("/root/Main/Minesweeper")
@onready var template = load("res://Source/Scenes/UI/Template/ShopObject.tscn")
signal finish_part

var SoldObjs = {
	#key = {chance = true (or float) }
	# total is how many items are gone through, choices is how many appear at once
	"item" : {chance = true, total = 12, choices = 3}, 
	"enemy" : {chance = true, total = 1, choices = 2},
}
var SellList = {	# probably better
	#soldObj key = [
		#{type,num} num is random number
	#]
}

func _ready() -> void:
	for soldType in SoldObjs:
		SellList.set(soldType, [])
		for idx in 300:
				SellList.get(soldType).append({type = soldType, id = randi_range(0, GAME.OBJECTS.get(soldType).size()-1) })
	print(SellList)

func setupShop():
	ms.self_modulate = Color(0.3, 0.3, 0.3, 1.0)
	
	for uie:Control in get_node("Buttons").get_children(): 	# Refresh
		uie.queue_free()
	for objType in SellList: # really could be SoldObjs or SellList
		
		await finish_part
		
	visible = false
	GAME.INFO.state = GAME.states.game
	ms.self_modulate = Color(1,1,1,1)


func _skip() -> void:
	finish_part.emit()

func _reroll() -> void:
	pass
