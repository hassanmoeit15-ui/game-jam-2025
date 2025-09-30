extends Area2D

@export var speed: float = 100
var direction: Vector2 = Vector2.ZERO

func _process(delta: float) -> void:
	if direction != Vector2.ZERO:
		position += direction * speed * delta
		$AnimatedSprite2D.play("default")
func _on_body_entered(body: Node2D) -> void:
	if !body.is_in_group("players")  :
		if body.is_in_group("zombie")  :
			body.queue_free()
			await get_tree().create_timer(0.3).timeout
		queue_free()
		
		


func _on_timer_timeout() -> void:
	queue_free()
	
