extends Node3D

@onready var moving_floor: CollisionShape3D = $StaticBody3D/MovingFloor
@onready var plane_door: Node3D = $planeDoor
@onready var player: CharacterBody3D = $player

@onready var Boxes: Node3D = $boxes

@onready var mainscene: Node3D = $"."
@onready var area_3d: Area3D = $Area3D

@onready var cargo_static_body_3d: StaticBody3D = $CargoStaticBody3D

@onready var moving_wall_2: CollisionShape3D = $StaticBody3D/MovingWall2

@onready var cargo_area_3d_check: Area3D = $CargoArea3DCheck

@onready var door_open: AudioStreamPlayer = $Door_Open

@onready var money_sound: AudioStreamPlayer = $MoneySound

var DoorOpen = true

var moving = false

var rng = RandomNumberGenerator.new()

const CARGO_1 = preload("uid://doejgtyxb5upw")
const CARGO_2 = preload("uid://fhuxdm86gjqj")

var Cargo_Boxes = [CARGO_1,CARGO_2]

var selling = false

func unloadplane():
	for cargo in cargo_static_body_3d.get_children():
		var unload = true
		if cargo.global_position.x > -4:
			if cargo.global_position.x < 4:
				if cargo.global_position.z < 5:
					cargo.queue_free()
					GlobalScript.AddMoney(int(5))
					selling = true
					if cargo.is_in_group("heavy"):
						GlobalScript.AddMoney(int(5))
						
					
	if selling == true:
		selling = false
		money_sound.play()
	
func reload_cargo():
	
	for n in 10:
		
		var cargo = Cargo_Boxes[randi_range(0,1)].instantiate()
		
		cargo_static_body_3d.add_child(cargo)
		
		cargo.global_position = Vector3(randi_range(-15, 15),2,randi_range(15, 50))
		

		#cargo.global_position = Vector3(randi_range(-15, 15),2,randi_range(13, 50))
		if randi_range(1, 2) == 1:
			cargo.global_rotation.y = 0
		else:
			cargo.global_rotation.y = deg_to_rad(90)
			
		
		#for existing_cargo in cargo_static_body_3d.get_children():
		#	if existing_cargo.is_in_group("cargo"):
		#		if existing_cargo.global_position.distance_to(cargo.global_position) < 0.001:
		#			print(existing_cargo.global_position.distance_to(cargo.global_position))
		#			cargo.queue_free()
	

func _ready() -> void:
	reload_cargo()


func changeRotation():
	door_open.play()
	if DoorOpen == false:
		unloadplane()
		if cargo_static_body_3d.get_child_count() < 1:
			reload_cargo()
		#var tween = get_tree().create_tween()
		#tween.tween_property(effect, "scale", Vector3(1,1,1), 0.4)
		DoorOpen = true
	else:
		DoorOpen = false


func _physics_process(delta: float) -> void:
	
	moving_wall_2.global_position = Vector3(0.0,3.0,-2.0-GlobalScript.StorageUpgrade*2)
	
	#moving_floor.global_position.y += 2 * delta
	

		
	
	if Input.is_action_just_pressed("jump"):
		if player.global_position.distance_to(plane_door.global_position) > 10:
			return
		if rad_to_deg(plane_door.global_rotation.x) < 1:
			changeRotation()
			print("1")
			print(plane_door.global_rotation.x)
		if rad_to_deg(plane_door.global_rotation.x) > 89:
			changeRotation()
			print("2")
			print(plane_door.global_rotation.x)
		#GlobalScript.AddMoney(10)
		
	
	
		#get_tree().reload_current_scene()
		##if DoorOpen == false:
		##	unloadplane()
		##	if cargo_static_body_3d.get_child_count() < 1:
		##		reload_cargo()
			#var tween = get_tree().create_tween()
			#tween.tween_property(effect, "scale", Vector3(1,1,1), 0.4)
		##	DoorOpen = true
		##else:
		##	DoorOpen = false
	
	if DoorOpen == true:
		plane_door.global_rotation.x = move_toward(plane_door.global_rotation.x, deg_to_rad(90), GlobalScript.DoorRotation * delta) #0.5
		#player.global_position.z = move_toward(player.global_position.z, player.global_position.z + 5, 3 * delta)
	else:
		plane_door.global_rotation.x = move_toward(plane_door.global_rotation.x, deg_to_rad(0), GlobalScript.DoorRotation * delta)


var count = 0

		
