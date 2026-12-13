extends Node2D
class_name BaseTile

var cell: Vector2i

@export var movable: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tint := Color.WHITE if movable else Color(0.5, 0.5, 0.5)
	$Background.self_modulate = tint
	$Collisions/WallsSprite.self_modulate = tint
