extends Camera2D

func rescale():
	var screen_size : Vector2i = DisplayServer.window_get_size()
	
	var map_height : int = $"..".height * 16
	var map_width : int = $"..".width * 16
	
	var zoom_ratio : float = min(float(screen_size.y) / float(map_height), float(screen_size.x) / float(map_width))
	
	$".".zoom = Vector2(zoom_ratio, zoom_ratio)


func _on_item_rect_changed() -> void:
	rescale()
