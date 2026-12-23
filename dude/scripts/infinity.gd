extends Node2D

var camera: Camera2D
var player: CharacterBody2D
@onready var platforms = $Platforms

@export var platform_scene: PackedScene
@export var offscreen_distance: float = 300
@export var min_gap: float = 50
@export var max_gap: float = 150
@export var min_y: float = 300
@export var max_y: float = 500

const FRUIT = preload("res://scenes/items/fruit.tscn")
const FINISH_PLATFORM = 30

var spawned: Array[Node] =[]
var right_x: float = 0
var left_x: float = 0
var platform_count: int = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset()

func reset():
		for platform in spawned:
				platform.queue_free()
		spawned.clear()

		var start_x: float = $Spawn.position.x
		platform_count = 0
		crate_platform(start_x)
		spawned[-1].position.y = 400
		right_x = start_x

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#print("Platforms", spawned.size())
	var screen_size = get_viewport_rect().size
	var camera_pos = camera.global_position
	var half_w = screen_size.x /2
	var left_edge = camera_pos.x - half_w
	var right_edge = camera_pos.x + half_w
	while right_x < right_edge + offscreen_distance:
		crate_platform(right_x + randf_range(min_gap, max_gap))
		right_x = spawned[-1].position.x
		
	for i in range(spawned.size()-1,-1,-1):
		var platform = spawned[i]
		if platform.position.x < left_edge - offscreen_distance:
			platform.queue_free()
			spawned.remove_at(i)
		
func crate_platform(x: float):
	if not platform_scene:
		return
	var platform = platform_scene.instantiate()
	platform.position.x = x
	platform.position.y = randf_range(min_y, max_y)
	platform_count += 1
	if platform_count > 10:
		platform.speed = min(1.0 + (platform_count - 10) * 0.05, 3.0)
	platforms.add_child(platform)
	spawned.append(platform)
	
	if platform_count == FINISH_PLATFORM:
		var fruit = FRUIT.instantiate()
		fruit.position = Vector2(0, -30)
		platform.add_child(fruit)
	
