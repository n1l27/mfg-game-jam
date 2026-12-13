extends Control

@onready var cargoporter_logo: TextureRect = $CargoporterLogo


var t = 0

func _physics_process(delta: float) -> void:
	t += delta
	cargoporter_logo.rotation = sin(t*2)/15
	
	if Input.is_action_just_pressed("click"):
		hide()
