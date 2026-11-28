extends CharacterBody2D

const SPEED_PATROL := 8.0
const SPEED_CHASE := 18.0
const GRAVITY := 980.0

var player
var frozen := false
var dir := 1.0
var chasing := false
var speed_mult := 1.0
var ignore_timer := 0.0


func _physics_process(delta: float) -> void:
	if frozen:
		return
	if ignore_timer > 0.0:
		ignore_timer -= delta
		velocity.y += GRAVITY * delta
		velocity.x = dir * SPEED_PATROL * speed_mult
		if is_on_wall():
			dir = -dir
		move_and_slide()
		return
	if player == null:
		return
	velocity.y += GRAVITY * delta
	var dx: float = player.position.x - position.x
	var same_floor: bool = absf(player.position.y - position.y) < 20.0
	chasing = same_floor and absf(dx) < 130.0 and absf(dx) > 10.0
	if chasing:
		dir = signf(dx)
	velocity.x = dir * (SPEED_CHASE if chasing else SPEED_PATROL) * speed_mult
	if is_on_wall():
		dir = -dir
		velocity.x = dir * (SPEED_CHASE if chasing else SPEED_PATROL) * speed_mult
	move_and_slide()
