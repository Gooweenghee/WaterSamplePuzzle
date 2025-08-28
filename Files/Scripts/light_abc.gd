extends MeshInstance3D
@export var row_index: int

func _ready() -> void:
	get_owner().row_light.connect(_function)

func _function(row_index_emmited):
	if row_index == row_index_emmited:
		_activate()
		return
	_deactivate()
	
func _activate():
	get_active_material(0).emission = Color(1.0, 1.0, 0.0)
	
func _deactivate():
	get_active_material(0).emission = Color(0.0, 0.0, 0.0)
