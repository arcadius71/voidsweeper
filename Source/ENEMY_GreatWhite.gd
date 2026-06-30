extends StaticBody2D

@onready var shork = $Sprite
@onready var anim = $Anim
@onready var hitbox = $hitbox
@onready var warn = $warn
@onready var circle = $Circle

var movement := "idle"
var idlepoint := position
var idlenode: Node2D = null
var idlereset := false

func _ready():
	var screen_size := get_viewport_rect().size
	idlepoint = Vector2(randi_range(80,screen_size.x - 80),randi_range(40,screen_size.y - 40))
	
	if idlenode:
		idlenode.queue_free()
	idlenode = Node2D.new()

func _process(dt: float) -> void:
	circle.rotation += 0.4 * dt
	if movement == "idle":
		if position.distance_to(get_global_mouse_position()) < 283:
			movement = "dashing"
			var tween := create_tween()
			tween.set_parallel(true)
			tween.tween_property(warn,"position:y", -100, .5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
			tween.tween_property(warn,"modulate:a", 1, .5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
			
			#Duct tape solution to a problem probably already fixed
			var node = Node2D.new()
			node.global_position = global_position
			node.look_at(get_global_mouse_position())
			shork.rotation = rotation
			
			tween.tween_property(circle, "rotation", circle.rotation + 3.6, .9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			tween.tween_property(shork, "rotation", node.rotation, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			tween.play()
			
			var mouse_pos = get_global_mouse_position()
			
			await get_tree().create_timer(.5).timeout
			node.queue_free()
			
			
			# Dash stuyfffff
			var dash_dir := (mouse_pos - position).normalized()
			var dash_distance := position.distance_to(mouse_pos) * 3
			var dash_target := position + dash_dir * dash_distance
			var screen_size := get_viewport_rect().size
			dash_target = dash_target.clamp(Vector2(80, 40), screen_size - Vector2(80, 40))
			
			var dash_tween := create_tween()
			dash_tween.tween_property(self, "position", dash_target, .7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			
			
			var fade_tween := create_tween()
			fade_tween.tween_property(warn,"modulate:a", 0, .7).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
			fade_tween.tween_property(warn,"position:y", 0, 0)
			
			await get_tree().create_timer(.7).timeout
			movement = "tired"
			var resetTween = create_tween()
			resetTween.tween_property(shork, "rotation", 0, .8).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
			print("tired")
			await get_tree().create_timer(1.2).timeout
			movement = "idle"
			print("return")
		else:
			if position.distance_to(idlepoint) < 85:
				var screen_size := get_viewport_rect().size
				idlepoint = Vector2(randi_range(80,screen_size.x - 80),randi_range(40,screen_size.y - 40))
				
				if idlenode:
					idlenode.queue_free()
				idlenode = Node2D.new()
				# anim stuff here
			idlereset = false
			idlenode.position = position
			idlenode.look_at(idlepoint)
			position = position.lerp(idlepoint, .002)
			shork.rotation = lerp_angle(shork.rotation, idlenode.rotation, .03)
	if movement == "dashing":
		if not idlereset:
			#$Dash.play()
			var screen_size := get_viewport_rect().size
			idlepoint = Vector2(randi_range(80,screen_size.x - 80),randi_range(40,screen_size.y - 40))
			idlereset = true
		pass # anim stuff
	if movement == "tired":
		pass # anim stuff


func _on_mouse_entered() -> void:
	GD.lives -= 1
