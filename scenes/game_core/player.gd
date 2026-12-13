extends CharacterBody2D
class_name GamePlayer

signal moved

const EndScreen = preload("res://scenes/game_core/end_screen.gd")
const FACING := [Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT, Vector2.UP]
const SWING_TIME := 0.16
const COOLDOWN := 0.14
const REACH := 36.0

@export var speed := 250.0
@onready var player_sprite: Sprite2D = $Sprite2D

var keys := 0:
	set(value):
		keys = value
		$Key.visible = keys > 0

var facing := 0
var attack_time := 0.0
var dead := false
var finished := false


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("a", "d", "w", "s")
	attack_time = maxf(0.0, attack_time - delta)
	if attack_time <= COOLDOWN and direction != Vector2.ZERO:
		facing = posmod(2 - roundi(direction.angle() / (PI / 2)), 4)
	if attack_time == 0.0 and Input.is_action_pressed("attack"):
		attack_time = SWING_TIME + COOLDOWN

	player_sprite.frame = facing * 2 + int(attack_time > COOLDOWN)
	player_sprite.offset.x = 6.0 if facing == 1 or facing == 2 else -6.0

	velocity = direction * speed
	move_and_slide()
	if keys > 0:
		for i in get_slide_collision_count():
			var body := get_slide_collision(i).get_collider()
			if body.is_in_group("locked_doors") and not body.is_queued_for_deletion():
				keys -= 1
				body.queue_free()
				break

	if get_real_velocity() != Vector2.ZERO:
		moved.emit()


func hits_target(target: Vector2) -> bool:
	if attack_time <= COOLDOWN:
		return false
	var offset := target - global_position
	return offset.length() <= REACH and offset.normalized().dot(FACING[facing]) >= 0.5


func die() -> void:
	if not finished:
		dead = true
		_finish(false)


func win() -> void:
	if not finished:
		_finish(true)


func _finish(won: bool) -> void:
	finished = true
	var result := EndScreen.new()
	get_tree().root.add_child(result)
	result.show_result(won)
