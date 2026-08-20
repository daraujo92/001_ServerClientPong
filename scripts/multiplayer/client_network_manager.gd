extends Node

const IP_ADDRESS: String = "127.0.0.1"
const  PORT: int = 7777

@onready var game: Node2D = $"../Game"

@onready var paddle_left: Paddle = $"../Game/PaddleLeft"
@onready var paddle_right: Paddle = $"../Game/PaddleRight"
@onready var ball: CharacterBody2D = $"../Game/Ball"


var local_player_number: int = 0
var is_connected_to_server: bool = false

func _ready() -> void:
	start_client(IP_ADDRESS, PORT)

func start_client(address: String, port: int) -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(address, port)
	if error != OK:
		push_error("[CLIENT] Failed to start client. Error: %s" % error)
		return
		
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	multiplayer.multiplayer_peer = peer
	
@rpc("authority", "call_remote", "reliable")
func assign_player(player_number: int) -> void:
	var peer_id: int = multiplayer.get_unique_id()
	local_player_number = player_number
	print("[CLIENT:%d] Assigned Player %d." % [peer_id, player_number])
	
	get_window().title = "Player %d" % local_player_number

func send_ready() -> void:
	player_ready.rpc_id(1)

@rpc("any_peer", "call_remote", "reliable")
func player_ready() -> void:
	pass
	
func send_direction(direction: float) -> void:
	if not is_connected_to_server:
		return
		
	submit_direction.rpc_id(1, direction)

@rpc("any_peer", "call_remote", "unreliable_ordered")
func submit_direction(_direction: float) -> void:
	pass

@rpc("authority", "call_remote", "unreliable_ordered")
func update_paddles(p1_y: float, p2_y: float) -> void:
	paddle_left.position.y = p1_y
	paddle_right.position.y = p2_y

@rpc("authority", "call_remote", "unreliable_ordered")
func update_ball(new_position: Vector2) -> void:
	ball.position = new_position

@rpc("authority", "call_remote", "reliable")
func update_score(score_p1: int, score_p2: int) -> void:
	game.score_p1 = score_p1
	game.score_p2 = score_p2
	
	game.show_ready_button()
	
func _on_connected_to_server() -> void:
	var peer_id: int = multiplayer.get_unique_id()
	is_connected_to_server = true
	print("[CLIENT:%d] Connected to server." % peer_id)

func _on_server_disconnected() -> void:
	var peer_id: int = multiplayer.get_unique_id()
	is_connected_to_server = false
	print("[CLIENT:%d] Disconnected from server." % peer_id)
