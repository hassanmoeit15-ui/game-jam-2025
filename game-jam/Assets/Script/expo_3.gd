extends Area2D
@onready var tile_map_layer_5: TileMapLayer = $"../TileMapLayer5"
var done= false



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("players") and done == false:
		$"../AudioStreamPlayer2D5".play()
		tile_map_layer_5.hide()
		$"../expo_3/AnimatedSprite2D".show()
		$"../expo_3/AnimatedSprite2D".play("default")
		done = true
