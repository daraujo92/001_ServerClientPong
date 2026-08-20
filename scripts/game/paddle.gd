class_name Paddle
extends AnimatableBody2D

@export var paddle_number: int
@export var speed: float = 450.0

@onready var body: ColorRect = $Body
@onready var network_manager: Node = $"../../NetworkManager"

var direction: float = 0.0

func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return
		
	else:
		position.y += direction * speed * delta
		position.y = clamp(position.y, body.size.y / 2, 540 - body.size.y / 2)
