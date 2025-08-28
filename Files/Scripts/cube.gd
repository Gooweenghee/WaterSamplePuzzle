extends MeshInstance3D
var state = 0
var material

func _ready() -> void:
	material = get_active_material(0)

func _connect_visible_on(obj, sig: String):
	obj.connect(sig, _visible_on)

func _connect_visible_off(obj, sig: String):
	obj.connect(sig, _visible_off)

func _connect_queue_free(obj, sig: String):
	obj.connect(sig, queue_free)

func _activate():
	state ^= 1
	material.albedo_color = Color(1-state, 1, 1-state)
	material.emission = Color(1-state, 1, 1-state)

func _visible_on():
	visible = true

func _visible_off():
	visible = false
