extends StaticBody3D
var current_tween: Tween
signal run_result

func _ready() -> void:
	get_owner().result_stop.connect(_activate_collision)

func _animation():
	if current_tween:
		current_tween.kill()
	var tween = create_tween()
	tween.tween_callback(func(): $CollisionShape3D.disabled = true)
	tween.tween_callback(F.soundplay.bind('click', 1.0, 1.4))
	tween.tween_property($ResultButtonSlot/ResultButtonMesh, 'position:z',  0.244, 0.15)
	tween.tween_property($ResultButtonSlot/ResultButtonMesh, 'position:z', 0.359, 0.15)
	tween.tween_callback(run_result.emit)
	current_tween = tween

func _activate_collision():
	$CollisionShape3D.disabled = false

func _activate():
	_animation()
