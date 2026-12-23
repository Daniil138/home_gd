extends AnimatableBody2D

var speed: float = 0.0     
var start_y: float = 0.0
var time: float = 0.0

func _ready() -> void:
		start_y = position.y

func _physics_process(delta: float) -> void:
		if speed == 0:
				return
		time += delta
		position.y = start_y + sin(time * speed) * 50
