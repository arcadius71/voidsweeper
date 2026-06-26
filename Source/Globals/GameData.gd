extends Node

var win_streak := 0 # rounds but whatever
var depth := 0
var currentCells := []
var enemies := [] # maybe needs array??? maybe table??? idfk
var Biome := "Base"
var pastBiomes = ["Base"]
var gameTime := 0


func resetData():
	win_streak = 0 # rounds but whatever
	depth = 0
	currentCells = []
	enemies = [] # maybe needs array??? maybe table??? idfk
	Biome = "Base"
	pastBiomes = ["Base"]
	gameTime = 0
