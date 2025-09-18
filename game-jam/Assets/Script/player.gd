extends CharacterBody2D

@export var normal_speed = 100.0
@export var sprint_speed = 200.0
@export var acceleration = 0.1 

@export var max_stamina = 100.0
@export var stamina_drain_rate = 20.0 
@export var stamina_regen_rate = 10.0 
@export var min_stamina_to_sprint = 1.0 

var current_speed = normal_speed
var current_stamina = max_stamina

signal stamina_updated(stamina_value, max_stamina_value)

func _physics_process(delta):
	var input_direction = Vector2.ZERO
	if Input.is_action_pressed("right"):
		input_direction.x += 1
	if Input.is_action_pressed("left"):
		input_direction.x -= 1
	if Input.is_action_pressed("down"):
		input_direction.y += 1
	if Input.is_action_pressed("up"):
		input_direction.y -= 1

	var target_speed = normal_speed
	var can_sprint = current_stamina > min_stamina_to_sprint

	if Input.is_action_pressed("sprint") and input_direction != Vector2.ZERO and can_sprint:
		target_speed = sprint_speed
		current_stamina -= stamina_drain_rate * delta
		current_stamina = max(0, current_stamina)
	else:
		current_stamina += stamina_regen_rate * delta
		current_stamina = min(max_stamina, current_stamina)

	current_speed = lerp(current_speed, target_speed, acceleration)

	velocity = input_direction.normalized() * current_speed
	move_and_slide()

	emit_signal("stamina_updated", current_stamina, max_stamina)
