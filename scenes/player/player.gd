extends CharacterBody2D

const DISC = preload("res://scenes/disc/disc.tscn")

const SPEED: int = 200
const JUMP_POWER: int = -300
var x_direction: int = 0

var dead = false

const DELAY_TILL_RESTART: float = 1.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if dead == false:
		if Input.is_action_pressed("Left"): # Returns true if pressing left arrow key
			x_direction = -1
			$AnimatedSprite2D.flip_h = true
		elif Input.is_action_pressed("Right"): # You can probably guess what this does
			x_direction = 1
			$AnimatedSprite2D.flip_h = false
		else:
			x_direction = 0

		if Input.is_action_pressed("Shoot") and $DiscCooldown.is_stopped():
			$DiscCooldown.start() # Restart it
			var new_disc: Area2D = DISC.instantiate() # Instanciate new disc scene
			new_disc.position = position # Set the position to the player's
			
			if $AnimatedSprite2D.flip_h == true: # Check what way the player is facing
				new_disc.x_direction = -1
			else:
				new_disc.x_direction = 1
				
			get_tree().current_scene.add_child(new_disc) # Add it to the scene

		if Input.is_action_just_pressed("Jump") and is_on_floor():
			velocity.y += JUMP_POWER

		velocity.x = SPEED * x_direction
		
		if is_on_floor():
			if x_direction != 0:
				$AnimatedSprite2D.play("run")
			elif x_direction == 0 and velocity.y == 0:
				$AnimatedSprite2D.play("idle")
		elif not is_on_floor(): 
			if velocity.y > 0:
				$AnimatedSprite2D.play("fall")
			elif velocity.y < 0:
				$AnimatedSprite2D.play("jump")
		
	move_and_slide()


func die():
	velocity = Vector2.ZERO
	dead = true
	$CollisionShape2D.set_deferred("disabled", true)
	$AnimatedSprite2D.flip_v = true
	$AnimatedSprite2D.play("death")
	
	var tree = get_tree()

	Engine.time_scale = 0.5
	await get_tree().create_timer(DELAY_TILL_RESTART).timeout
	Engine.time_scale = 1
	tree.change_scene_to_file("res://scenes/world/world.tscn")
