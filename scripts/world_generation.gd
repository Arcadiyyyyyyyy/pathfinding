extends Node2D

@export var noise_height_text : NoiseTexture2D
var noise : Noise

var source_id : int = 0
@onready var tile_map = $TileMap
var empty_cell_atlas : Vector2i = Vector2i(1, 0)
var wall_cell_atlas : Vector2i = Vector2i(6, 1)
var entrypoint_cell_atlas : Vector2i = Vector2i(3, 2)
var exitpoint_cell_atlas : Vector2i = Vector2i(5, 2)

@export var width : int = 60
@export var height : int = 30

var entrypoint_cell : Vector2i
var exitpoint_cell : Vector2i

var allowed_tiles : Array[Vector2i]
var optimal_path : Array[Vector2i]
var visited_cells : Array[Vector2i]


func _ready():
	noise = noise_height_text.noise
	noise.seed = randi()
	$Camera2D.rescale()
	generate_world()
	await get_tree().create_timer(0.3).timeout
	$Pathfinder.main()


func generate_world():
	var threshold : float = float(randf_range(-0.4, 0.4))
	var frequency : float = float(randf_range(0.03, 0.07))
	noise.frequency = frequency
	for y in range(int(float(-height)/2), int(float(height)/2)):
		for x in range(int(float(-width)/2), int(float(width)/2)):
			var tile_noise : float = noise.get_noise_2d(x, y)
			if tile_noise >= threshold:
				tile_map.set_cell(0, Vector2i(x, y), source_id, wall_cell_atlas)
			elif tile_noise < threshold:
				tile_map.set_cell(0, Vector2i(x, y), source_id, empty_cell_atlas)

			continue

	var empty_cells : Array[Vector2i] = tile_map.get_used_cells_by_id(0, source_id, empty_cell_atlas)
	entrypoint_cell = empty_cells.pick_random()
	tile_map.set_cell(0, entrypoint_cell, source_id, entrypoint_cell_atlas)
	empty_cells.erase(entrypoint_cell)
	exitpoint_cell = empty_cells.pick_random()
	tile_map.set_cell(0, exitpoint_cell, source_id, exitpoint_cell_atlas)


func _on_reload_button_pressed() -> void:
	get_tree().reload_current_scene()
