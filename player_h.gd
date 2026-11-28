extends CharacterBody2D

const SPEED := 70.0
const ACCEL := 900.0

var frozen := false
var light_dir := Vector2.DOWN


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		return
	var dir := Input.get_vector("left", "right", "up", "down")
	if dir != Vector2.ZERO:
		light_dir = dir
		velocity = velocity.move_toward(dir * SPEED, ACCEL * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, ACCEL * delta)
	move_and_slide()
