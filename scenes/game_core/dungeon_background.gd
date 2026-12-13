extends TextureRect

const SHEET := preload("res://assets/level1/level 1 with bg.png")


func _ready() -> void:
	var tile_size := Vector2i(SHEET.get_width() / 4.0, SHEET.get_height() / 3.0)
	var floor_region := Rect2i(Vector2i.RIGHT * 2 * tile_size, tile_size).grow(-32)
	texture = ImageTexture.create_from_image(SHEET.get_image().get_region(floor_region))
