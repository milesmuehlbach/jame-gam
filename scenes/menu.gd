extends Control


func _ready() -> void:
	$Center/Stack/Play.grab_focus()


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_core/game_handler.tscn")


func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/tilegame/tile_game.tscn")
