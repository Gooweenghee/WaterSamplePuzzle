extends Node3D

var a = 1
var b = 0
var layout = [
[a, a, a, b, b, b, a, a, a, b, b, b, a, a, a, b],
[a, b, a, b, a, a, b, b, a, b, b, b, b, b, a, b],
[b, b, a, b, a, b, b, b, a, a, b, b, a, b, a, b]
]

var can_press = true

func _input(event: InputEvent) -> void:
	if not can_press:
		return
	if event.is_action_pressed('arrow_right'):
		$Lines/LineA._move(1)
		print($Lines/LineA.rotations)
		
	if event.is_action_pressed('arrow_left'):
		$Lines/LineA._move(-1)
		print($Lines/LineA.rotations)
		
