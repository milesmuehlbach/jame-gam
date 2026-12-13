extends Node2D

const TILE = preload("res://scenes/tilegame/tile.tscn")

const SIZE = 5;
const TILE_SIZE = 100
const TILE_SPACING = 6
const BOARD_SIZE = SIZE * TILE_SIZE + (SIZE - 1) * TILE_SPACING
const BOARD_MARGIN = 24.0
const WIN_LABEL_GAP = 16.0

var board: Array[Array] = []
var tiles: Dictionary = {}
var empty_cell: Vector2i

var game_won = false

@onready var win_text: Label = $Label

@onready var tilecontainer: Node2D = $tilecontainer

# board spacing yayy
func layout_board() -> void:
	var viewport_rect := get_viewport_rect()
	var label_size := win_text.get_combined_minimum_size()
	var layout_size := Vector2(
		maxf(BOARD_SIZE, label_size.x),
		BOARD_SIZE + 2.0 * (WIN_LABEL_GAP + label_size.y)
	)
	var available_size := (viewport_rect.size - Vector2.ONE * 2.0 * BOARD_MARGIN).max(Vector2.ONE)
	var layout_scale := minf(1.0, minf(available_size.x / layout_size.x, available_size.y / layout_size.y))
	var center := viewport_rect.get_center()

	tilecontainer.scale = Vector2.ONE * layout_scale
	tilecontainer.position = center - Vector2.ONE * ((BOARD_SIZE - TILE_SIZE) * layout_scale / 2.0)

	win_text.size = label_size
	win_text.scale = tilecontainer.scale
	win_text.position = center + Vector2(-label_size.x / 2.0, BOARD_SIZE / 2.0 + WIN_LABEL_GAP) * layout_scale

# utility function that converts grid location to godot format coordinates
func grid_to_world(cell: Vector2i):
	return Vector2i(cell) * (TILE_SIZE + TILE_SPACING)

# signal handler for tile being clicked
func _on_tile_clicked(number: int):
	move_tile(tiles[number].cell)

# function to instantiate a new tile on the board
func create_tile(number: int, cell: Vector2): 
	var tile = TILE.instantiate()
	tile.number = number
	tile.position = grid_to_world(cell)
	tile.cell = cell
	tile.clicked.connect(_on_tile_clicked)
	tilecontainer.add_child(tile)
	return tile
	
# check if a tile is able to move (i.e. directly bordering the empty space)
func can_move(cell: Vector2i) -> bool:
	if game_won:
		return false
	
	if cell.x < 0 or cell.x >= SIZE:
		return false
	
	if cell.y < 0 or cell.y >= SIZE:
		return false
	
	var difference: Vector2i = cell - empty_cell
	
	return (abs(difference.x) + abs(difference.y)) == 1

# check if puzzle is solved
func is_solved() -> bool:
	for y in range(SIZE):
		for x in range(SIZE):
			var expected = (y * SIZE + x + 1) % (SIZE * SIZE)
			
			if board[y][x] != expected:
				return false
			
	return true

# shuffle board from solved state using completely legal random moves to ensure puzzle is solvable	
func shuffle_board(moves: int = 200):
	var directions: Array[Variant] = [
		Vector2i.UP,
		Vector2i.DOWN,
		Vector2i.LEFT,
		Vector2i.RIGHT
	]
	
	var previous_cell: Vector2i = Vector2i(-1, -1)
	
	for i in range(moves):
		var candidates: Array[Vector2i] = []
		
		for direction in directions:
			var cell_candidate = empty_cell + direction
			
			if can_move(cell_candidate) && cell_candidate != previous_cell:
				candidates.append(cell_candidate)
				
		var cell = candidates.pick_random()
				
		board[empty_cell.y][empty_cell.x] = board[cell.y][cell.x]
		board[cell.y][cell.x] = 0
		
		previous_cell = empty_cell
		empty_cell = cell
	
# generate an 2d array containing a data-based representation of the puzzle
func generate_board():
	board.clear()
	
	for y in range(SIZE):
		var row: Array[int] = []
		
		for x in range(SIZE):
			var number = y * SIZE + x + 1
			
			if number == pow(SIZE,2):
				number = 0
				empty_cell = Vector2i(x,y)
				
			row.append(number)
		board.append(row)
		
	shuffle_board()

# generate tiles based on stored puzzle
func render_board():
	for y in range(SIZE):
		for x in range(SIZE):
			var number = board[y][x]
			if (number == 0):
				continue
			
			tiles[number] = create_tile(number, Vector2i(x,y))
			
# move a tile (only needs one argument because there's only one way that a certain tile is able to move)
func move_tile(cell: Vector2i):
	if not can_move(cell):
		return
	
	var number = board[cell.y][cell.x]
	board[empty_cell.y][empty_cell.x] = number
	board[cell.y][cell.x] = 0
	
	tiles[number].cell = empty_cell
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(
			tiles[number],
			"position",
			Vector2(grid_to_world(empty_cell)),
			.1
	)
		
	empty_cell = cell
	
	if is_solved():
		win_text.visible = true
		game_won = true
	
# handle keyboard inputs
func _input(event: InputEvent):
	if event.is_action_pressed("up"):
		move_tile(Vector2i(empty_cell.x, empty_cell.y + 1))
	if event.is_action_pressed("down"):
		move_tile(Vector2i(empty_cell.x, empty_cell.y - 1))
	if event.is_action_pressed("left"):
		move_tile(Vector2i(empty_cell.x + 1, empty_cell.y))
	if event.is_action_pressed("right"):
		move_tile(Vector2i(empty_cell.x - 1, empty_cell.y))

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	win_text.visible = false
	get_viewport().size_changed.connect(layout_board)
	layout_board()
	generate_board()
	render_board()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
