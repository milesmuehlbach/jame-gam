extends StaticBody2D

const BORDER := 6.0

var box := RectangleShape2D.new()


func _ready() -> void:
	var collision := CollisionShape2D.new()
	collision.shape = box
	add_child(collision)
	z_index = 1

func set_bounds(center: Vector2, size: Vector2) -> void:
	position = center
	box.size = size
	queue_redraw()


func _draw() -> void:
	var bounds := Rect2(-box.size / 2, box.size)
	if minf(box.size.x, box.size.y) <= BORDER * 2:
		draw_rect(bounds, Color.BLACK)
	else:
		draw_rect(bounds.grow(-BORDER / 2), Color.BLACK, false, BORDER)
