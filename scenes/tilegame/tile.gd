extends Node2D

@export var number = 1 

@onready var label: Label = $Label

var cell: Vector2i

signal clicked(number)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.text = str(number);
	$Area2D.input_event.connect(_on_input_event)
	
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit(number)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
