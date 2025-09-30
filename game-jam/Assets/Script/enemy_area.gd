extends Area2D
@export var knockback_force: float = 30.0
func _on_player_body_entered(body: Node2D) -> void:
	if body.is_in_group("players")  :
		body.damage()
		#var enemy = get_parent()  # نفترض إن الـ Area2D جوه مشهد العدو
		#
		#if enemy is CharacterBody2D:
			## احسب الاتجاه من اللاعب للعدو (عكس دخول اللاعب)
			#var direction = (enemy.global_position - body.global_position).normalized()
			#
			## زق العدو لورا
			#enemy.velocity = direction * knockback_force
		
	
