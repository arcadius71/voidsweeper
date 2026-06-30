extends Control

@onready var lifebox = $Health

func _return_MainMenu() -> void:
	get_tree().change_scene_to_file("res://Source/main_menu.tscn")

var count = -1
func _process(_dt):
	if GD.lives == count:
		return
	count = GD.lives

	for node in get_tree().get_nodes_in_group("life_box"):
		node.queue_free()

	for i in range(GD.lives):
		var clone = lifebox.get_node("place").duplicate()
		clone.visible = true
		clone.add_to_group("life_box")
		lifebox.add_child(clone)
