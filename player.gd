extends CharacterBody3D

@onready var camera_node: Node3D = $CameraNode
@onready var camera_3d: Camera3D = $CameraNode/Camera3D

@onready var head: Node3D = $head
@onready var cam: Camera3D = $head/Camera3D

@onready var ray_cast_3d: RayCast3D = $head/Camera3D/RayCast3D

const PHYSICS_BOX = preload("uid://di5krlfgcd8ui")
const EFFECT_BOX = preload("uid://btj25r1ijojs8")

@onready var mainscene: Node3D = $".."

@export var speed = GlobalScript.speed

@onready var cargo_static_body_3d: StaticBody3D = $"../CargoStaticBody3D"

@onready var label_2: RichTextLabel = $CanvasLayer/Label2


@onready var screen: Node3D = $head/Camera3D/screen
@onready var label_3d: Label3D = $head/Camera3D/screen/SpeedImage/Label3D
@onready var wall_expansion_label_3d_2: Label3D = $head/Camera3D/screen/WallExpansion/WallExpansionLabel3D2

@onready var speed_image: Sprite3D = $head/Camera3D/screen/SpeedImage
@onready var wall_expansion_image: Sprite3D = $head/Camera3D/screen/WallExpansion

@onready var moving_wall_2: CollisionShape3D = $"../StaticBody3D/MovingWall2"


@onready var selected_mesh: MeshInstance3D = $head/Camera3D/screen/SelectedMesh


@onready var door_rotation_image: Sprite3D = $head/Camera3D/screen/DoorRotationImage
@onready var door_rotation_label: Label3D = $head/Camera3D/screen/DoorRotationImage/DoorRotationLabel


@onready var settings: Control = $CanvasLayer/Settings

@onready var sound_effect_1: AudioStreamPlayer = $SoundEffect1




var CanMove = true

var carrying = false
var carryingHeavy = false

var CarryObject = []

var boxes = []
var BoxCount = 0

var CurrentMoney = 0


var SelectedUpgrade = 1

var t = 0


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
		settings.hide()
		
	elif event.is_action_pressed("ui_cancel"):
		settings.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			head.rotate_y(-event.relative.x * GlobalScript.MouseSensitivity)
			cam.rotate_x(-event.relative.y * GlobalScript.MouseSensitivity)
			
			
			
		

var directionn = Vector3.ZERO

@onready var mouse_sensitivity_slider: HSlider = $CanvasLayer/Settings/MouseSensitivitySlider
@onready var label: Label = $CanvasLayer/Settings/MouseSensitivitySlider/Label

var audio = AudioServer.get_bus_index("Master")
@onready var volume_slider: HSlider = $CanvasLayer/Settings/VolumeSlider

