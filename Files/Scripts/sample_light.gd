extends MeshInstance3D
var active = false
var state = 0

func _ready() -> void:
	$Timer.wait_time = 0.5
	$Timer.timeout.connect(_switch)

func _start():
	$Timer.start()

func _switch():
	state ^= 1
	get_active_material(0).emission = Color(0.0, 1.0 * state, 0.0)
	$OmniLight3D.light_energy = 0.001 * state
	
func _activate():
	$Timer.wait_time = 0.5
	$Timer.start()
	
