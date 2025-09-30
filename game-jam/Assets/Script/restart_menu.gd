extends Node2D	
func _on_button_3_pressed() -> void:
	get_tree().change_scene_to_file("res://Assets/Scenes/main_menu.tscn")


func _on_button_4_pressed() -> void:
	get_tree().quit()
