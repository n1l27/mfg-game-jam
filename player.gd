extends CharacterBody3D

@onready var camera_node: Node3D = $CameraNode
@onready var camera_3d: Camera3D = $CameraNode/Camera3D

@export var speed = 5


func _physics_process(delta: float) -> void:
	var direction = Vector3.ZERO
	
	
	
	camera_3d.global_position = lerp(camera_3d.global_position, Vector3(camera_node.global_position.x,camera_node.global_position.y + 4.5,camera_node.global_position.z + 3.0),4 * delta)
	
	
	if Input.is_action_pressed("right"):
		direction.x += 1
	if Input.is_action_pressed("left"):
		direction.x -= 1
	if Input.is_action_pressed("up"):
		direction.z -= 1
	if Input.is_action_pressed("down"):
		direction.z += 1
		
		
	if direction != Vector3.ZERO:
		direction = direction.normalized()
		
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	if not is_on_floor():
		velocity.y = move_toward(velocity.y , -10 , 30 * delta)
	else:
		velocity.y = move_toward(velocity.y , 0 , 30 * delta)
	

	
	move_and_slide()
