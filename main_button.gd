extends StaticBody3D

@onready var crane_static_body_3d: StaticBody3D = $"../../CraneStaticBody3D"
@onready var area_3d: Area3D = $"../../CraneStaticBody3D/Area3D"

@onready var cargo_static_body_3d: StaticBody3D = $"../../../CargoStaticBody3D"

@onready var enabled_icon: Node3D = $"../EnabledIcon"
@onready var disabled_icon: Node3D = $"../DisabledIcon"

var cargo_boxes = []

var detecting = false

func click():
	if detecting == false:
		crane_static_body_3d.global_position.y -= 2
		if area_3d.has_overlapping_bodies():
			detecting = true
			
			disabled_icon.hide()
			enabled_icon.show()
			
			
			
			for cargo in area_3d.get_overlapping_bodies():
				if cargo.is_in_group("cargo"):
					print("this is cargo")
					var Cargo = cargo
					Cargo.reparent(crane_static_body_3d)
					
					cargo_boxes.append(Cargo)
					Cargo.global_position.y += 10
				#crane_static_body_3d.global_position.y += 1
	else:
		detecting = false
		disabled_icon.show()
		enabled_icon.hide()
		for cargo in cargo_boxes:
			cargo.reparent(cargo_static_body_3d)
		
	#queue_free()
