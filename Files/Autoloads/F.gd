extends Node

var soundbite
func _ready():
	soundbite = get_node('/root/WaterSampleMachine/Sounds/SoundBite')

func soundplay(file, volume=0.0, pitch=1.0):
	soundbite.volume_db = volume
	soundbite.stream = AudioFiles.file[file]
	soundbite.pitch_scale = pitch
	soundbite.play()
	
