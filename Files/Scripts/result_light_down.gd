extends MeshInstance3D
var active = false
var time = 0.0
var curve = ResourceLoader.load("res://Files/cos.tres")

func _start():
	active = true
	$OmniLight3D.light_energy = 0.1
	get_active_material(0).emission = Color(0.0, 1.0, 1.0)

func _stop():
	active = false
	$OmniLight3D.light_energy = 0.0
	get_active_material(0).emission = Color(0.0, 0.0, 0.0)

func _process(delta: float) -> void:
	if not active:
		return
	time = fmod(time + delta * 100, 1.0)	
	$OmniLight3D.light_energy = curve.sample(time) * (0.01)
