extends ProgressBar

func _on_stamina_updated(stamina_value: Variant, max_stamina_value: Variant) -> void:
	max_value = max_stamina_value
	value = stamina_value
	print(position)
