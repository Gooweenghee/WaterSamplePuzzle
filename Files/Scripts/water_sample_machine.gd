extends StaticBody3D
signal row_light(row_index)
signal show_top_row
signal show_result
signal hide_result
signal run_logic_check
signal result_stop
signal enable_wall
var cube_scene = preload('res://Files/Scenes/cube.tscn')
var a := 1
var b := 0
var sample_row_rotations: Array
var rotations := [0, 0, 0]
var left_bound := -0.42
var right_bound := 1.55
var start_pos_top := Vector3(-0.301045, 0.998857, 0.066777)
var selected_row := 0
var sample_in := false
var input_active := true
var sample_row := [[], [], [], [], [], [], [], []]
var result_row := [[], [], [], [], [], [], [], []]
var result_row_cubes := []
var sample_heights := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var result_heights := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
@onready var abc_rows := [$RowA, $RowB, $RowC]
var layout := [
[a, a, a, b, b, b, a, a, a, b, b, b, a, a, a, b],
[a, b, a, b, a, a, b, b, a, b, b, b, b, b, a, b],
[b, b, a, b, a, b, b, b, a, a, b, b, a, b, a, b]
]
var cube_layout
@onready var buttons := [
$ButtonRight_A, $ButtonLeft_A, $ButtonRight_B,
$ButtonLeft_B, $ButtonRight_C, $ButtonLeft_C
]
func _ready() -> void:
	enable_wall.connect(_enable_wall)
	$ResultButton.run_result.connect(_run_full_check)
	for i in range(21):
		var cube = _create_cube(Vector3(0, 0, 0))
		cube._connect_visible_on(self, 'show_result')
		cube._connect_visible_off(self, 'hide_result')
		run_logic_check.connect(_resolve)
		cube.visible = false
		result_row_cubes.append(cube)
	cube_layout = [
[$RowA/Cube0, $RowA/Cube1, $RowA/Cube2, null, null, null, $RowA/Cube3, $RowA/Cube4, $RowA/Cube5, null, null, null, $RowA/Cube6, $RowA/Cube7, $RowA/Cube8, null],
[$RowB/Cube0, null, $RowB/Cube1, null, $RowB/Cube2, $RowB/Cube3, null, null, $RowB/Cube4, null, null, null, null, null, $RowB/Cube5, null],
[null, null, $RowC/Cube0, null, $RowC/Cube1, null, null, null, $RowC/Cube2, $RowC/Cube3, null, null, $RowC/Cube4, null, $RowC/Cube5, null]
]

	for i in range(3):
		abc_rows[i].index = i
		abc_rows[i].row = cube_layout[i]
	for btn in buttons:
		btn.clicked.connect(_on_button_pressed)
	_randomize_sample_row()
	$SampleInput.sample_on.connect(_put_sample_in_machine)
	
func soundbite_play(soundfile, volume=0.0, pitch=1.0):
	%SoundBite.volume_db = volume
	%SoundBite.stream = AudioFiles.file[soundfile]
	%SoundBite.pitch_scale = pitch
	%SoundBite.play()
	
func _resolve():
	if _logic_check():
		$EndWall.disabled = false
		$Lights/ResultLightUp._stop()
		$Lights/ResultLightDown._start()
		F.soundplay('done', -10)
		input_active = false
	else:
		_clear_result_row()

func _enable_wall():
	$StartingWall.disabled = false

func input_controller(new_state):
	input_active = new_state
	
func _input(event: InputEvent) -> void:
	if not input_active:
		return
	if event.is_action_pressed('arrow_down') or event.is_action_pressed('dpad_down'):
		selected_row = posmod(selected_row + 1, 3)
		row_light.emit(selected_row)
	elif event.is_action_pressed('arrow_up') or event.is_action_pressed('dpad_up'):
		selected_row = posmod(selected_row - 1, 3)
		row_light.emit(selected_row)
	elif event.is_action_pressed('arrow_left') or event.is_action_pressed('dpad_left'):
		F.soundplay('wheel', 1.0, 0.75)
		abc_rows[selected_row]._move(-1)
	elif event.is_action_pressed('arrow_right') or event.is_action_pressed('dpad_right'):
		F.soundplay('wheel', 1.0, 0.75)
		abc_rows[selected_row]._move(1)
	elif event.is_action_pressed('enter') or event.is_action_pressed('cross'):
		if not sample_in:
			$SampleInput.sample_on.emit()
			$SampleInput/CollisionShape3D.disabled = true
		else:
			$ResultButton._activate()
	
