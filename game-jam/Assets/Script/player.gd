extends CharacterBody2D

# ==============================
# -------- Movement --------
@export var normal_speed: float = 100.0
@export var sprint_speed: float = 200.0
@export var acceleration: float = 10.0 
@export var friction: float = 15.0

# ==============================
# -------- Mental Health --------
@export var max_mental_health: float = 100.0
@export var mental_health_decay: float = 2.0   # النقص في الثانية
@export var heal_amount: float = 20.0
var mental_health: float = max_mental_health

# ==============================
# -------- Stamina --------
@export var max_stamina: float = 100.0
@export var stamina_drain_rate: float = 30.0
@export var stamina_regen_rate: float = 20.0
@export var min_stamina_to_sprint: float = 5.0
var current_stamina: float = max_stamina
var is_running: bool = false

# ==============================
# -------- Health (ProgressBar) --------
@export var max_health: int = 3
var health: int = max_health

# ==============================
# -------- Damage Feedback --------
@export var knockback_force: float = 200.0
@export var flash_time: float = 0.2
@export var invincible_time: float = 0.5

# ==============================
# -------- Inventory --------
var inventory = {"ammo_box":0, "health_cap":4}

# ==============================
# -------- Runtime Vars --------
var current_speed: float = 0.0
var is_flashing: bool = false
var is_invincible: bool = false

# ==============================
# -------- UI --------
@onready var mental_bar: ProgressBar = $Camera2D/MentalBar
@onready var stamina_bar: ProgressBar = $Camera2D/StaminaBar
@onready var health_bar: ProgressBar = $Camera2D/HealthBar

signal stamina_updated(stamina_value, max_stamina_value)

# ==============================
# -------- Physics & Input --------
func _physics_process(delta: float) -> void:
	var input_direction = Vector2.ZERO
	
	if Input.is_action_pressed("right"):
		input_direction.x += 1
	if Input.is_action_pressed("left"):
		input_direction.x -= 1
	if Input.is_action_pressed("down"):
		input_direction.y += 1
	if Input.is_action_pressed("up"):
		input_direction.y -= 1
	
	input_direction = input_direction.normalized()
	
	# --- Mental Health ---
	mental_health = max(0.0, mental_health - mental_health_decay * delta)
	if Input.is_action_just_pressed("heal"):
		mental_health = min(max_mental_health, mental_health + heal_amount)
	#mental_bar.value = mental_health
	
	# --- Sprint & Stamina ---
	var target_speed = normal_speed
	var can_sprint = current_stamina > min_stamina_to_sprint
	
	if Input.is_action_pressed("sprint") and input_direction != Vector2.ZERO and can_sprint:
		target_speed = sprint_speed
		is_running = true
		current_stamina = max(0.0, current_stamina - stamina_drain_rate * delta)
	else:
		is_running = false
		current_stamina = min(max_stamina, current_stamina + stamina_regen_rate * delta)
	
	#stamina_bar.value = current_stamina
	emit_signal("stamina_updated", current_stamina, max_stamina)
	
	# --- Movement with acceleration/friction ---
	if input_direction != Vector2.ZERO:
		current_speed = lerp(current_speed, target_speed, acceleration * delta)
	else:
		current_speed = lerp(current_speed, 0.0, friction * delta)
	
	velocity = input_direction * current_speed
	move_and_slide()
	
	# --- Update Health Bar ---
	#health_bar.value = health

# ==============================
# -------- Health System --------
func damage(from_dir: Vector2) -> void:
	if is_invincible:
		return
	
	health -= 1
	health = clamp(health, 0, max_health)
	#health_bar.value = health
	
	# Knockback
	velocity = from_dir.normalized() * -knockback_force
	
	# Flash + Invincibility
	if not is_flashing:
		flash_red()
	set_invincible()

func heal() -> void:
	if health < max_health and inventory.get("health_cap",0) > 0:
		inventory["health_cap"] -= 1
		health += 1
		health = clamp(health, 0, max_health)
		health_bar.value = health

# ==============================
# -------- Effects --------
func flash_red() -> void:
	is_flashing = true
	$AnimatedSprite2D.modulate = Color(1, 0, 0)   # أحمر
	await get_tree().create_timer(flash_time).timeout
	$AnimatedSprite2D.modulate = Color(1, 1, 1)   # يرجع طبيعي
	is_flashing = false

func set_invincible() -> void:
	is_invincible = true
	await get_tree().create_timer(invincible_time).timeout
	is_invincible = false
