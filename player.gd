extends CharacterBody3D

@onready var camera_node: Node3D = $CameraNode
@onready var camera_3d: Camera3D = $CameraNode/Camera3D

@onready var head: Node3D = $head
@onready var cam: Camera3D = $head/Camera3D


@export var speed = 8

var boxes = []
var BoxCount = 0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			head.rotate_y(-event.relative.x * 0.01)
			cam.rotate_x(-event.relative.y * 0.01)
			
			
			
		


func _physics_process(delta: float) -> void:
	var direction = Vector3.ZERO
	
	
	for Box in range(boxes.size()):
		var box = boxes[Box]
		box.global_position = Vector3(self.global_position.x,self.global_position.y + 2+Box,self.global_position.z)
		#if Box >= 0:
		#	box.global_position = lerp(box.global_position, Vector3(self.global_position.x, self.global_position.y + 2+Box, self.global_position.z), speed * delta)
		
		
	
	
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
		direction = (head.basis * direction).normalized()
		
	velocity.x = direction.x * speed 
	velocity.z = direction.z * speed 
	
	if not is_on_floor():
		velocity.y = move_toward(velocity.y , -10 , 30 * delta)
	else:
		velocity.y = move_toward(velocity.y , 0 , 0 * delta)
	

	
	move_and_slide()


func _on_box_detection_body_entered(body: Node3D) -> void:
	var box = body.get_child(0)
	if box.is_in_group("box"):
		box.global_position = Vector3(global_position.x,global_position.y+2,global_position.z)
		boxes.append(box)
