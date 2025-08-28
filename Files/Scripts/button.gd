extends StaticBody3D
@export var row_index: int
@export var side: int
var collision
signal clicked(row_index, side)

func _ready():
	collision = $CollisionShape3D
	%RowA.restore_buttons.connect((func(): collision.disabled = false))
	%RowB.restore_buttons.connect((func(): collision.disabled = false))
	%RowC.restore_buttons.connect((func(): collision.disabled = false))

func _activate(): 
	F.soundplay('wheel', 1.0, 0.75)
	clicked.emit(row_index, side)
	collision.disabled = true
