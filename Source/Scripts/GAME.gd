extends TileMapLayer
@warning_ignore_start("integer_division")

var curChapt := 0
var lastround := 0
var combo := 0
var gameOver := false
var loss := false

var boardCenter: Vector2
var cells = GD.currentCells
var surroundingCells: Array[int]
var offsetCoords: Vector2i
var minesPlaced = GD.minesPlaced
var basePosition := Vector2.ZERO

@onready var clickSound: AudioStreamPlayer2D = $ClickSound
@onready var flagSound: AudioStreamPlayer2D = $FlagSound
@onready var bombSound: AudioStreamPlayer2D = $BombSound
@onready var winSound: AudioStreamPlayer2D = $WinSound
@onready var flashRect: ColorRect = $"../../CanvasLayer/FlashRect"
@onready var flashRect2: ColorRect = $"../../CanvasLayer/FlashRect2"

@onready var UInode = $"../../UI"
@onready var depth_label: RichTextLabel = UInode.get_node("depth")
@onready var time_label: RichTextLabel = UInode.get_node("timer")
@onready var combo_label: RichTextLabel = UInode.get_node("Combo")

func _ready() -> void:
	if GD.gameRound > 0 and not cells.is_empty():
		curChapt = floori(GD.gameRound / 5)
		GD.CELL_ROWS = curChapt + 5
		GD.CELL_COLUMNS = curChapt + 5

		loadBoardFromSave()
	else:
		GD.MINE_COUNT = randi_range(1, 3)

		setUpBoard()
	repositionBoard()
		
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1, .5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.play()

func loadBoardFromSave() -> void:
	clear()

	minesPlaced = GD.minesPlaced

	var expectedSize := GD.CELL_ROWS * GD.CELL_COLUMNS
	while GD.revealedCells.size() < expectedSize:
		GD.revealedCells.append(false)
	while GD.flaggedCells.size() < expectedSize:
		GD.flaggedCells.append(false)

	for y in range(GD.CELL_COLUMNS):
		for x in range(GD.CELL_ROWS):
			var coord := Vector2i(x, y)
			var idx := getCellIndex(coord)

			if idx == -1 or idx >= cells.size():
				set_cell(coord, 0, Vector2i(0, 0))
				continue

			if GD.flaggedCells[idx]:
				set_cell(coord, 0, Vector2i(1, 0))
			elif GD.revealedCells[idx]:
				set_cell(coord, 0, atlasForValue(cells[idx]))
			else:
				set_cell(coord, 0, Vector2i(0, 0))

func atlasForValue(value: int) -> Vector2i:
	match value:
		-1:
			return Vector2i(3, 0)
		0:
			return Vector2i(2, 0)
		1:
			return Vector2i(0, 1)
		2:
			return Vector2i(1, 1)
		3:
			return Vector2i(2, 1)
		4:
			return Vector2i(3, 1)
		5:
			return Vector2i(0, 2)
		6:
			return Vector2i(1, 2)
		7:
			return Vector2i(2, 2)
		8:
			return Vector2i(3, 2)
		_:
			return Vector2i(0, 0)

func repositionBoard() -> void:
	var viewport_size := get_viewport_rect().size
	var board_width := GD.CELL_ROWS * 64.0
	var board_height := GD.CELL_COLUMNS * 64.0

	position.x = (viewport_size.x - board_width) / 2.0
	position.y = (viewport_size.y - board_height) / 2.0

	basePosition = position
	boardCenter = position + Vector2(board_width, board_height) / 2.
	depth_label.text = "Depth: " + str(GD.depth)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_SIZE_CHANGED:
		repositionBoard()

func shakeScreen() -> void:
	var tween := create_tween()

	for i in range(4):
		tween.tween_property(
			self,
			"position",
			basePosition + Vector2(randf_range(-2, 2), randf_range(-2, 2)),
			0.03
		)

	tween.tween_property(self, "position", basePosition, 0.03)

func deathShake() -> void:
	var tween := create_tween()

	tween.tween_property(self, "position", basePosition + Vector2(-18, 0), 0.05)
	tween.tween_property(self, "position", basePosition + Vector2(14, 0), 0.05)
	tween.tween_property(self, "position", basePosition + Vector2(-10, 0), 0.05)
	tween.tween_property(self, "position", basePosition + Vector2(8, 0), 0.05)
	tween.tween_property(self, "position", basePosition + Vector2(-5, 0), 0.05)
	tween.tween_property(self, "position", basePosition + Vector2(3, 0), 0.05)
	tween.tween_property(self, "position", basePosition, 0.05)

