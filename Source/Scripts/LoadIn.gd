extends Polygon2D

var flavours = [
	"What's updog",
	"Papyrus is superior",
	"Comic Sans is superior",
	"Coded by Bitter",
	"Play deluxe horse attack",
	"the great fauTASTIC",
	"ROUXLS KAARD IS THE GOAT",
	"the Amazing Pomni World is the greatest",
	"Claude.. Kill this man",
	"You can exit the game now...",
	"idk i just got here",
	"But what if the horse's attack was... Definitive",
	"But what if the Sweeper was... Void",
	"But what if the Bitter... Does",
]

@onready var menu:Node2D = get_node_or_null("/root/menu")
@onready var theme_player:AudioStreamPlayer = get_node_or_null("/root/menu/Theme")

func _ready():
	if theme_player:
		theme_player.stop()
	$frame1.visible = false
	$frame2.visible = false
	
	await get_tree().create_timer(.3).timeout
	$frame1.visible = true
	
	await get_tree().create_timer(2).timeout
	$frame2/text.text = flavours[randi_range(0, len(flavours)-1)] 
	$frame1.visible = false
	$frame2.visible = true
	
	await get_tree().create_timer(2).timeout
	if theme_player:
		theme_player.play()
		theme_player.seek(1.5)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await get_tree().create_timer(.4).timeout
	
	queue_free()

#func _on_button_pressed() -> void:
	#var theme_player:AudioStreamPlayer = get_node_or_null("/root/menu/Theme")
	#if theme_player:
		#theme_player.play()
		#theme_player.seek(1.5)
#
	#var tween := create_tween()
	#tween.tween_property(self, "modulate:a", 0, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	#await get_tree().create_timer(.4).timeout
	#queue_free()
