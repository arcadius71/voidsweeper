# Referred in other scripts as GI

extends Node


var Items: Dictionary = {
	"Radar": {
		"Weight": 1,
		"Conditions": {
			"Depth": 0,
		},
		"Effects": func():
			return {
				mineMult = 1,
			}, # Comma is for the func not the return
		"Rarity": "Common",
		"Path": "res://Source/Enemies/ENEMY_GreatWhite.tscn", # use a .tscn file plz
		"Scene": null
	},
}

var Baits: Dictionary = {
	"Shark Bait": {
		"Weight": 1,
		"Conditions": {
			"Depth": 0,
		},
		"Rarity": "Common",
		"Desc": "mineMult + .2, -1 Size",
		"Effects": func():
			return {
				mineMult = .2,
				sizex = 1,
				sizey = 1,
			}, # Comma is for the func not the return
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

var Enemies: Dictionary = {
	"Great White Shark": {
		"Weight": 1,
		"Conditions": {
			"Depth": 0,
		},
		"IconSize" : {"x"=1, "y"=2},
		"Rarity": "Common",
		"Path": "res://Source/Enemies/GreatWhite.tscn", # use a .tscn file plz
		"Scene": null
	},
}

const MODIFIER_CONFIG := {
	"mineAdd":  { "default": 0, "op": "add"  }, # op = operator
	"mineMult": { "default": 1, "op": "mult" },
	"cashAdd":  { "default": 0, "op": "add"  },
	"cashMult": { "default": 1, "op": "mult" },
	"sizex":    { "default": 1, "op": "mult" },
	"sizey":    { "default": 1, "op": "mult" },
}


func _ready() -> void:
	for enemy_name in Enemies.keys():
		var path = Enemies[enemy_name]["Path"]
		Enemies[enemy_name]["Scene"] = load(path)
		Enemies[enemy_name]["Scene"].instantiate()

# Game Functions
func Calc() -> Dictionary:
	var result := {}

	# seed with known defaults
	for key in MODIFIER_CONFIG.keys():
		result[key] = MODIFIER_CONFIG[key]["default"]

	for bait_name in GD.owned_baits:
		if not Baits.has(bait_name):
			continue
		var source: Dictionary = Baits[bait_name]
		if source.has("Effects") and source["Effects"] is Callable:
			var effects = source["Effects"].call()
			if effects == null:
				continue
			for key in effects.keys():
				_apply(result, key, effects[key])
	return result

func wait(t):
	return get_tree().create_timer(t).timeout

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

# Function Functions
func _infer_op(key: String) -> String:
	if MODIFIER_CONFIG.has(key):
		return MODIFIER_CONFIG[key]["op"]
	if key.ends_with("Mult") or key.begins_with("size"):
		return "mult"
	return "add"

func _apply(result: Dictionary, key: String, value) -> void:
	if not result.has(key):
		result[key] = 1 if _infer_op(key) == "mult" else 0

	match _infer_op(key):
		"mult":
			result[key] *= value
		_:
			result[key] += value
			
