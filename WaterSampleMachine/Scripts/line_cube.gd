extends MeshInstance3D


func _process(delta: float) -> void:
	if global_position.x >= 9:
		global_position.x = -7
	if global_position.x <= -8:
		global_position.x = 8
