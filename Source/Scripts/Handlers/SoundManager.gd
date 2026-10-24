extends Node

func PlaySound(sfxname):
	var node = get_node(sfxname)
	if node:
		node.play()

func StopSounds():
	for sound in get_children():
		if typeof(sound) == TYPE_OBJECT:
			sound.stop()
