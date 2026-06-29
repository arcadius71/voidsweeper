# Referred in other scripts as GI

extends Node

var Enemies: Dictionary = {
	"Great White Shark": {
		"Weight": 1,
		"Rarity": "Common",
		"Path": "res://Source/Enemies/ENEMY_GreatWhite.tscn", # use a .tscn file plz
		"Scene": null
	},
}

var Biomes: Dictionary = { # Unimplemented
	"Surface": {
		"Weight": 0,
		"Rarity": "",
		"Path": "",
		"Scene": null
	},
}

#func _ready() -> void:
	#for enemy_name in Enemies.keys():
		#var path = Enemies[enemy_name]["Path"]
		#Enemies[enemy_name]["Scene"] = load(path)


# Enemy Utility Functions

func register_enemy(enemyName: String, weight: int, rarity: String, path: String) -> void:
	if not Enemies.has(enemyName):
		Enemies[enemyName] = {
			"Weight": weight,
			"Rarity": rarity,
			"Path": path,
			"Scene": load(path)
		}

func get_enemy_scene(enemyName: String) -> Resource:
	if Enemies.has(enemyName):
		return Enemies[enemyName]["Scene"]
	push_error("Enemy not found: " + enemyName)
	return null

func spawn_enemy(enemyName: String, parent: Node, pos: Vector2 = Vector2.ZERO) -> Node:
	var scene: Resource = get_enemy_scene(enemyName)
	if scene == null:
		return null

	var instance: Node
	if scene is PackedScene:
		instance = scene.instantiate()
	else:
		instance = scene.new() # incase scene isn't the right thingy ma bob
		
	parent.add_child(instance)
	if instance is Node2D or instance is Node3D:
		instance.global_position = pos
	return instance


# Biome Utility Functions

func register_biome(biomeName: String, weight: int, rarity: String, path: String) -> void:
	if not Enemies.has(biomeName):
		Enemies[biomeName] = {
			"Weight": weight,
			"Rarity": rarity,
			"Path": path,
			"Scene": load(path)
		}
