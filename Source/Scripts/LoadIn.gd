extends Polygon2D

var flavours = [
	"What's updog",
	"Papyrus is superior",
	"Comic Sans is superior",
	"Coded by Bitter",
	"Play deluxe horse attack",
	"the great fauTASTIC",
	"ROUXLS KAARD IS THE GOAT",
	"Amazing Pomni World is the greatest",
]

func _ready():
	$frame/warn.visible = false
	$frame/warn.modulate.a = 0
	$frame/title.visible = false
	$frame/flavour.visible = false
	await get_tree().create_timer(.3).timeout
	$frame/title.visible = true
	$frame/flavour.text = flavours[randi_range(0, len(flavours)-1)] 
	await get_tree().create_timer(.75).timeout
	$frame/flavour.visible = true
	await get_tree().create_timer(3).timeout
	var tweenin := create_tween()
	tweenin.tween_property($frame/warn, "modulate:a", .5, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	$frame/warn.visible = true

func _on_button_pressed() -> void:
	var theme_player:AudioStreamPlayer = get_node_or_null("/root/menu/Theme")
	if theme_player:
		theme_player.play()
		theme_player.seek(1.5)

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await get_tree().create_timer(.4).timeout
	queue_free()
