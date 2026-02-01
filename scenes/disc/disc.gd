extends Area2D

const PLAYER = preload("res://scenes/player/player.tscn")

const SPEED: int = 400
var x_direction: int = 1

func _physics_process(delta: float) -> void:
	#if PLAYER.flip_h == false:
	#	x_direction = 1
	#else:
	#	x_direction = -1
		
	position.x += SPEED * x_direction * delta
	
func _on_body_entered(body: CharacterBody2D) -> void:
	if body.is_in_group("Enemy"):
		body.queue_free() # Destroy the enemy

	if not body.is_in_group("Player"):
		queue_free() # Destroy the disc if the body isn't the player


func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
