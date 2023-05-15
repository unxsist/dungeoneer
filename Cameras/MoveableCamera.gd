extends Camera2D

# Set your desired movement speed (in pixels per second)
@export var move_speed = 300

func _process(delta):
	var direction = Vector2()

	# Check for input and set direction accordingly
	if Input.is_action_pressed("camera_right"):
		direction.x += 1
	if Input.is_action_pressed("camera_left"):
		direction.x -= 1
	if Input.is_action_pressed("camera_down"):
		direction.y += 1
	if Input.is_action_pressed("camera_up"):
		direction.y -= 1

	# Normalize direction vector to avoid faster diagonal movement
	if direction.length() > 0:
		direction = direction.normalized()

	# Move the camera
	position += direction * move_speed * delta
