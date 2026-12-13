extends Node2D

signal player_tile_changed(tile: BaseTile)

@export var level: LevelData
@export var player: GamePlayer

@onready var game_container: Node2D = $game_container

const TILE_SIZE = 288

const Gap = preload("res://scenes/game_core/gap.gd")
const GAP_LAYER := 1 << 2
var gap := Gap.new()
var empty_cell: Vector2i
var is_tile_moving := false

func cell_to_tile_index(vec: Vector2i) -> int:
	return vec.y * level.width + vec.x

func can_move(tile: BaseTile) -> bool:
	if tile.cell.x < 0 or tile.cell.x >= level.width:
		return false

	if tile.cell.y < 0 or tile.cell.y >= level.height:
		return false

	if !tile.movable:
		return false

	var difference: Vector2i = tile.cell - empty_cell

	return (abs(difference.x) + abs(difference.y)) == 1


func load_level() -> void:
	for y in range(level.height):
		for x in range(level.width):
			var data = level.tiles[cell_to_tile_index(Vector2i(x,y))]

			if data == null:
				empty_cell = Vector2i(x,y)
				continue

			var tile = data.scene.instantiate() as BasicTile

			tile.cell = Vector2i(x,y)
			tile.position = Vector2(x,y) * TILE_SIZE
			tile.movable = data.movable

			tile.variant = data.variant
			
			if tile is EnemyTile:
				tile.configuration = data.configuration

			game_container.add_child(tile)

			if player != null and cell_to_tile_index(tile.cell) == level.player_tile_index:
				spawn_player.call_deferred(tile)


func spawn_player(tile: BaseTile) -> void:
	player.reparent(tile, false)
	player.position = Vector2.ZERO
	player.moved.connect(update_player_tile)
	player_tile_changed.emit(tile)


func tile_at(point: Vector2) -> BaseTile:
	var size := Vector2.ONE * TILE_SIZE
	var bounds := Rect2(-size / 2, size)
	for child in game_container.get_children():
		var tile := child as BaseTile
		if tile and bounds.has_point(tile.to_local(point)):
			return tile
	return null


func update_player_tile() -> void:
	var tile := tile_at(player.global_position)
	if tile == player.get_parent():
		return
	if tile:
		player.reparent(tile)
		player_tile_changed.emit(tile)
	elif player.get_parent() != game_container:
		player.reparent(game_container)


func move_tile(tile: BaseTile) -> void:
	if is_tile_moving or not can_move(tile):
		return

	is_tile_moving = true

	var old_cell := tile.cell
	tile.cell = empty_cell
	empty_cell = old_cell

	var opening := Gap.new()
	opening.collision_layer = GAP_LAYER
	game_container.add_child(opening)
	var start := tile.position
	var travel := Vector2(tile.cell) * TILE_SIZE - start
	var size := Vector2.ONE * TILE_SIZE
	var destination := start + travel
	var slide := func(progress: float):
		var offset := travel * progress
		tile.position = start + offset
		var remaining := destination - tile.position
		opening.set_bounds(start - remaining / 2, size - remaining.abs())
		gap.set_bounds(destination + offset / 2, size - offset.abs())

	slide.call(0.0)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(slide, 0.0, 1.0, 0.25)
	await tween.finished
	gap.queue_free()
	gap = opening
	is_tile_moving = false

func _unhandled_input(event: InputEvent) -> void:
	var source_cell: Vector2i = empty_cell

	if event.is_action_pressed("up"):
		source_cell += Vector2i.DOWN
	elif event.is_action_pressed("down"):
		source_cell += Vector2i.UP
	elif event.is_action_pressed('left'):
		source_cell += Vector2i.RIGHT
	elif event.is_action_pressed('right'):
		source_cell += Vector2i.LEFT
	else:
		return

	for child in game_container.get_children():
		var tile := child as BaseTile

		if tile != null && tile.cell == source_cell:
			move_tile(tile)
			return


func _add_level_border() -> void:
	var size := Vector2(level.width, level.height) * TILE_SIZE
	var width := Gap.BORDER
	for side in [-1, 1]:
		var horizontal := Gap.new()
		add_child(horizontal)
		horizontal.set_bounds(
			Vector2(0, side * (size.y + width) / 2),
			Vector2(size.x + 2 * width, width)
		)

		var vertical := Gap.new()
		add_child(vertical)
		vertical.set_bounds(
			Vector2(side * (size.x + width) / 2, 0),
			Vector2(width, size.y)
		)



func _ready() -> void:
	game_container.position = -Vector2(level.width - 1, level.height - 1) * TILE_SIZE / 2.0
	load_level()
	_add_level_border()
	# Keep the perimeter on the wall layer so only the sliding gap passes lasers.
	gap.collision_layer = GAP_LAYER
	game_container.add_child(gap)
	gap.set_bounds(Vector2(empty_cell) * TILE_SIZE, Vector2.ONE * TILE_SIZE)
