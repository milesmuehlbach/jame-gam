extends CharacterBody2D

@export var speed := 105.0
@export var bite_range := 18.0

@onready var level := get_tree().get_first_node_in_group("dungeon")
@onready var player := get_tree().get_first_node_in_group("player") as GamePlayer
@onready var sprite: Sprite2D = $Sprite2D

var tile: BaseTile
var limit: Vector2
var flap_time := 0.0


func _ready() -> void:
	var parent := get_parent()
	while parent and not parent is BaseTile:
		parent = parent.get_parent()
	tile = parent as BaseTile
	if tile and level:
		limit = Vector2.ONE * level.TILE_SIZE / 2 - sprite.get_rect().size / 2
	else:
		set_physics_process(false)


func _process(delta: float) -> void:
	flap_time += delta
	sprite.frame = int(flap_time * 24) % 16


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player) or player.dead or player.get_parent() != tile:
		velocity = Vector2.ZERO
		return

	var offset := player.global_position - global_position

	var ray := PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	ray.exclude = [player.get_rid()]
	if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
		return

	if player.hits_target(global_position):
		queue_free()
		return
	if offset.length() <= bite_range:
		player.die()
		return

	velocity = offset.normalized() * speed
	sprite.flip_h = velocity.x < 0
	move_and_slide()
	var local_pos := tile.to_local(global_position)
	global_position = tile.to_global(local_pos.clamp(-limit, limit))
