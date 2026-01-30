extends Node2D

var entrypoint_cell : Vector2i
var exitpoint_cell : Vector2i
var tile_map : TileMap 
var empty_cell_atlas : Vector2i
var source_id : int

var allowed_tiles : Array[Vector2i]
var optimal_path : Array[Vector2i]
var visited_cells : Array[Vector2i]

var visited_cell_atlas : Vector2i = Vector2i(2, 1)
var shortest_cell_atlas : Vector2i = Vector2i(6, 2)
	
	
func dijkstra(entrypoint_cell: Vector2i, exitpoint_cell: Vector2i, allowed_tiles: Array[Vector2i]) -> Array:
	var frontier = []
	var came_from = {}
	var cost_so_far = {}
	
	frontier.append(entrypoint_cell)
	came_from[entrypoint_cell] = null
	cost_so_far[entrypoint_cell] = 0
	
	while frontier.size() > 0:
		var current = frontier.pop_front()
		
		# Goal reached
		if current == exitpoint_cell:
			break
		
		# Check 4-directional neighbors
		for neighbor in [
			current + Vector2i(1, 0),
			current + Vector2i(-1, 0),
			current + Vector2i(0, 1),
			current + Vector2i(0, -1)
		]:
			if neighbor in allowed_tiles and not cost_so_far.has(neighbor):
				frontier.append(neighbor)
				came_from[neighbor] = current
				cost_so_far[neighbor] = cost_so_far[current] + 1
	
	# Reconstruct path
	var path = []
	var current_cell = exitpoint_cell
	while current_cell != null:
		path.insert(0, current_cell)
		current_cell = came_from.get(current_cell, null)
	
	if path.size() == 1 and path[0] != entrypoint_cell:
		return [came_from.keys(), []]
	
	#return path
	return [(came_from.keys() + [exitpoint_cell]), path]


func main():
	tile_map = $"..".tile_map
	entrypoint_cell = $"..".entrypoint_cell
	exitpoint_cell = $"..".exitpoint_cell
	empty_cell_atlas = $"..".empty_cell_atlas
	source_id = $"..".source_id
	
	allowed_tiles = tile_map.get_used_cells_by_id(0, source_id, empty_cell_atlas)
	allowed_tiles.append_array([exitpoint_cell])
	
	var path = dijkstra(entrypoint_cell, exitpoint_cell, allowed_tiles)
	
	if not path[1]:
		for cell in path[0]:
			if cell == exitpoint_cell or cell == entrypoint_cell:
				continue
			tile_map.set_cell(0, cell, source_id, visited_cell_atlas)
			await get_tree().create_timer(0.0001).timeout
		%"No solution exists".visible = true
	else:
		for cell in path[0]:
			if cell == exitpoint_cell or cell == entrypoint_cell:
				continue
			tile_map.set_cell(0, cell, source_id, visited_cell_atlas)
			await get_tree().create_timer(0.0001).timeout
		var solution_size : int = path[1].size()
		for i in solution_size:
			var cell = path[1][i]
			if cell == exitpoint_cell or cell == entrypoint_cell:
				continue
			tile_map.set_cell(0, cell, source_id, shortest_cell_atlas)
			$"../AudioStreamPlayer".play_pitch(i, solution_size)
			await get_tree().create_timer(0.0001).timeout
		path[1].pop_back()
		%Solved.visible = true
		await get_tree().create_timer(0.3).timeout
			
	await get_tree().create_timer(0.3).timeout
	get_tree().reload_current_scene()

func _on_button_pressed() -> void:
	main()
	
