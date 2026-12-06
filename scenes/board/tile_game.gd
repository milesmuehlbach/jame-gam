extends Node2D

const TILE = preload("res://scenes/board/tile.tscn")

const SIZE = 6;
const TILE_SIZE = 100
const TILE_SPACING = 4

var board: Array[Array] = []
var tiles: Dictionary = {}
var empty_cell: Vector2i

@onready var tilecontainer: Node2D = $tilecontainer

func grid_to_world(cell: Vector2i):
	return Vector2i(cell) * (TILE_SIZE + TILE_SPACING)

func _on_tile_clicked(number: int):
	move_tile(tiles[number].cell)

func create_tile(number: int, cell: Vector2): 
	var tile = TILE.instantiate()
	tile.number = number
	tile.position = grid_to_world(cell)
	tile.cell = cell
	tile.clicked.connect(_on_tile_clicked)
	tilecontainer.add_child(tile)
	return tile
	
func can_move(cell: Vector2i):
	if cell.x < 0 or cell.x >= SIZE:
		return false
	
	if cell.y < 0 or cell.y >= SIZE:
		return false
	
	var difference = cell-empty_cell
	
	return (abs(difference.x) + abs(difference.y)) == 1

func is_solved():
	for y in range(SIZE):
		for x in range(SIZE):
			var expected = (y * SIZE + x + 1) % (SIZE * SIZE)
			
			if board[y][x] != expected:
				return false
			
	return true
	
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

func render_board():
	for y in range(SIZE):
		for x in range(SIZE):
			var number = board[y][x]
			if (number == 0):
				continue
			
			tiles[number] = create_tile(number, Vector2i(x,y))
			
func move_tile(cell: Vector2i):
	if not can_move(cell):
		return
	
	var number = board[cell.y][cell.x]
	board[empty_cell.y][empty_cell.x] = number
	board[cell.y][cell.x] = 0
	
	tiles[number].cell = empty_cell
	tiles[number].position = grid_to_world(empty_cell)
	
	empty_cell = cell
	
	if is_solved():
		pass
	
func _input(event: InputEvent):
	if event.is_action_pressed("up"):
		move_tile(Vector2i(empty_cell.x, empty_cell.y - 1))
	if event.is_action_pressed("down"):

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate_board()
	render_board()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
