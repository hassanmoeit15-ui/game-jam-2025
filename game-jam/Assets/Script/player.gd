extends CharacterBody2D

# ----------------------------------------
# -------- Movement Variables --------
@export var normal_speed: float = 100.0   # السرعة العادية
@export var sprint_speed: float = 170.0   # سرعة الجري
@export var acceleration: float = 10.0    # معدل التسارع
@export var friction: float = 15.0        # معدل التباطؤ
@export var last_direction: Vector2 = Vector2.RIGHT  # آخر اتجاه اتحرك فيه اللاعب

# ----------------------------------------
# -------- Health Variables --------
@export var max_health: int = 3   # أقصى عدد قلوب
var health: int = 3               # الصحة الحالية

# ----------------------------------------
# -------- Mental Health Variables --------
@export var max_mental_health: float = 10     # الحد الأقصى للصحة العقلية
@export var mental_health_decay: float = 0.5  # معدل النقص التدريجي
@export var heal_amount: float = 5            # كمية الاستشفاء عند استخدام عنصر
var mental_health: float = 10                 # الصحة العقلية الحالية

# ----------------------------------------
# -------- Stamina Variables --------
@export var max_stamina: float = 100.0           # أقصى طاقة
@export var stamina_drain_rate: float = 30.0     # معدل الاستهلاك أثناء الجري
@export var stamina_regen_rate: float = 20.0     # معدل الاسترجاع
@export var min_stamina_to_sprint: float = 5.0   # أقل طاقة تسمح بالجري
var current_stamina: float = max_stamina         # الطاقة الحالية
var is_running: bool = false                     # هل اللاعب يجري الآن؟

# ----------------------------------------
# -------- Damage Feedback Variables --------
@export var knockback_force: float = 200.0  # قوة الارتداد عند الإصابة
@export var flash_time: float = 0.2         # وقت الفلاش الأحمر
@export var invincible_time: float = 0.5    # فترة الحماية بعد الإصابة

# ----------------------------------------
# -------- Inventory Variables --------
var items = {"mental_health_cap":10, "health_cap":10 , "heloius_heart_cap":2} # العناصر
var MAX_SLOTS = 3  # عدد خانات الانفنتوري

# ----------------------------------------
# -------- Runtime Variables --------
var current_speed: float = 0.0     # السرعة الحالية
var is_flashing: bool = false      # هل اللاعب يومض الآن؟
var is_invincible: bool = false    # هل اللاعب محمي من الضرر الآن؟
var can_shoot: bool = true         # هل اللاعب يقدر يطلق رصاص دلوقتي؟
@export var fire_rate: float = 0.3 # الوقت بين كل طلقة (بالثواني)

# ----------------------------------------
# -------- UI References --------
@onready var mental_bar: ProgressBar = $Camera2D/MentalBar
@onready var health_sprite: Sprite2D = $Camera2D/Sprite2D
@onready var item_1_lab: Label = $Camera2D/item1_lab
@onready var item_2_lab: Label = $Camera2D/item2_lab
@onready var item_3_lab: Label = $Camera2D/item3_lab

# ----------------------------------------
# -------- Audio References --------
@onready var audio_run: AudioStreamPlayer2D =$"../AudioStreamPlayer2D"
@onready var audio_damage: AudioStreamPlayer2D = $"../AudioStreamPlayer2D2"
@onready var audio_death: AudioStreamPlayer2D = $"../AudioStreamPlayer2D3" 
@onready var audio_heal: AudioStreamPlayer2D = $"../AudioStreamPlayer2D4"
@onready var audio_shoot: AudioStreamPlayer2D = $"../AudioStreamPlayer2D6"

