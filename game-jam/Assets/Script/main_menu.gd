extends Control

@onready var mainbuttons: VBoxContainer = $Mainbuttons


func _ready():
	mainbuttons.visible = true
func _on_start_pressed() -> void:
	$Mainbuttons/AudioStreamPlayer2D.play()
	await get_tree().create_timer(0.1).timeout
	get_tree().change_scene_to_file("res://Assets/Scenes/story.tscn")


func _on_settings_pressed() -> void:
	$Mainbuttons/AudioStreamPlayer2D.play()
	await get_tree().create_timer(0.1).timeout
	mainbuttons.visible = false


func _on_exit_pressed() -> void:
	$Mainbuttons/AudioStreamPlayer2D.play()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()


func _on_back_pressed() -> void:
	$Mainbuttons/AudioStreamPlayer2D.play()
	await get_tree().create_timer(0.1).timeout
	mainbuttons.visible = true