func _abc_rotations():
	var result = []
	for row in abc_rows:
		result.append(row.rot)
	return result

func _put_sample_in_machine():
	var tween = create_tween()
	tween.tween_callback(func(): 
		$Sample.visible = true
		input_active = false)
	tween.tween_callback($Lights/SampleLight._start)
	tween.tween_property($Sample, 'global_position:z', 0.064, 0.5)
	tween.tween_callback(show_top_row.emit)
	tween.tween_callback(_run_sound_check.bind(sample_heights))
	tween.tween_callback(_run_color_check)
	tween.tween_interval(0.76 * 8)
	tween.tween_callback($Lights/ResultLightUp._start)
	tween.tween_callback(func(): sample_in = true)
	tween.tween_callback(func(): 
		$StartingWall.disabled = true
		input_active = true)
	
func _run_full_check():
	var tween = create_tween()
	_run_result_reveal()
	tween.tween_callback(func():
		$StartingWall.disabled = false
		input_active = false)
	tween.tween_callback(_run_color_check)
	tween.tween_callback(_run_sound_check.bind(result_heights))
	tween.tween_interval(0.76 * 8)
	tween.tween_callback(result_stop.emit)
	tween.tween_callback(func(): 
		$StartingWall.disabled = true
		input_active = true)
	tween.tween_callback(run_logic_check.emit)
	
func _on_button_pressed(row_index, side):
	selected_row = row_index
	abc_rows[selected_row]._move(side)
	row_light.emit(selected_row)

func _highlight_sample_chunks(i):
	for cube in sample_row[i]:
		cube._activate()
	
func _reveal_result_chunks(i):
	for cube in result_row[i]:
		cube.visible = true

func _run_color_check():
	var tween = create_tween()
	for i in range(8):
		tween.tween_callback(_highlight_sample_chunks.bind(i))
		tween.tween_interval(0.76)
		tween.tween_callback(_highlight_sample_chunks.bind(i))

func _run_result_reveal():
	var tween = create_tween()
	var rots = _abc_rotations()
	_process_result(rots)
	for i in range(8):
		tween.tween_callback(_reveal_result_chunks.bind(i))
		tween.tween_interval(0.76)
		tween.tween_callback(_reveal_result_chunks.bind(i))
	
func _logic_check():
	for i in range(3):
		if abc_rows[i].rot != sample_row_rotations[i]:
			return false
	return true

func _run_sound_check(heights):
	var tween = create_tween()
	var sound_info = [[-80, 0.0], [-20.0, 0.5], [-20.0, 1.0], [-20.0, 2.0]]
	for num in heights:
		tween.tween_callback(soundbite_play.bind('beep', sound_info[num][0], sound_info[num][1]))
		tween.tween_interval(0.3)
		tween.tween_callback(%SoundBite.stop)
		tween.tween_interval(0.08)
		
func _create_cube(pos):
	var cube = cube_scene.instantiate()
	cube.mesh = cube.mesh.duplicate()
	cube.set_surface_override_material(0, cube.get_active_material(0).duplicate())
	add_child(cube)
	cube.global_position = pos 
	return cube 

func _randomize_sample_row():
	var heights = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	var random_rotations = [randi_range(0, 15), randi_range(0, 15), randi_range(0, 15)]
	sample_row_rotations = random_rotations
	for p in range(3):
		var x = 0
		for i in range(random_rotations[p], random_rotations[p] + 16):
			heights[x] += int(cube_layout[p][i % 16] != null)
			x += 1
	for i in range(16):
		for j in range(heights[i]):
			var cube = _create_cube(Vector3(-0.301045 + i * 0.115, 0.768857 + j * 0.115, 0.066777))
			cube.visible = false
			cube._connect_visible_on(self, 'show_top_row')
			sample_row[i/2].append(cube)
	sample_heights = heights
	
func _process_result(rotations):
	_clear_result_row()
	var heights = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	for p in range(3):
		var x = 0
		for i in range(rotations[p], rotations[p] + 16):
			heights[x] += int(cube_layout[p][i % 16] != null)
			x += 1
	var x = 0
	for i in range(16):
		for j in range(heights[i]):
			result_row_cubes[x].global_position = Vector3(-0.301045 + i * 0.115, -1.126 + j * 0.115, 0.066777)
			result_row[i/2].append(result_row_cubes[x])
			x += 1
	result_heights = heights
	return heights
	
func _clear_result_row():
	hide_result.emit()
	for r in result_row:
		r.clear()
