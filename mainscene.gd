extends Node3D

@onready var moving_floor: CollisionShape3D = $StaticBody3D/MovingFloor
@onready var plane_door: Node3D = $planeDoor
@onready var player: CharacterBody3D = $player

@onready var Boxes: Node3D = $boxes

var DoorOpen = false

var rng = RandomNumberGenerator.new()

func _physics_process(delta: float) -> void:
	#moving_floor.global_position.y += 2 * delta
	
	if Input.is_action_just_pressed("jump"):
		#get_tree().reload_current_scene()
		if DoorOpen == false:
			DoorOpen = true
		else:
			DoorOpen = false
	
	if DoorOpen == true:
		plane_door.global_rotation.x = move_toward(plane_door.global_rotation.x, deg_to_rad(120), 0.5 * delta)
		player.global_position.z = move_toward(player.global_position.z, player.global_position.z + 5, 3 * delta)
	else:
		plane_door.global_rotation.x = move_toward(plane_door.global_rotation.x, deg_to_rad(0), 2 * delta)


func _on_timer_timeout() -> void:
	var boxes = Boxes.get_children()
	
	if DoorOpen == true:
		for box in boxes:
			box.global_position.z += randf_range(0.5,1)
