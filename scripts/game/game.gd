extends Node2D

signal score_changed(score_p1: int, score_p2: int)

@onready var network_manager: Node = $"../NetworkManager"
@onready var ball: Ball = $Ball
@onready var score_label: Label = $CanvasLayer/Control/CenterContainer/ScoreLabel

@onready var goal_left: Area2D = $GoalLeft
@onready var goal_right: Area2D = $GoalRight
@onready var ready_button: Button = $CanvasLayer/Control/ReadyButton

var score_p1: int = 0:
	set(value):
		score_p1 = value
		update_ui()
		
var score_p2: int = 0:
	set(value):
		score_p2 = value
		update_ui()

func add_score_p1() -> void:
	if not multiplayer.is_server():
		return
		
	score_p1 += 1
	ball.reset_ball(1)
	score_changed.emit(score_p1, score_p2)
	
func add_score_p2() -> void:
	if not multiplayer.is_server():
		return
		
	score_p2 += 1
	ball.reset_ball(2)
	score_changed.emit(score_p1, score_p2)
	
func update_ui() -> void:
	score_label.text = "%d - %d" % [score_p1, score_p2]

func start_round() -> void:
	if not multiplayer.is_server():
		return
		
	ball.start()

func _on_button_pressed() -> void:
	add_score_p1()

func _on_button_2_pressed() -> void:
	add_score_p2()

func _on_goal_left_body_entered(body: Node2D) -> void:
	if not multiplayer.is_server():
		return
	
	if body != ball:
		return
	
	print_debug("_on_goal_left_body_entered")
	add_score_p2()

func _on_goal_right_body_entered(body: Node2D) -> void:
	if not multiplayer.is_server():
		return
	
	print_debug("_on_goal_right_body_entered", body)
	if body != ball:
		return
	
	add_score_p1()

func show_ready_button() -> void:
	ready_button.show()

func hide_test_buttons() -> void:
	$CanvasLayer/Control/Button.hide()
	$CanvasLayer/Control/Button2.hide()

func _on_ready_button_pressed() -> void:
	if multiplayer.is_server():
		return
	
	network_manager.send_ready()
	ready_button.hide()
