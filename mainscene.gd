extends Node3D

@onready var moving_floor: CollisionShape3D = $StaticBody3D/MovingFloor

func _physics_process(delta: float) -> void:
	#moving_floor.global_position.y += 5 * delta 
	pass
