extends Area2D
@onready var tile_map_layer_2: TileMapLayer = $"../TileMapLayer2"
var done = false



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("players") and done ==false:
			$"../AudioStreamPlayer2D5".play()
			tile_map_layer_2.hide()
			$"../expo_1/AnimatedSprite2D".show()
			$"../expo_1/AnimatedSprite2D".play("default")
			done = true
