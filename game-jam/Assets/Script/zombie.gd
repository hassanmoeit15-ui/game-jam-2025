extends CharacterBody2D

@export var max_speed: float = 30.0
@export var acceleration: float = 200.0
@export var friction: float = 150.0
@export var detection_range: float = 200.0

var last_direction: Vector2 = Vector2.DOWN
var player: Node2D = null

@onready var sprite: AnimatedSprite2D =$AnimatedSprite2D

func _ready():
	player = $"../Player"

func _physics_process(delta: float) -> void:
	if player == null:
		return

	var direction_to_player = player.global_position - global_position
	var distance_to_player = direction_to_player.length()
	
	var target_velocity = Vector2.ZERO

	if distance_to_player <= detection_range:
		# اتجاه ثابت + سرعة ثابتة لكل Frame
		target_velocity = direction_to_player.normalized() * max_speed
		last_direction = direction_to_player.normalized()
	
	# friction عند الابتعاد
	if target_velocity == Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	else:
		# Smooth follow بدون انتقال مفاجئ
		velocity = velocity.move_toward(target_velocity, acceleration * delta)

	# حركة العدو مع Collision
	move_and_slide()

	# تحديث الأنيمشن
	update_animation(velocity)

func update_animation(direction: Vector2) -> void:
	if direction.length() < 1.0:
		# Idle
		if last_direction.x > 0:
			sprite.animation = "left"
			sprite.flip_h = true
		elif last_direction.x < 0:
			sprite.animation = "left"
			sprite.flip_h = false
		elif last_direction.y > 0:
			sprite.animation = "down"
			sprite.flip_h = false
		elif last_direction.y < 0:
			sprite.animation = "top"
			sprite.flip_h = false
		sprite.stop()
		sprite.frame = 0
		return

	# الحركة مع اختيار الأنيمشن
	if direction.x > 0:
		sprite.animation = "left"
		sprite.flip_h = true
		if not sprite.is_playing():
			sprite.play()
	elif direction.x < 0:
		sprite.animation = "left"
		sprite.flip_h = false
		if not sprite.is_playing():
			sprite.play()
	elif direction.y > 0:
		sprite.animation = "down"
		sprite.flip_h = false
		if not sprite.is_playing():
			sprite.play()
	elif direction.y < 0:
		sprite.animation = "top"
		sprite.flip_h = false
		if not sprite.is_playing():
			sprite.play()
