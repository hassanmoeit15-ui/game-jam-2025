extends Node

@onready var music_player: AudioStreamPlayer = AudioStreamPlayer.new()

func _ready():
	# اربط الـ AudioPlayer بالباص
	music_player.bus = "background"
	
	# حمّل الصوت
	var audio_stream = load("res://Assets/Sprites/top_down_bg_music.mp3")
	music_player.stream = audio_stream
		# ضيفه للـ Tree
	add_child(music_player)
	# شغّل الصوت
	music_player.play()
	