# ----------------------------------------
# -------- Physics & Input --------
func _physics_process(delta: float) -> void:
	# تنبيه إذا الصحة العقلية منخفضة
	if mental_health > 0 and mental_health < 6:
		$Camera2D/Label.show()
		$"..".flash(Color.RED, 1)
		await get_tree().create_timer(.2).timeout
		if not effect_timer_running:
			start_effect_once()	
	else:
		$Camera2D/Label.hide()		
	
	# تحديث واجهة العناصر
	item_1_lab.text = str(items.get("health_cap",0))
	item_2_lab.text = str(items.get("mental_health_cap",0))
	item_3_lab.text = str(items.get("heloius_heart_cap",0))
	
	# حساب اتجاه الإدخال
	var input_direction = Vector2.ZERO
	if Input.is_action_pressed("right"): input_direction.x += 1
	if Input.is_action_pressed("left"): input_direction.x -= 1
	if Input.is_action_pressed("down"): input_direction.y += 1
	if Input.is_action_pressed("up"): input_direction.y -= 1
	input_direction = input_direction.normalized()
	if input_direction != Vector2.ZERO:
		last_direction = input_direction
	
	# تشغيل صوت الجري
	if input_direction != Vector2.ZERO:
		if not audio_run.playing: audio_run.play()
	else:
		audio_run.stop()
	
	# تشغيل الأنيميشن
	update_animation(input_direction)
	
	# نقصان الصحة العقلية تدريجيًا
	mental_health = max(0.0, mental_health - mental_health_decay * delta)
	
	# استخدام العناصر
	if Input.is_action_just_pressed("heal_health"):
		heal_health()
	if Input.is_action_just_pressed("heal_mental"):
		heal_mental()
	
	# الجري مع استهلاك stamina
	var target_speed = normal_speed
	var can_sprint = current_stamina > min_stamina_to_sprint
	if Input.is_action_pressed("sprint") and input_direction != Vector2.ZERO and can_sprint:
		target_speed = sprint_speed
		is_running = true
		current_stamina = max(0.0, current_stamina - stamina_drain_rate * delta)
	else:
		is_running = false
		current_stamina = min(max_stamina, current_stamina + stamina_regen_rate * delta)

	# تطبيق الحركة مع التسارع والتباطؤ
	if input_direction != Vector2.ZERO:
		current_speed = lerp(current_speed, target_speed, acceleration * delta)
	else:
		current_speed = lerp(current_speed, 0.0, friction * delta)

	velocity = input_direction * current_speed
	
	# إطلاق الرصاص مع مؤقت
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()
	
	# إعادة التشغيل
	if Input.is_action_just_pressed("restart"):	
		get_tree().change_scene_to_file("res://Assets/Scenes/restart_menu.tscn")
	
	move_and_slide()
	update_health_sprite()

# ----------------------------------------
# -------- Animation --------
func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		$AnimatedSprite2D.stop()
		return

	if direction.x > 0:  
		$AnimatedSprite2D.animation = "left"
		$AnimatedSprite2D.flip_h = true
		$AnimatedSprite2D.play()
	elif direction.x < 0:  
		$AnimatedSprite2D.animation = "left"
		$AnimatedSprite2D.flip_h = false
		$AnimatedSprite2D.play()
	elif direction.y > 0:  
		$AnimatedSprite2D.animation = "down"
		$AnimatedSprite2D.play()
	elif direction.y < 0:  
		$AnimatedSprite2D.animation = "top"
		$AnimatedSprite2D.play()

# ----------------------------------------
# -------- Health System --------
func damage() -> void:
	if is_invincible: return
	health -= 1
	health = clamp(health, 0, max_health)
	if not is_flashing:
		flash_red()
	update_health_sprite()
	audio_damage.play()
	if health <= 0:
		die()
	is_invincible = true
	await get_tree().create_timer(invincible_time).timeout
	is_invincible = false

func heal_health() -> void:
	if health < max_health and items.get("health_cap",0) > 0:
		items["health_cap"] -= 1
		health = clamp(health + 1, 0, max_health)
		update_health_sprite()
		audio_heal.play()

func update_health_sprite() -> void:
	health_sprite.frame = max_health - health

# ----------------------------------------
# -------- Mental Health Heal --------
func heal_mental() -> void:
	if mental_health < max_mental_health and items.get("mental_health_cap", 0) > 0:
		items["mental_health_cap"] -= 1
		mental_health = min(max_mental_health, mental_health + heal_amount)
		audio_heal.play()
		print("Mental healed:", mental_health)

# ----------------------------------------
# -------- Effects --------
func flash_red() -> void:
	is_flashing = true
	$AnimatedSprite2D.modulate = Color(1, 0, 0)
	await get_tree().create_timer(flash_time).timeout
	$AnimatedSprite2D.modulate = Color(1, 1, 1)
	is_flashing = false

func shoot() -> void:
	can_shoot = false
	var bullet = preload("res://Assets/Scenes/bullet.tscn").instantiate()
	get_parent().add_child(bullet)
	bullet.global_position = global_position
	bullet.direction = last_direction
	audio_shoot.play()
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true

# ----------------------------------------
# -------- Death --------
func die() -> void:
	print("Player is Dead")
	audio_death.play()
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_file("res://Assets/Scenes/lose_menu.tscn")
	queue_free()

# ----------------------------------------
# -------- Mental Effects System --------
var effect_timer_running: bool = false
func start_effect_once():
	effect_timer_running = true
	var effects = [$"..".spin, $"..".flash , $"..".zoom_effect]
	var chosen = effects[randi() % effects.size()]
	chosen.call()
	print("done")
	var delay = randf_range(5, 7)
	await get_tree().create_timer(delay).timeout
	effect_timer_running = false

# ----------------------------------------
# -------- Inventory --------
func add_item(item_id:String):
	if items.has(item_id):
		items[item_id] += 1
