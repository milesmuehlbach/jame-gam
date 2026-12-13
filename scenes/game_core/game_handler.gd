extends Node2D

const TILE_ZOOM := Vector2(2.5, 2.5)
const PAN_TIME := 0.34
const ZOOM_TIME := 0.58

@onready var camera: Camera2D = $Camera2D

@onready var controls: VBoxContainer = $Controls/Left

var current_tile: BaseTile
var zoomed_in := false
var camera_tween: Tween


func _ready() -> void:
	for action in $Controls/Right.get_children():
		action.reparent(controls, false)
	controls.reparent($Backdrop, false)
	$Controls.queue_free()
	controls.set_anchors_preset(Control.PRESET_TOP_LEFT)
	controls.size = Vector2(260, 600)
	controls.position = Vector2(-768, 0) - controls.size / 2
	$level.player_tile_changed.connect(_on_player_tile_changed)


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("e") or not current_tile:
		return

	zoomed_in = not zoomed_in
	if zoomed_in:
		_focus_camera(current_tile, TILE_ZOOM)
	else:
		_focus_camera(self, Vector2.ONE)


func _on_player_tile_changed(tile: BaseTile) -> void:
	current_tile = tile
	if zoomed_in:
		_focus_camera(tile, TILE_ZOOM)


func _focus_camera(target: Node2D, zoom: Vector2) -> void:
	if camera_tween:
		camera_tween.kill()

	var duration := PAN_TIME if camera.zoom == zoom else ZOOM_TIME
	camera.reparent(target)
	# Interpolate the visible world size so the target approaches center monotonically.
	var initial_offset := camera.position
	var initial_extent := Vector2.ONE / camera.zoom
	var final_extent := Vector2.ONE / zoom
	var move_camera := func(progress: float):
		camera.position = initial_offset.lerp(Vector2.ZERO, progress)
		var extent := initial_extent.lerp(final_extent, progress)
		camera.zoom = Vector2.ONE / extent
		# Leftmost rooms can still show part of the margin at full zoom.
		controls.modulate.a = smoothstep(0.65, 1.0, extent.x)

	camera_tween = create_tween()
	camera_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_method(move_camera, 0.0, 1.0, duration)
