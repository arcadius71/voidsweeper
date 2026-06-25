extends TileMapLayer

const CELL_ROWS := 5
const CELL_COLUMNS := 5
var MINE_COUNT := 3

var cells: Array[int]
var surroundingCells: Array[int]
var offsetCoords: Vector2i
var minesPlaced := false
var gameOver := false
var basePosition := Vector2.ZERO

@onready var clickSound: AudioStreamPlayer2D = $ClickSound
@onready var flagSound: AudioStreamPlayer2D = $FlagSound
@onready var bombSound: AudioStreamPlayer2D = $BombSound
@onready var winSound: AudioStreamPlayer2D = $WinSound
@onready var flashRect: ColorRect = $"../CanvasLayer/FlashRect"
@onready var flashRect2: ColorRect = $"../CanvasLayer/FlashRect2"

func _ready() -> void:
	MINE_COUNT = randi_range(1, 3)
	setUpBoard()
	repositionBoard()

func repositionBoard() -> void:
	var viewport_size := get_viewport_rect().size
	var board_width := CELL_ROWS * 64.0
	var board_height := CELL_COLUMNS * 64.0

	position.x = (viewport_size.x - board_width) / 2.0
	position.y = (viewport_size.y - board_height) / 2.0

	basePosition = position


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


func resetGame() -> void:
	MINE_COUNT = randi_range(1, 3)

	setUpBoard()
	repositionBoard()

func setUpBoard() -> void:
	cells.clear()

	minesPlaced = false
	gameOver = false

	for y in range(CELL_COLUMNS):
		for x in range(CELL_ROWS):
			set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
			cells.append(-1)


func setUpMines(avoid: Vector2i) -> void:
	cells.fill(-1)

	var avoidIndex := getCellIndex(avoid)
	var placed := 0

	while placed < MINE_COUNT:
		var i := randi() % cells.size()

		if i != avoidIndex and cells[i] == -1:
			cells[i] = 0
			placed += 1

	minesPlaced = true

	setUpNumbers()


func setUpNumbers() -> void:
	for y in range(CELL_COLUMNS):
		for x in range(CELL_ROWS):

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

		if getCellIndex(cellAtMouse) == -1:
			return

		if isFlagged(cellAtMouse):
			return

		clickSound.pitch_scale = randf_range(0.9, 1.1)
		clickSound.play()

		shakeScreen()

		if minesPlaced and isRevealed(cellAtMouse):
			chordCell(cellAtMouse)
		else:

			if not minesPlaced:
				setUpMines(cellAtMouse)

			revealCell(cellAtMouse)

	elif event.is_action_pressed("flag"):

		if getCellIndex(cellAtMouse) == -1:
			return

		flagSound.pitch_scale = randf_range(0.9, 1.1)
		flagSound.play()

		var atlas := get_cell_atlas_coords(cellAtMouse)

		if atlas == Vector2i(0, 0):
			set_cell(cellAtMouse, 0, Vector2i(1, 0))

		elif atlas == Vector2i(1, 0):
			set_cell(cellAtMouse, 0, Vector2i(0, 0))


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

	var cellValue := cells[cellIndex]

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

		var atlasCoords: Vector2i

		match cells[idx]:
			-1:
				atlasCoords = Vector2i(3, 0)
			0:
				atlasCoords = Vector2i(2, 0)
			1:
				atlasCoords = Vector2i(0, 1)
			2:
				atlasCoords = Vector2i(1, 1)
			3:
				atlasCoords = Vector2i(2, 1)
			4:
				atlasCoords = Vector2i(3, 1)
			5:
				atlasCoords = Vector2i(0, 2)
			6:
				atlasCoords = Vector2i(1, 2)
			7:
				atlasCoords = Vector2i(2, 2)
			8:
				atlasCoords = Vector2i(3, 2)

		set_cell(current, 0, atlasCoords)

		if cells[idx] == 0:
			triggerGameOver(current)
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


func triggerGameOver(_hitMine: Vector2i) -> void:
	if gameOver:
		return

	gameOver = true

	bombSound.pitch_scale = randf_range(0.9, 1.1)
	bombSound.play()

	flashScreen()
	deathShake()

	for y in range(CELL_COLUMNS):
		for x in range(CELL_ROWS):

			var coord := Vector2i(x, y)
			var idx := getCellIndex(coord)

			if cells[idx] == 0 and not isFlagged(coord):
				set_cell(coord, 0, Vector2i(2, 0))

			elif cells[idx] != 0 and isFlagged(coord):
				set_cell(coord, 0, Vector2i(0, 3))

	await get_tree().create_timer(1.0).timeout

	resetGame()


func checkWin() -> void:
	if gameOver:
		return

	for y in range(CELL_COLUMNS):
		for x in range(CELL_ROWS):
			var coord := Vector2i(x, y)
			var idx := getCellIndex(coord)
			if cells[idx] != 0 and not isRevealed(coord):
				return

	gameOver = true 

	flashWin()

	winSound.pitch_scale = randf_range(0.9, 1.1)
	winSound.play()

	GameData.win_streak += 1

	print("checkWin called, streak is now: ", GameData.win_streak)

func getCellIndex(cellCoords: Vector2i) -> int:
	if cellCoords.x >= 0 and cellCoords.y >= 0:
		if cellCoords.x < CELL_ROWS and cellCoords.y < CELL_COLUMNS:
			return cellCoords.y * CELL_ROWS + cellCoords.x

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
