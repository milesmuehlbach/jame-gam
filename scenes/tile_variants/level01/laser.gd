extends StaticBody2D

const BEAM := preload("res://assets/level1/new lazer 1.png")
const RANGE := 2048.0
const HALF_WIDTH := 5.0
const FRAME_HEIGHT := 256
const SCALE := 16.0

var beams: Array[ShapeCast2D] = []
var ray := PhysicsRayQueryParameters2D.new()
var elapsed := 0.0


func _ready() -> void:
	ray.exclude = [get_rid()]
	var shape := RectangleShape2D.new()
	shape.size = Vector2.ONE * HALF_WIDTH * 2
	for direction in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		var cast := ShapeCast2D.new()
		cast.shape = shape
		cast.rotation = direction.angle()
		cast.target_position = Vector2.RIGHT * RANGE
		cast.enabled = false
		add_child(cast)
		cast.add_exception(self)
		beams.append(cast)

		var strip := Sprite2D.new()
		strip.z_index = 2
		strip.texture = BEAM
		strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		strip.region_enabled = true
		strip.centered = false
		strip.offset.y = -FRAME_HEIGHT / 2.0
		strip.scale = Vector2.ONE / SCALE
		cast.add_child(strip)


func _physics_process(delta: float) -> void:
	elapsed += delta
	for cast in beams:
		cast.force_shapecast_update()
		for i in cast.get_collision_count():
			var body := cast.get_collider(i)
			if body is GamePlayer:
				body.die()
	set_process(true)


func _process(_delta: float) -> void:
	# Physics tweens slide tiles after _physics_process. Draw once at the new positions.
	set_process(false)
	var frame := int(elapsed * 12)
	$Sprite2D.frame = frame % 8
	for cast in beams:
		var length := _beam_length(cast)
		var strip := cast.get_child(0) as Sprite2D
		strip.region_rect = Rect2(0, frame % 4 * FRAME_HEIGHT, length * SCALE, FRAME_HEIGHT)


func _beam_length(cast: ShapeCast2D) -> float:
	# The shape cast can overshoot thin walls. Trace the center and both edges
	# to draw up to the nearest surface, including when passing a doorway.
	var space := get_world_2d().direct_space_state
	ray.collision_mask = cast.collision_mask
	var length := RANGE
	for offset in [0.0, -HALF_WIDTH, HALF_WIDTH]:
		ray.from = cast.to_global(Vector2(0, offset))
		ray.to = cast.to_global(Vector2(length, offset))
		var hit := space.intersect_ray(ray)
		if not hit.is_empty():
			length = cast.to_local(hit.position).x
	return length
