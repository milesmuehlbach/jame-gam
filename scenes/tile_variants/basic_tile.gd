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

func generate_collision() -> void:
	var sheet := walls_sprite.texture.get_image()
	var grid := Vector2(walls_sprite.hframes, walls_sprite.vframes)
	var frame_size := Vector2i(Vector2(sheet.get_size()) / grid)
	var frame_origin = walls_sprite.frame_coords * frame_size
	var frame := sheet.get_region(Rect2i(frame_origin, frame_size))
	
	var mask := BitMap.new()
	mask.create_from_image_alpha(frame)
	
	var sprite_top_left := walls_sprite.get_rect().position
	var wall_body := $WallBody as AnimatableBody2D
	
	for outline in mask.opaque_to_polygons(Rect2i(Vector2i.ZERO, frame_size), 2.0):
		for i in range(outline.size()):
			var point_in_sprite := outline[i] + sprite_top_left
			outline[i] = wall_body.to_local(walls_sprite.to_global(point_in_sprite))
			
		var collision := CollisionPolygon2D.new()
		collision.polygon = outline
		wall_body.add_child(collision)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	walls_sprite.frame_coords = basic_tile_variants[variant]
	generate_collision()
