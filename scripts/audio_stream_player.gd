extends AudioStreamPlayer


func play_pitch(current: int, total: int):
	$".".pitch_scale = current / float(total) + 0.5
	$".".play()
