extends MeshInstance3D


func _process(delta: float) -> void:
	if position.x >= 9:
		position.x = -7
	if position.x <= -8:
		position.x = 8
