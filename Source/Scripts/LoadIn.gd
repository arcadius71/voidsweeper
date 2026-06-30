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
@onready var theme:AudioStreamPlayer = get_node_or_null("/root/menu/Theme")
@onready var waves:AudioStreamPlayer = get_node_or_null("/root/menu/Waves")

func _ready():
	if g_settings.intro:
		if theme:
			theme.stop()
		$frame1.visible = false
		$frame2.visible = false
		if waves:
			waves.volume_db = -80
			var waveTween := create_tween()
			waveTween.tween_property(waves, "volume_db", -20, 2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		
		await get_tree().create_timer(.3).timeout
		$frame1.visible = true
		
		await get_tree().create_timer(2).timeout
		$frame2/text.text = flavours[randi_range(0, len(flavours)-1)] 
		$frame1.visible = false
		$frame2.visible = true
		
		await get_tree().create_timer(2).timeout
		if theme:
			theme.play()
			theme.seek(1.5)
		var tween := create_tween()
		tween.tween_property(self, "modulate:a", 0, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		await get_tree().create_timer(.4).timeout
		
		queue_free()
	else:
		var tween := create_tween()
		tween.set_parallel(true)
		if waves:
			waves.volume_db = -80
			tween.tween_property(waves, "volume_db", -20, 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		if theme:
			theme.volume_db = -80
			tween.tween_property(theme, "volume_db", 0, 2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		visible = false
		
		await tween.finished
		queue_free()

#func _on_button_pressed() -> void:
	#var theme:AudioStreamPlayer = get_node_or_null("/root/menu/Theme")
	#if theme:
		#theme.play()
		#theme.seek(1.5)
#
	#var tween := create_tween()
	#tween.tween_property(self, "modulate:a", 0, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	#await get_tree().create_timer(.4).timeout
	#queue_free()