func _physics_process(delta: float) -> void:

	
	label.text = str("MOUSE SENSITIVITY:",mouse_sensitivity_slider.value)
	GlobalScript.MouseSensitivity = mouse_sensitivity_slider.value
	
	AudioServer.set_bus_volume_db(audio, linear_to_db(volume_slider.value))
	
	
	
	t += delta
	
	
	if CurrentMoney != GlobalScript.money:
		CurrentMoney = GlobalScript.money
		changetext()
	
	global_rotation.x = 0
	global_rotation.y = 0
	global_rotation.z = 0

	var direction = Vector3.ZERO
	
	#screen stuff
	
	
	label_3d.text = str("SPEED: ", GlobalScript.speed,"  ,",GlobalScript.SpeedUpgradeCost,"$")
	wall_expansion_label_3d_2.text = str("STORAGE\nEXPANSION: ", GlobalScript.StorageUpgrade,"  ,",GlobalScript.StorageUpgradeCost,"$")
	door_rotation_label.text = str("ROTATION\n SPEED: ", GlobalScript.DoorRotation,"  ,",GlobalScript.DoorRotationUpgradeCost,"$")
	
	
	if CanMove == false:
		speed_image.position.y = (0.611 + sin(t * 2) / 80) # make it move
		
		SelectedUpgrade = clampi(SelectedUpgrade,1,3)
		if SelectedUpgrade == 1:
			
			#selected_mesh.position = Vector3(0.256,move_toward(selected_mesh.position.y,0.603,2*delta),-0.795)
			selected_mesh.position = Vector3(0.256,0.603,-0.795)
			if Input.is_action_just_pressed("click"):
				if GlobalScript.money >= GlobalScript.SpeedUpgradeCost:
					GlobalScript.AddMoney(-GlobalScript.SpeedUpgradeCost)
					GlobalScript.speed += 1
					GlobalScript.SpeedUpgradeCost += 20 
		elif SelectedUpgrade == 2:
			if Input.is_action_just_pressed("click"):
				if GlobalScript.money >= GlobalScript.DoorRotationUpgradeCost:
					GlobalScript.AddMoney(-GlobalScript.DoorRotationUpgradeCost)
					GlobalScript.DoorRotation += 0.25
					GlobalScript.DoorRotationUpgradeCost += 50
			selected_mesh.position = Vector3(0.256,0.436,-0.795) 
		elif SelectedUpgrade == 3:
			if Input.is_action_just_pressed("click"):
				if GlobalScript.money >= GlobalScript.StorageUpgradeCost:
					GlobalScript.AddMoney(-GlobalScript.StorageUpgradeCost)
					GlobalScript.StorageUpgrade += 1
					GlobalScript.StorageUpgradeCost += 5
			selected_mesh.position = Vector3(0.385,0.28,-0.795)
		screen.global_rotation.x = lerp_angle(screen.global_rotation.x,ray_cast_3d.global_rotation.x,3*delta)
		screen.global_rotation.y = lerp_angle(screen.global_rotation.y,ray_cast_3d.global_rotation.y,3*delta)
		screen.global_rotation.z = lerp_angle(screen.global_rotation.z,ray_cast_3d.global_rotation.z,3*delta)
	if Input.is_action_just_pressed("e"):
		if CanMove == true:
			
			CanMove = false
			screen.show()
			var tween = get_tree().create_tween()
			tween.set_ease(Tween.EASE_OUT)
			tween.set_trans(Tween.TRANS_CIRC)
			tween.tween_property(screen,"position",Vector3(0,-0.4,0), 1)
		else:
			CanMove = true
			var tween = get_tree().create_tween()
			tween.set_ease(Tween.EASE_OUT)
			tween.set_trans(Tween.TRANS_CIRC)
			tween.tween_property(screen,"position",Vector3(0,-0.7,0), 0.1)
			tween.tween_callback(screen.hide)
			screen.hide()
			
	
	
	for Box in range(boxes.size()):
		var box = boxes[Box]
		box.global_position = Vector3(self.global_position.x,self.global_position.y + 2+Box,self.global_position.z)
		#if Box >= 0:
		#	box.global_position = lerp(box.global_position, Vector3(self.global_position.x, self.global_position.y + 2+Box, self.global_position.z), speed * delta)
		
		
	
	
	camera_3d.global_position = lerp(camera_3d.global_position, Vector3(camera_node.global_position.x,camera_node.global_position.y + 4.5,camera_node.global_position.z + 3.0),4 * delta)
	
	
	if carrying == true:
		var cargo_mesh = CarryObject[0].get_child(0)
		cargo_mesh.global_position = lerp(cargo_mesh.global_position, CarryObject[0].global_position, (GlobalScript.speed * 2.8) * delta)
	
	if Input.is_action_just_pressed("click"):
		if CarryObject.size() > 0:
			if carrying == true:
				var cargo = CarryObject[0]
				
				sound_effect_1.play()
				
				cargo.reparent(cargo_static_body_3d)
				
				cargo.get_child(0).global_position = cargo.global_position
				
				CarryObject = []
				carrying = false
				carryingHeavy = false
				label_2.hide()
		if ray_cast_3d.is_colliding():
			
			if ray_cast_3d.get_collider().is_in_group("clickable"):
				ray_cast_3d.get_collider().click()
			
			if carrying == false:
				if ray_cast_3d.get_collider().is_in_group("cargo"):
					
					var effect = EFFECT_BOX.instantiate()
					
					sound_effect_1.play()
					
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
					
					if cargo.is_in_group("heavy"):
						carryingHeavy = true
					
					#tween.tween_property(effect, "modulate", Color.GREEN, 0.8)
					
					var cargo_mesh = cargo.get_child(0)
					cargo_mesh.top_level = true
					CarryObject.append(cargo)
					label_2.show()
					
					
					
					
		
	
	if Input.is_action_pressed("right"):
		direction.x += 1
	if Input.is_action_pressed("left"):
		direction.x -= 1
	if Input.is_action_pressed("up"):
		direction.z -= 1
	if Input.is_action_pressed("down"):
		direction.z += 1
		
		
	
	if CanMove == false:
		if Input.is_action_just_pressed("up"):
			SelectedUpgrade -= 1
		if Input.is_action_just_pressed("down"):
			SelectedUpgrade += 1
		
		
	
	if direction != Vector3.ZERO:
		direction = (head.basis * direction).normalized()
		
		
		
	if CanMove == true:
		if carryingHeavy == false:
			velocity.x = direction.x * GlobalScript.speed
			velocity.z = direction.z * GlobalScript.speed
		else:
			velocity.x = direction.x * GlobalScript.speed /1.8
			velocity.z = direction.z * GlobalScript.speed /1.8
		
	else:
		velocity.x = 0
		velocity.z = 0
	
	
	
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
	pass
	#var box = body.get_child(0)
	#if box.is_in_group("box"):
	#	if boxes.size() > 1:
	#		return
		#speed += 2
		##box.global_position = Vector3(global_position.x,global_position.y+2,global_position.z)
		##boxes.append(box)
