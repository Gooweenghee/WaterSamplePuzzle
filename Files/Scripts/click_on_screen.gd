extends Node3D
var parent 

func _ready() -> void:
	parent = get_parent()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var camera = parent
		var ray_origin = camera.project_ray_origin(event.position)
		var ray_direction = camera.project_ray_normal(event.position)
		var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_direction * 1000)
		var result = get_world_3d().direct_space_state.intersect_ray(query)
		if result and result['collider'].is_in_group("Activable"):
				result['collider']._activate()
