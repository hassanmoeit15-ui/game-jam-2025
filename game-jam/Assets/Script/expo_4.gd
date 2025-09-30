extends Area2D
@onready var tile_map_layer_4: TileMapLayer = $"../TileMapLayer4"
var done= false



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("players") and done == false:
		$"../AudioStreamPlayer2D5".play()
		tile_map_layer_4.hide()
		$"../expo_4/AnimatedSprite2D".show()
		$"../expo_4/AnimatedSprite2D".play("default")
		done = true
