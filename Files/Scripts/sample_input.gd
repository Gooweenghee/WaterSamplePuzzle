extends StaticBody3D
signal sample_on

func _activate():
	sample_on.emit()
	$CollisionShape3D.disabled = true
