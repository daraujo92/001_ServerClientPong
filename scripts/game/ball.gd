class_name Ball
extends CharacterBody2D

@export var initial_speed: float = 100.0
var speed: float

var direction: Vector2

func _ready() -> void:
	#return
	speed = initial_speed
	
	reset_ball(0)
	#direction = Vector2([-1, 1].pick_random(), randf_range(-0.5, 0.5)).normalized()
	#direction = Vector2(1, 0.99).normalized()
	#velocity = direction * speed

func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	
	var collision: KinematicCollision2D  = move_and_collide(velocity * delta)
	position.y = clamp(position.y, 10, 530)
	if collision:
		var normal: Vector2 = collision.get_normal()
		var collider: Object = collision.get_collider()
		if collider is Paddle:
			_bounce_from_paddle(collider, normal)
		else:
			velocity = velocity.bounce(normal)

func _bounce_from_paddle(paddle: Paddle, normal: Vector2) -> void:
	if abs(normal.y) > abs(normal.x):
		velocity = velocity.bounce(normal)
		return
	# Calculate how how or low is the ball in comparison to the center of the paddle
	var offset_y: float = global_position.y - paddle.global_position.y
	#  Whats the size of the paddle
	var paddle_height: float = paddle.body.size.y
	# The Value between 0-1 (or -1) for that offset
	var normalized_offset_y: float = clamp(offset_y / (paddle_height / 2), -1.0, 1.0)
	
	var max_inclination_y: float = 0.90
	#print(offset_y)
	#print("normalized_offset_y ", normalized_offset_y)
	#
	#print("before: ", direction)
	#direction.x *= -1
	direction.y = normalized_offset_y * max_inclination_y
	
	#TODO: Create a part of the function to deal with the ball beaing on top of the paddle (comnpare positions?)
	
	direction.x = (1 - abs(direction.y)) * -sign(direction.x)
	
	#(-1 * sign(direction.x)) - direction.y
	
	#print("before: ", direction)
	direction = direction.normalized()
	#print("after: ", direction)
	
	speed += 10
	
	velocity = direction * speed

func start() -> void:
	velocity = direction * speed
	
func reset_ball(last_point_by: int = 0):
	speed = initial_speed
	position = Vector2(960.0 / 2.0, 540.0 /2.0)
	velocity = Vector2.ZERO
	
	match last_point_by:
		0:
			direction = Vector2([-1, 1].pick_random(), 0).normalized()
		1:
			direction = Vector2(-1, 0).normalized()
		2:
			direction = Vector2(1, 0).normalized()
		
	
