extends Node

@onready var network_manager: Node = $NetworkManager
@onready var game: Node2D = $Game

func _ready() -> void:
	network_manager.game_start_requested.connect(game.start_round)
	game.ready_button.hide()
