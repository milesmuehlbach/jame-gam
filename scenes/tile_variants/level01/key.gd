extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
var elapsed := 0.0


func _ready() -> void:
	body_entered.connect(_collect)


func _process(delta: float) -> void:
	elapsed += delta
	sprite.frame = int(elapsed * 16) % 16


func _collect(body: Node2D) -> void:
	if body is GamePlayer and not body.finished:
		body.keys += 1
		queue_free()
