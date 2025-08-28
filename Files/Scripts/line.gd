extends Node3D
var index: int
@onready var start = $Start
@onready var end = $End
var root
var row 
var row_size
var rot = 0
signal restore_buttons

func _ready() -> void: 
	root = get_owner()
	(func(): row_size = row.size()).call_deferred()
	
func _wrap_left():
	if row[rot] == null:
		return
	row[rot].global_position.x = end.global_position.x

func _wrap_right():
	if row[posmod(rot-1, row_size)] == null:
		return
	row[posmod(rot-1, row_size)].global_position.x = start.global_position.x 

func _move(direction): 
	
	var tween = create_tween()
	tween.tween_callback(func(): 
		%StartingWall.disabled = false
		root.input_active = false)
	match direction:
		-1:
			tween.tween_property(self, 'global_position:x', global_position.x - 0.115, 0.2)
			tween.tween_callback(_wrap_left)
			tween.tween_callback((func(): rot = posmod(rot + 1, row_size)))
			tween.tween_interval(0.1)
			tween.tween_callback(restore_buttons.emit)
		1:
			tween.tween_property(self, 'global_position:x', global_position.x + 0.115, 0.2)
			tween.tween_callback(_wrap_right)
			tween.tween_callback((func(): rot = posmod(rot - 1, row_size)))
			tween.tween_interval(0.1)
			tween.tween_callback(restore_buttons.emit)
	tween.tween_callback(func(): 
		%StartingWall.disabled = true
		root.input_active = true)
