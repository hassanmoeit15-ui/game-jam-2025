extends Area2D

var caps_num = 2
var player_inside = false
@onready var player: CharacterBody2D = $"../Player"

func _process(delta: float) -> void:
	if player_inside and Input.is_action_just_pressed("use"):
		if player.items.get("heloius_heart_cap", 0) == caps_num:
			get_tree().change_scene_to_file("res://Assets/Scenes/win_menu.tscn")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("players"):
		player_inside = true
		var label = player.get_node("Camera2D/Label")
		label.show()
		label.text = "press E to win"

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("players"):
		player_inside = false
		var label = player.get_node("Camera2D/Label")
		label.hide()
