extends Node

var money = 0

var speed = 5

var SpeedUpgradeCost = 5

var StorageUpgrade = 0
var StorageUpgradeCost = 0

var DoorRotation = 0.5
var DoorRotationUpgradeCost = 5

var MouseSensitivity = 0.01


func AddMoney(amount):
	money += amount
	#money_label.text = str(money)
	
	#money_label.add_theme_color_override("font_color",Color.LIME_GREEN)
	#var tween = get_tree().create_tween()
	
	
	
	
