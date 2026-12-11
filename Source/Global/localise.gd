extends Node

var localisation = {
	en_us = {
		item = {
			wirecutter = {
				title = "Wire Cutter",
				text = ["30% to defuse opened bombs"],
			},
			solidpole = {
				title = "Solid Pole",
				text = ["destroys self after flag", "is placed on a safe tile"],
			},
			cthuEye = {
				title = "Severed Eye Of Cthulhu",
				text = ["Press 'R' to reveal surrounding", "bomb count of hovered tile"],
			},
			lostleg = {
				title = "Lost Leg",
				text = ["Automaticaly flags near","isolated '1' tiles"],
			},
			celery = {
				title = "Lilium celeritatis",
				text = ["Descend an extra round", "per board finished", "Time moves 1.15x faster"],
			},
			exptreat = { # short bonus and something that seems good but is bad
				title = "Experimental Treatment",
				text = ["Resets lives back to max!", "Time moves 1.33x faster", "TIMESCALE IS USELESS ATM"],
			},
			metdet = {
				title = "Metal Detector",
				text = ["Upon opening a tile 25%", "percent chance to reveal", "neighbouring bomb tiles"],
			},
			# will become bait when made
			decrypt = {
				title = "Decryption Bait",
				text = ["25% increase in board size", "50% increase in bomb count"],
			},
		},
		enemy = {
			torp = {
				title = "Torpedo",
				text = ["Falls down from the right", "and dashes to the right"],
			},
			
		# Bosses
			godshark = {		# text for bosses will b used in a future bestiary ^w^
				title = "God Shark",
				text = ["Dashes towards the cursor", "when cursor nears"],
			},
			
		# Landmark Bosses
			cthu = {		# upon killing cthulhu cutscene plays i think
				title = "Cthulhu",
				text = ["Your worst nightmare"],
			},
		},
		
		label = {},
		misc = {},
	}
}

# gotta use get_ to not replace built in get()
func get_(cat, key, subkey = null):
	var langtable = localisation.get(GAME.lang)
	if not langtable: return "N/A"
	var category = langtable.get(cat)
	if not category: return "N/A"
	
	var ret = category.get(key)
	if not ret: return "N/A"
	ret = category.get(key).get(subkey) if subkey else ret
	
	if ret is Array:
		var retStr = ""
		for string in ret:
			retStr += string + "
			"
		return retStr
	elif ret is String:
		return ret

	return "N/A"
