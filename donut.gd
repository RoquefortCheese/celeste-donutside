extends Node3D
class_name Donut

const spinspeed = 0.125

var alldelta: float

func _process(delta: float) -> void:
	alldelta = delta
	spin()

func spin() -> void:
	rotation.y += TAU * spinspeed * alldelta
