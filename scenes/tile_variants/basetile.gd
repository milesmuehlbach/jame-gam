extends Node2D
class_name BaseTile

signal clicked(tile: BaseTile)

var cell: Vector2i

@export var movable: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
