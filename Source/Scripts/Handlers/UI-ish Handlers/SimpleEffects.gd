extends Control

@onready var imageTemplate = get_node("image")
@onready var labelTemplate = get_node("label")

func trySet(item:Sprite2D, prop, desired):		# two lines into 1, plus its not if if if
	if prop and desired and prop in item:
		item[prop] = desired

var effectTypes = {
	"float": func(info): # req pos dir duration and img. can have hframes, vframes, and frame
		var text = info.get("text")
		
		var asset = imageTemplate.duplicate() if not text else labelTemplate.duplicate()
		add_child(asset)
		asset.visible = true
		asset.position = info.pos
		
		if text:
			asset.text = str(text)
		else:
			asset.texture = info.image
			trySet(asset, "hframes", info.hframes)
			trySet(asset, "vframes", info.vframes)
			trySet(asset, "frame", info.frame)
		
		var Trans = create_tween()
		
		info.duration *= GAME.INFO.Modifiers.timeScale
		
		Trans.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		Trans.tween_property(asset, "position", info.pos + info.dir, info.duration)
		Trans.parallel().tween_property(asset, "modulate:a", 0, info.duration)
		Trans.tween_callback(func(): asset.queue_free())
}


func _process(_delta: float) -> void:
	for event in GAME.Events:
		if event.effect and effectTypes.has(event.type):
			effectTypes[event.type].call(event)
			GAME.Events.erase(event)
