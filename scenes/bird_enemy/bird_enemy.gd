extends CharacterBody2D

@onready var sprite = $Sprite

var player: CharacterBody2D

const SPEED: int = 50
var x_direction = 1

const patrol_height = -115
const patrol_radius = 35
var patrol_center 

var state = "patrol"

var pause_length = 30
var pause_timer = 0

var x_position_difference
var y_position_difference

var current_player_x_position
var current_player_y_position

var collider = null

var player_in_radius = false

func _ready():
	patrol_center = position.x
	sprite.play("patrol")
	player = get_tree().get_first_node_in_group("Player")

func _physics_process(_delta: float) -> void:
		
	for i in get_slide_collision_count():
		collider = get_slide_collision(i).get_collider() # Returns node we collided with
		if collider.is_in_group("Player"):
			collider.die()
			
	if player_in_radius == true:
		if state == "patrol":
			sprite.play("dive")
			dive()
	
	if state == "patrol":
		
		print("patrolling")
		current_player_x_position = player.position.x
		current_player_y_position = player.position.y
		
		sprite.play("patrol")
		
		if position.x < patrol_center - patrol_radius or position.x > patrol_center + patrol_radius:
			x_direction *= -1
			if x_direction == 1:
				sprite.flip_h = false
			else:
				sprite.flip_h = true
				
		velocity.x = SPEED * x_direction
		
	elif state == "dive":
		
		velocity.x = x_position_difference
		velocity.y = y_position_difference
		if position.y >= current_player_y_position or is_on_floor():
			state = "pause"
		
	elif state == "pause":
		
		sprite.play("pause")
		
		velocity.x = 0
		velocity.y = 0
		if pause_timer < pause_length:
			pause_timer += 1
		else:
			pause_timer = 0
			state = "return"
		
	elif state == "return":
		
		sprite.play("return")
		
		if position.y >= patrol_height:
			velocity.y = -100
		else:
			velocity.y = 0
			
		if position.x < patrol_center - patrol_radius or position.x > patrol_center + patrol_radius:
			if position.x < patrol_center:
				velocity.x = 100
			else:
				velocity.x = -100
		else:
			velocity.x = 0
			
		if velocity.x > 0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true

		if velocity.y == 0 and velocity.x == 0:
			state = "patrol"


	move_and_slide()


func _on_attack_radius_body_entered(body: CharacterBody2D) -> void:
	if body.is_in_group("Player"):
		player_in_radius = true
			
func _on_attack_radius_body_exited(body):
	if body.is_in_group("Player"):
		player_in_radius = false
		
func dive():
	print("dive ran")
	state = "dive"
	
	x_position_difference = player.position.x - position.x 
	
	if x_position_difference > 0:
		x_direction = -1
	else:
		x_direction = 1

	y_position_difference = player.position.y - position.y
	
