extends Area2D
@export var item_id = "heloius_heart_cap"
signal taken
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("add_item"):
		body.add_item(item_id)
		emit_signal("taken")
		queue_free()
