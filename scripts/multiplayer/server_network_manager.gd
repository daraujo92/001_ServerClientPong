extends Node

const PORT: int = 7777
const MAX_PLAYERS: int = 2

signal game_start_requested

var players: Dictionary[int, int] = {}
var ready_players: Dictionary[int, int] = {}

@onready var game: Node2D = $"../Game"

@onready var paddle_left: Paddle = $"../Game/PaddleLeft"
@onready var paddle_right: Paddle = $"../Game/PaddleRight"
@onready var ball: Ball = $"../Game/Ball"

func _ready() -> void:
	#if OS.has_feature("dedicated_server"):
	#if OS.has_feature("dedicated_server") or "--server" in OS.get_cmdline_user_args():
	print("start server")
	start_server()
	game.score_changed.connect(send_score)

func start_server() -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_server(PORT, MAX_PLAYERS)
	if error != OK:
		push_error("[SERVER] Failed to start server. Error: %s." % error)
		return
	
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	
	multiplayer.multiplayer_peer = peer
	
	print("[SERVER] Server started on port %d." % PORT)
	
	get_window().title = "Server"
	
func _on_peer_connected(peer_id: int) -> void:
	var player_number: int = _get_available_player_number()
	if player_number == 0:
		print("[SERVER] No available player slot for peer %d." % peer_id)
		multiplayer.multiplayer_peer.disconnect_peer(peer_id)
		return
	
	players[peer_id] = player_number
	ready_players[peer_id] = false
	
	print("[SERVER] Peer connected. ID: %d." % peer_id)
	assign_player.rpc_id(peer_id, player_number)
	
func _on_peer_disconnected(peer_id: int) -> void:
	var player_number: int = players.get(peer_id, 0)
	
	if player_number != 0:
		players.erase(peer_id)
		ready_players.erase(peer_id)
	
	print("[SERVER] Peer disconnected. ID: %d. Player slot released: %d." % [peer_id, player_number])

func _get_available_player_number() -> int:
	if not 1 in players.values():
		return 1
	elif not 2 in players.values():
		return 2
	return 0

@rpc("authority", "call_remote", "reliable")
func assign_player(_player_number: int) -> void:
	pass

@rpc("any_peer", "call_remote", "reliable")
func player_ready() -> void:
	var peer_id: int = multiplayer.get_remote_sender_id()
	
	if not players.has(peer_id):
		return
	
	ready_players[peer_id] = true
	
	if _are_all_players_ready():
		game_start_requested.emit()

func _are_all_players_ready() -> bool:
	if players.size() != 2:
		return false
	
	for peer_id in players:
		if not ready_players.get(peer_id, false):
			return false
			
	return true

func reset_ready_state() -> void:
	for peer_id in ready_players:
		ready_players[peer_id] = false

@rpc("any_peer", "call_remote", "unreliable_ordered")
func submit_direction(direction: float) -> void:
	var peer_id: int = multiplayer.get_remote_sender_id()
	
	if not players.has(peer_id):
		return

	var player_number: int = players[peer_id]
	var paddle: Paddle
	if player_number == 1:
		paddle = paddle_left
	elif player_number == 2:
		paddle = paddle_right
	
	paddle.direction = clamp(direction, -1.0, 1.0)

func send_paddle_positions() -> void:
	update_paddles.rpc(
		paddle_left.position.y,
		paddle_right.position.y
		)
		
@rpc("authority", "call_remote", "unreliable_ordered")
func update_paddles(_p1_y: float, _p2_y: float) -> void:
	pass
	
func send_ball_position() -> void:
	update_ball.rpc(ball.position)

@rpc("authority", "call_remote", "unreliable_ordered")
func update_ball(_position: Vector2) -> void:
	pass

func send_score(score_p1: int, score_p2: int) -> void:
	update_score.rpc(score_p1, score_p2)
	reset_ready_state()

@rpc("authority", "call_remote", "reliable")
func update_score(_score_p1: int, _score_p2: int) -> void:
	pass

func _physics_process(_delta: float) -> void:
	send_paddle_positions()
	send_ball_position()
	
