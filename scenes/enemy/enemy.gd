extends CharacterBody2D

const SPEED: int = 50
var x_direction = 1

var collider = null

func _physics_process(_delta: float) -> void:
	for i in get_slide_collision_count():
		collider = get_slide_collision(i).get_collider() # Returns node we collided with
		if collider.is_in_group("Player"):
			collider.die()
	
	if is_on_wall():
		x_direction *= -1
		if x_direction == 1:
			$AnimatedSprite2D.flip_h = false
		else:
			$AnimatedSprite2D.flip_h = true
	
	velocity.x = SPEED * x_direction
	move_and_slide()
