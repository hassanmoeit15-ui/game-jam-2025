extends Node2D

@export var spawn_layer: TileMapLayer
@export var spawn_amount: int = 15
@export var player: Node2D        # هنا نحط اللاعب
@export var min_distance: float = 5.0   # أقل بعد من اللاعب
@export var max_distance: float = 20.0   # أكبر بعد من اللاعب

# المشاهد + النسب
@export var enemy_scene: PackedScene
@export var coin_scene: PackedScene
@export var health_scene: PackedScene

@export var enemy_chance: float = 0.5
@export var coin_chance: float = 0.3
@export var health_chance: float = 0.2

func _ready():
	spawn_objects(spawn_amount)
	

func spawn_objects(amount: int) -> void:
	var empty_cells = get_empty_cells()
	var player_pos = player.global_position
	
	for i in range(amount):
		if empty_cells.is_empty():
			break

		var found = false
		for j in range(20):  # نحاول كذا مرة لحد ما نلاقي مكان مناسب
			var rand_index = randi() % empty_cells.size()
			var cell = empty_cells[rand_index]
			var world_pos = spawn_layer.map_to_world(cell) + spawn_layer.tile_set.tile_size / 2

			var dist = player_pos.distance_to(world_pos)
			if dist >= min_distance and dist <= max_distance:
				empty_cells.remove_at(rand_index)
				var obj_scene = choose_spawn_scene()
				if obj_scene != null:
					var obj = obj_scene.instantiate()
					obj.position = world_pos
					add_child(obj)
				found = true
				break

		if not found:
			print("⚠️ مفيش مكان مناسب للعنصر رقم ", i)

func get_empty_cells() -> Array:
	var empty_cells = []
	var used = spawn_layer.get_used_cells()

	for cell in used:
		if spawn_layer.get_cell_source_id(cell) == -1:
			empty_cells.append(cell)

	return empty_cells

func choose_spawn_scene() -> PackedScene:
	var roll = randf()
	if roll < enemy_chance:
		return enemy_scene
	elif roll < enemy_chance + coin_chance:
		return coin_scene
	elif roll < enemy_chance + coin_chance + health_chance:
		return health_scene
	else:
		return null
