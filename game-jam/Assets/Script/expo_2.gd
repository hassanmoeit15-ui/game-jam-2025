extends Area2D
@onready var tile_map_layer_3: TileMapLayer = $"../TileMapLayer3"
var done= false



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("players") and done == false:
		$"../AudioStreamPlayer2D5".play()
		tile_map_layer_3.hide()
		$"../expo_2/AnimatedSprite2D".show()
		$"../expo_2/AnimatedSprite2D".play("default")
		done = true
