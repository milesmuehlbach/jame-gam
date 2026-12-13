extends Resource
class_name Tile_Data

@export var scene: PackedScene = preload("res://scenes/tile_variants/Basic_Tile.tscn")
@export var variant: String = "full"
@export var movable: bool = true
@export var configuration := EnemyTile.configuration_types.ONE
