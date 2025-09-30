extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.show()
	await get_tree().create_timer(5).timeout
	$Label.hide()
	await get_tree().create_timer(.5).timeout
	$Label2.show()
	await get_tree().create_timer(5).timeout
	$Label2.hide()
	await get_tree().create_timer(.5).timeout
	$Label3.show()
	await get_tree().create_timer(5).timeout
	$Label3.hide()
	await get_tree().create_timer(.5).timeout
	$Label4.show()
	await get_tree().create_timer(5).timeout
	$Label4.hide()
	await get_tree().create_timer(.5).timeout
	$Label5.show()
	await get_tree().create_timer(5).timeout
	$Label5.hide()
	await get_tree().create_timer(.5).timeout
	$Label6.show()
	await get_tree().create_timer(5).timeout
	$Label6.hide()	
	await get_tree().create_timer(.5).timeout
	get_tree().change_scene_to_file("res://Assets/Scenes/area_1.tscn")

	
