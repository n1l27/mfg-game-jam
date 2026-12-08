extends Node3D

@onready var moving_floor: CollisionShape3D = $StaticBody3D/MovingFloor
@onready var plane_door: Node3D = $planeDoor
@onready var player: CharacterBody3D = $player

@onready var Boxes: Node3D = $boxes

@onready var mainscene: Node3D = $"."
@onready var area_3d: Area3D = $Area3D

@onready var cargo_static_body_3d: StaticBody3D = $CargoStaticBody3D

var DoorOpen = true

var rng = RandomNumberGenerator.new()

const CARGO_1 = preload("uid://doejgtyxb5upw")


func unloadplane():
	for cargo in cargo_static_body_3d.get_children():
		var unload = true
		if cargo.global_position.x > -4:
			if cargo.global_position.x < 4:
				if cargo.global_position.z < 5:
					cargo.queue_free()

func _ready() -> void:
	for n in 10:
		var cargo = CARGO_1.instantiate()
		cargo_static_body_3d.add_child(cargo)
		cargo.global_position = Vector3(randi_range(-15, 15),2,randi_range(13, 50))
		if randi_range(1, 2) == 1:
			cargo.global_rotation.y = 0
		else:
			cargo.global_rotation.y = deg_to_rad(90)
		

func _physics_process(delta: float) -> void:
	
	#moving_floor.global_position.y += 2 * delta
	
	if Input.is_action_just_pressed("jump"):
		unloadplane()
		#get_tree().reload_current_scene()
		if DoorOpen == false:
			DoorOpen = true
		else:
			DoorOpen = false
	
	if DoorOpen == true:
		plane_door.global_rotation.x = move_toward(plane_door.global_rotation.x, deg_to_rad(90), 0.5 * delta)
		#player.global_position.z = move_toward(player.global_position.z, player.global_position.z + 5, 3 * delta)
	else:
		plane_door.global_rotation.x = move_toward(plane_door.global_rotation.x, deg_to_rad(0), 0.5 * delta)


var count = 0

		