func flashScreen() -> void:
	flashRect.color = Color(1, 0, 0, 0.5)

	var tween := create_tween()
	tween.tween_property(flashRect, "color", Color(1, 0, 0, 0.0), 1.0)

func flashWin() -> void:
	flashRect2.color = Color(0, 1, 0, 0.5)

	var tween := create_tween()
	tween.tween_property(flashRect2, "color", Color(0, 1, 0, 0.0), 1.0)

func completeRestart():
	var start_depth = GD.depth

	GD.resetData()
 
	curChapt = 0
	GD.CELL_ROWS = 5
	GD.CELL_COLUMNS = 5
	GD.MINE_COUNT = randi_range(1,3)
 
	setUpBoard()
	repositionBoard()
	GD.saveData()
	
	var ret = createClone()
	var clone = ret[0]
	var pivot = ret[1]
	
	pivot.scale = Vector2(2,2)
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(clone, "modulate:a", 1, .5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(pivot, "scale", Vector2(1,1), .5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.play()
	gameOver = false
 
	var depth_tween := create_tween()
	depth_tween.tween_method(func(value: int):
		depth_label.text = "Depth: %d" % value
	, start_depth, 0, 1.3).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
	
	await get_tree().create_timer(.5).timeout
	pivot.queue_free()
	clone.queue_free()
	modulate.a = 1
	await get_tree().create_timer(.8).timeout
	depth_label.text = "Depth: 0"

func resetGame() -> void:
	var Round = GD.gameRound
	GD.MINE_COUNT = randi_range(clamp(Round / 3,1,999), clamp(Round / 1.6,2,999))
	
	var chapt = floori(Round/5)
	
	
	modulate.a = 1

	var depth_gain = randi_range(18, 22)
	var start_depth = GD.depth
	var end_depth = start_depth + depth_gain
	
	if chapt != curChapt and not GD.fromcontinue:
		curChapt = chapt
		end_depth = chapt * 200

	GD.depth = end_depth
	var depth_tween := create_tween()
	depth_tween.tween_method(func(value: int):
		depth_label.text = "Depth: %d" % value
	, start_depth, end_depth, 1.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

	GD.CELL_ROWS = floori(Round/5) + 5
	GD.CELL_COLUMNS = floori(Round/5) + 5
	setUpBoard()
	repositionBoard()
	GD.saveData()

	var ret = createClone()
	var clone = ret[0]
	var pivot = ret[1]
	
	modulate.a = 0
	scale = Vector2(4,4)
	pivot.scale = Vector2(0,0)
	clone.modulate.a = 0
	clone.scale = Vector2(4,4)
	clone.z_index = -3

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(clone, "modulate:a", 1, .8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(pivot, "scale", Vector2(1,1), .8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	
	await get_tree().create_timer(.8).timeout
	gameOver = false
	clone.queue_free()
	pivot.queue_free()
	modulate.a = 1
	await get_tree().create_timer(.5).timeout
	depth_label.text = "Depth: " + str(end_depth)

func setUpBoard() -> void:
	clear() # remove ALL previously-set tiles, even ones outside the new board size
	cells.clear()
	GD.revealedCells.clear()
	GD.flaggedCells.clear()

	minesPlaced = false
	GD.minesPlaced = false
	
	for y in range(GD.CELL_COLUMNS):
		for x in range(GD.CELL_ROWS):
			set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
			cells.append(-1)
			GD.revealedCells.append(false)
			GD.flaggedCells.append(false)

func setUpMines(avoid: Vector2i) -> void:
	cells.fill(-1)

	var avoidIndices: Array[int] = []
	for y in range(-1, 2):
		for x in range(-1, 2):
			var neighbor := avoid + Vector2i(x, y)
			var idx := getCellIndex(neighbor)
			if idx != -1:
				avoidIndices.append(idx)

	var placed := 0

	while placed < GD.MINE_COUNT:
		var i = randi() % cells.size()

		if not avoidIndices.has(i) and cells[i] == -1:
			cells[i] = 0
			placed += 1

	minesPlaced = true
	GD.minesPlaced = true

	setUpNumbers()

func setUpNumbers() -> void:
	for y in range(GD.CELL_COLUMNS):
		for x in range(GD.CELL_ROWS):

			var idx := getCellIndex(Vector2i(x, y))

			if cells[idx] != 0:

				var mineCount := 0

				for i in getSurroundingCells(Vector2i(x, y)):
					if i == 0:
						mineCount += 1

				if mineCount > 0:
					cells[idx] = mineCount

func _input(event: InputEvent) -> void:
	if gameOver:
		return

	var cellAtMouse := local_to_map(get_local_mouse_position())

	if event.is_action_pressed("reveal"):
		if isRevealed(cellAtMouse) and cells[getCellIndex(cellAtMouse)] == -1:
			return

		if isFlagged(cellAtMouse):
			return

		clickSound.pitch_scale = randf_range(0.9, 1.1)
		clickSound.seek(0.0)
		clickSound.play()

		shakeScreen()

		if minesPlaced and isRevealed(cellAtMouse):
			chordCell(cellAtMouse)
		else:

			if not minesPlaced:
				setUpMines(cellAtMouse)

			revealCell(cellAtMouse)

		GD.saveData()

	elif event.is_action_pressed("flag"):
		var flagIdx := getCellIndex(cellAtMouse)

		if flagIdx == -1 or cells[flagIdx] == -1:
			return

		flagSound.pitch_scale = randf_range(0.9, 1.1)
		flagSound.play()

		var atlas := get_cell_atlas_coords(cellAtMouse)

		if atlas == Vector2i(0, 0):
			set_cell(cellAtMouse, 0, Vector2i(1, 0))
			GD.flaggedCells[flagIdx] = true

		elif atlas == Vector2i(1, 0):
			set_cell(cellAtMouse, 0, Vector2i(0, 0))
			GD.flaggedCells[flagIdx] = false

		GD.saveData()

func isFlagged(cellCoords: Vector2i) -> bool:
	return get_cell_atlas_coords(cellCoords) == Vector2i(1, 0)

func isRevealed(cellCoords: Vector2i) -> bool:
	var atlas := get_cell_atlas_coords(cellCoords)

	return atlas != Vector2i(0, 0) and atlas != Vector2i(1, 0)

func chordCell(cellCoords: Vector2i) -> void:
	if gameOver:
		return

	var cellIndex := getCellIndex(cellCoords)

	if cellIndex == -1:
		return

	var cellValue = cells[cellIndex]

	if cellValue <= 0:
		return

	if not isRevealed(cellCoords):
		return

	var flagCount := 0

	for y in range(-1, 2):
		for x in range(-1, 2):

			if x == 0 and y == 0:
				continue

			var neighbor := cellCoords + Vector2i(x, y)

			if getCellIndex(neighbor) != -1 and isFlagged(neighbor):
				flagCount += 1

	if flagCount == cellValue:

		var revealed_any := false

		for y in range(-1, 2):
			for x in range(-1, 2):

				if x == 0 and y == 0:
					continue

				var neighbor := cellCoords + Vector2i(x, y)

				if (
					getCellIndex(neighbor) != -1
					and not isFlagged(neighbor)
					and not isRevealed(neighbor)
				):
					revealCell(neighbor, false)
					revealed_any = true

					if gameOver:
						return

		if revealed_any and not gameOver:
			checkWin()

func revealCell(cellCoords: Vector2i, shouldCheckWin := true) -> void:
	if gameOver:
		return

	var cellIndex := getCellIndex(cellCoords)

	if cellIndex == -1:
		return

	if isRevealed(cellCoords):
		return

	var queue: Array[Vector2i] = [cellCoords]

	while queue.size() > 0:

		if gameOver:
			return

		var current: Vector2i = queue.pop_front()

		var idx := getCellIndex(current)

		if idx == -1:
			continue

		if isRevealed(current) or isFlagged(current):
			continue

		var atlasCoords: Vector2i = atlasForValue(cells[idx])

		set_cell(current, 0, atlasCoords)
		GD.revealedCells[idx] = true

		if cells[idx] == 0 and not gameOver:
			if not gameOver:
				bombSound.pitch_scale = randf_range(0.9, 1.1)
				bombSound.play()
				GD.lives -= 1
			return

		if cells[idx] == -1:

			for y in range(-1, 2):
				for x in range(-1, 2):

					if x == 0 and y == 0:
						continue

					var neighbor := current + Vector2i(x, y)

					if (
						getCellIndex(neighbor) != -1
						and not isRevealed(neighbor)
						and not isFlagged(neighbor)
					):
						queue.append(neighbor)

	if shouldCheckWin and not gameOver:
		checkWin()

func createClone():
	var clone = self.duplicate(DUPLICATE_USE_INSTANTIATION)
	clone.name = "MinesweeperCLONE" + str(randi())
	clone.z_index = -2
	var pivot = Node2D.new()
	pivot.position = boardCenter
	get_parent().add_child(pivot)

	pivot.add_child(clone)
	clone.position = -Vector2(GD.CELL_ROWS, GD.CELL_COLUMNS) * 64.0 / 2.0

	return [clone, pivot]

func checkWin() -> void:
	if gameOver:
		return
	print(GD.CELL_COLUMNS, GD.CELL_ROWS)
	for y in range(GD.CELL_COLUMNS):
		for x in range(GD.CELL_ROWS):
			var coord := Vector2i(x, y)
			var idx := getCellIndex(coord)
			if cells[idx] != 0 and not isRevealed(coord):
				return

	gameOver = true 

	flashWin()

	winSound.pitch_scale = randf_range(0.9, 1.1)
	if Time.get_ticks_msec() - lastround < (3000 + 250 * GD.gameRound):
		combo += 1
		winSound.pitch_scale = 1.1 + combo * .05
		combo_label.text = str(combo) + "x"
		combo_label.modulate.a = 0
		combo_label.position.y = 550
		var tweenCombo := create_tween()
		tweenCombo.tween_property(combo_label, "modulate:a", 1, .6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tweenCombo.parallel()
		tweenCombo.tween_property(combo_label, "position:y", 450, .8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
		tweenCombo.tween_property(combo_label, "modulate:a", 0, .5)
	else:
		if combo > 2:
			combo_label.text = "Combo Lost"
			combo_label.modulate.a = 0
			combo_label.position.y = 450
			var tweenCombo := create_tween()
			tweenCombo.tween_property(combo_label, "modulate:a", 1, .6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			tweenCombo.tween_property(combo_label, "position:y", 550, 1.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			tweenCombo.parallel()
			tweenCombo.tween_property(combo_label, "modulate:a", 0, 1.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
		combo = 0
		
	lastround = Time.get_ticks_msec()
	winSound.play()

	GD.gameRound += 1
	
	var ret = createClone()
	var clone = ret[0]
	var pivot = ret[1]
	
	modulate.a = 0
	scale = Vector2(0,0)
	
	clone.modulate.a = 1
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(clone, "modulate:a", 0, .5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(pivot, "scale", Vector2(12,12), .7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.play()
	
	await get_tree().create_timer(.5).timeout
	resetGame()
	await get_tree().create_timer(.8).timeout
	clone.queue_free()
	pivot.queue_free()

func getCellIndex(cellCoords: Vector2i) -> int:
	if cellCoords.x >= 0 and cellCoords.y >= 0:
		if cellCoords.x < GD.CELL_ROWS and cellCoords.y < GD.CELL_COLUMNS:
			return cellCoords.y * GD.CELL_ROWS + cellCoords.x

	return -1

func getSurroundingCells(cellCoords: Vector2i) -> Array[int]:
	surroundingCells = []

	for y in range(-1, 2):
		for x in range(-1, 2):

			offsetCoords = cellCoords + Vector2i(x, y)

			if getCellIndex(offsetCoords) > -1:
				surroundingCells.append(cells[getCellIndex(offsetCoords)])
			else:
				surroundingCells.append(-1)

	return surroundingCells


func _on_timer_timeout() -> void:
	GD.gameTime += 1
	var time = GD.gameTime
	time_label.text = "%01d:%02d" % [int(time / 60.0) % 60, int(time) % 60]
	if Time.get_ticks_msec() - lastround >= (3000 + 250 * GD.gameRound) and combo > 1:
		combo_label.text = "Combo Lost"
		var tweenCombo := create_tween()
		combo_label.modulate.a = 0
		combo_label.position.y = 450
		tweenCombo.tween_property(combo_label, "modulate:a", 1, .6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tweenCombo.tween_property(combo_label, "position:y", 550, 1.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tweenCombo.parallel()
		tweenCombo.tween_property(combo_label, "modulate:a", 0, 1.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
		combo = 0

func _process(_dt: float) -> void:
	if GD.lives <= 0 and not gameOver:
		GD.lives = 0
		gameOver = true
		GD.gameRound = 0

		flashScreen()
		deathShake()
		
		combo = 0
		for y in range(GD.CELL_COLUMNS):
			for x in range(GD.CELL_ROWS):

				var coord := Vector2i(x, y)
				var idx := getCellIndex(coord)

				if cells[idx] == 0 and not isFlagged(coord):
					set_cell(coord, 0, Vector2i(2, 0))

				elif cells[idx] != 0 and isFlagged(coord):
					set_cell(coord, 0, Vector2i(0, 3))

		var ret = createClone()
		var clone = ret[0]
		var pivot = ret[1]

		modulate.a = 0
		clone.modulate.a = 1
		
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(clone, "modulate:a", 0, .8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(pivot, "scale", Vector2(0,0), .8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.play()
		
		await get_tree().create_timer(.6).timeout
		completeRestart()
		await get_tree().create_timer(.2).timeout
		clone.queue_free()
		pivot.queue_free()
	
	
	
	
