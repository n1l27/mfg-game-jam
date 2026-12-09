extends CharacterBody3D

@onready var camera_node: Node3D = $CameraNode
@onready var camera_3d: Camera3D = $CameraNode/Camera3D

@onready var head: Node3D = $head
@onready var cam: Camera3D = $head/Camera3D

@onready var ray_cast_3d: RayCast3D = $head/Camera3D/RayCast3D

const PHYSICS_BOX = preload("uid://di5krlfgcd8ui")
const EFFECT_BOX = preload("uid://btj25r1ijojs8")

@onready var mainscene: Node3D = $".."

@export var speed = 15

@onready var cargo_static_body_3d: StaticBody3D = $"../CargoStaticBody3D"



var carrying = false

var CarryObject = []

var boxes = []
var BoxCount = 0

var CurrentMoney = 0

@onready var money_label: Label = $CanvasLayer/MoneyLabel
func changetext():
	
	money_label.text = str(GlobalScript.money,"$")
	
	money_label.add_theme_color_override("font_color",Color.LIME_GREEN)
	
	
	
	var tween2 = get_tree().create_tween()
	money_label.rotation = deg_to_rad(-35.0)
	tween2.set_ease(Tween.EASE_OUT)
	tween2.set_trans(Tween.TRANS_BACK)
	
	tween2.tween_property(money_label, "rotation", 0.0, 0.1)
	tween2.tween_property(money_label, "theme_override_colors/font_color", Color(0.832, 0.825, 0.819, 1.0), 0.5)

	


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			head.rotate_y(-event.relative.x * 0.01)
			cam.rotate_x(-event.relative.y * 0.01)
			
			
			
		

var directionn = Vector3.ZERO


func _physics_process(delta: float) -> void:
	
	if CurrentMoney != GlobalScript.money:
		CurrentMoney = GlobalScript.money
		changetext()
	
	global_rotation.x = 0
	global_rotation.y = 0
	global_rotation.z = 0

	var direction = Vector3.ZERO
	
	
	for Box in range(boxes.size()):
		var box = boxes[Box]
		box.global_position = Vector3(self.global_position.x,self.global_position.y + 2+Box,self.global_position.z)
		#if Box >= 0:
		#	box.global_position = lerp(box.global_position, Vector3(self.global_position.x, self.global_position.y + 2+Box, self.global_position.z), speed * delta)
		
		
	
	
	camera_3d.global_position = lerp(camera_3d.global_position, Vector3(camera_node.global_position.x,camera_node.global_position.y + 4.5,camera_node.global_position.z + 3.0),4 * delta)
	
	
	if Input.is_action_just_pressed("click"):
		if CarryObject.size() > 0:
			if carrying == true:
				var cargo = CarryObject[0]
				cargo.reparent(cargo_static_body_3d)
				CarryObject = []
				carrying = false
		if ray_cast_3d.is_colliding():
			if carrying == false:
				if ray_cast_3d.get_collider().is_in_group("cargo"):
					
					var effect = EFFECT_BOX.instantiate()
					
					
					
					carrying = true
					print("this is cargo") # godot documentation
					var target = ray_cast_3d.get_collider() # A CollisionObject3D.
					var shape_id = ray_cast_3d.get_collider_shape() # The shape index in the collider.
					var owner_id = target.shape_find_owner(shape_id) # The owner ID in the collider.
					var cargo = target.shape_owner_get_owner(owner_id)
					cargo.reparent(self)
					cargo.add_child(effect)
					#effect.global_position = cargo.global_position
					#effect.scale = -Vector3(6,3,2)
					#effect.global_rotation = cargo.global_rotation
					effect.global_position = ray_cast_3d.get_collision_point()
					effect.global_rotation = ray_cast_3d.global_rotation
					effect.scale = Vector3(0.5,0.5,0.5)
					var tween = get_tree().create_tween()
					tween.tween_property(effect, "scale", Vector3(1,1,1), 0.4)
					#tween.tween_property(effect, "scale", -Vector3(6,3,2)*1.1, 0.4)
					
					#tween.tween_property(effect, "modulate", Color.GREEN, 0.8)
					
					CarryObject.append(cargo)
						
					
					
		
	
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
	
	
	
	#velocity.x += direction.x * 20 * delta
	#velocity.z += direction.z * 20 * delta
	
	
	#velocity = clamp(velocity,Vector3(-10,-10,-10).normalized(),Vector3(10,10,10).normalized())
	
	if not is_on_floor():
		velocity.y = move_toward(velocity.y , -10 , 30 * delta)
		print("im not on the floor")
			
	else:
		velocity.y = move_toward(velocity.y , 0 , 0 * delta)
		
	move_and_slide()
		

	
	


func _on_box_detection_body_entered(body: Node3D) -> void:
	var box = body.get_child(0)
	#if box.is_in_group("box"):
	#	if boxes.size() > 1:
	#		return
		#speed += 2
		##box.global_position = Vector3(global_position.x,global_position.y+2,global_position.z)
		##boxes.append(box)
