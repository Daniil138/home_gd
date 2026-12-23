extends Node2D


const FALL_LIMIT := 700.0
var current_level: Node2D = null
var levels: Dictionary={
	"Training": preload("res://scenes/levels/training_level.tscn"),
	"Infinity": preload("res://scenes/levels/infinity.tscn")
}

var player = null

@onready var player_scene = preload("res://scenes/characters/physics_dude.tscn")

@onready var world = $World
@onready var menu = $Ui/Menu
@onready var hud = $Ui/Hud


func _physics_process(_delta: float) -> void:
		if player.global_position.y > FALL_LIMIT:
				on_player_fell()

func on_player_fell():
		hud.current_health -= 1
		if hud.current_health <= 0:
				hud.current_health = hud.max_health   # игра окончена, начинаем заново
		respawn()

func respawn():
		player.velocity = Vector2.ZERO
		player.global_position = current_level.get_node("Spawn").global_position
		if current_level.has_method("reset"):
				current_level.reset()
				
				
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = player_scene.instantiate()
	add_child(player)
	menu.update_levels(levels.keys())
	load_level(levels.keys()[0])
	menu.level_changed.connect(load_level)
	load_settings()
	
func load_level(name):
	if current_level:
		current_level.queue_free()
	current_level = levels[name].instantiate()
	world.add_child(current_level)
	player.global_position = current_level.get_node("Spawn").global_position
	var camera: Camera2D = player.get_node("Camera2D")
	match name:
		"Training": camera.enabled = false
		"Infinity":
			camera.enabled = true
			camera.limit_left = 0
			camera.limit_bottom = 648
			camera.limit_top = 0
			current_level.camera = camera 
			current_level.player = player
			

func pause():
	if not menu.visible:
		get_tree().paused = true
		menu.visible = true
	else:
		get_tree().paused = false
		menu.visible = false
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		pause()

func save_settings():
	var config = ConfigFile.new()
	var settings = menu.get_settings()
	for key in settings:
		config.set_value("general", key, settings[key])
		config.save("user://dude.cfg")
	
func load_settings():
	var config = ConfigFile.new()
	var error = config.load("user://dude.cfg")
	var settings: Dictionary = {}
	if error == OK:
		for key in config.get_section_keys("general"):
			settings[key] = config.get_value("general", key, 1.0)
	menu.load_settings(settings)
