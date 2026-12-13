extends BasicTile
class_name EnemyTile

const TILE_SIZE = 32.0
const BAT = preload("res://scenes/game_core/bat.tscn")
enum configuration_types { ONE, THREE_LEFT, THREE_RIGHT, TWO }

@onready var contents: Node2D = $Contents

@export var configuration := configuration_types.ONE


func instantiate_bat(pos: Vector2i) -> void:
	var newbat := BAT.instantiate() as CharacterBody2D
	newbat.position = Vector2(pos) * TILE_SIZE
	contents.add_child(newbat)


func _ready() -> void:
	super._ready()
	match configuration:
		configuration_types.ONE:
			instantiate_bat(Vector2i.ZERO)
		configuration_types.THREE_LEFT:
			instantiate_bat(Vector2i(-2, -2))
			instantiate_bat(Vector2i.ZERO)
			instantiate_bat(Vector2i(2, 2))
		configuration_types.THREE_RIGHT:
			instantiate_bat(Vector2i(2, -2))
			instantiate_bat(Vector2i.ZERO)
			instantiate_bat(Vector2i(-2, 2))
		configuration_types.TWO:
			instantiate_bat(Vector2i(-2, -2))
			instantiate_bat(Vector2i(2, 2))
