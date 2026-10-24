extends Node

var WindowSettings = {
	'size': {
		'x': 960,
		'y': 540
	}
}

# Funny balatro reference
var C = {
	BLACK = Color("222034"),
	DEEP_BLACK = Color("1C1A2E"),
	BLUE = Color("5957FF"),
	GREEN = Color("3D8D3C"),
	RED = Color("FF4242"),
	
	ARCANGLE = Color("81FFAD")
}

enum states {
	game,
	intermission,
	end,
}

var INFO = {
	State = states.game,
	Round = 1,
	justDied = false,
	BoardSize = [0,0],
	BombCount = 0,
	MaxLives = 3,
	Lives = 3,
}

func HardReset():
	INFO = {
		State = states.game,
		Round = 1,
		justDied = false,
		BoardSize = [0,0],
		BombCount = 0,
		Lives = 3,
	}

func Reset():
	var Round = INFO.Round
	
	INFO.BoardSize = [
		randi_range(floor(5 + Round * .16), floor(5 + Round * .22)),
		randi_range(floor(5 + Round * .16), floor(5 + Round * .22)),
	]
	INFO.BombCount = randi_range(2 + Round * .35, 4 + Round * .35)
