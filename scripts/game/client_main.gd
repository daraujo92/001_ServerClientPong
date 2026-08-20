extends Node

@onready var network_manager: Node = $NetworkManager
@onready var game: Node2D = $Game
	
func _ready() -> void:
	game.hide_test_buttons()
	
func _physics_process(_delta: float) -> void:
	var direction: float = Input.get_axis("move_up", "move_down")
	network_manager.send_direction(direction)
