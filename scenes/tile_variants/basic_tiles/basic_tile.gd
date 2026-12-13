extends BaseTile
class_name BasicTile

var basic_tile_variants: Dictionary[Variant, Variant] = {
	"full": Vector2i(0,0),
	"bottom_opening": Vector2i(1,0),
	"left_opening": Vector2i(2,0),
	"top_bottom_opening": Vector2i(0,1),
	"bottom_right_opening": Vector2i(1,1),
	"bottom_left_opening": Vector2i(2,1),
	"bottom_top_right_opening": Vector2i(0,2),
	"4_way_opening": Vector2i(1,2)
}

@onready var walls_sprite: Sprite2D = $Collisions/WallsSprite

@export var variant: String = "full"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	walls_sprite.frame_coords = basic_tile_variants[variant]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
