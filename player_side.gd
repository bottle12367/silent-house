extends CharacterBody2D

const Settings := preload("res://settings.gd")

const SPEED := 100.0
const RUN_MULT := 1.65
const CROUCH_MULT := 0.45
const ACCEL := 900.0
const GRAVITY := 980.0
const JUMP := -260.0

var frozen := false
var facing := 1.0
var spawn := Vector2.ZERO
var stamina := 1.0
var running := false
var crouching := false
var _sprite: Sprite2D
var _bob := 0.0


func _ready() -> void:
	spawn = position
	_sprite = get_node_or_null("Sprite2D") as Sprite2D


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		crouching = false
		running = false
		return
	var dir := Input.get_axis("left", "right")
	running = Input.is_action_pressed("run") and dir != 0.0 and stamina > 0.02
	crouching = Input.is_action_pressed("crouch") and not running
	if running:
		stamina = maxf(stamina - delta * (0.27 if Settings.skin == 1 else 0.34), 0.0)
	else:
		stamina = minf(stamina + delta * 0.22, 1.0)
	var speed := SPEED
	if running:
		speed *= RUN_MULT * (1.15 if Settings.skin == 1 else 1.0)
	elif crouching:
		speed *= CROUCH_MULT
	if dir != 0.0:
		facing = signf(dir)
		velocity.x = move_toward(velocity.x, dir * speed, ACCEL * delta)
		if _sprite:
			_sprite.flip_h = facing < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, ACCEL * delta * 1.5)
	velocity.y += GRAVITY * delta
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = JUMP
	if is_on_floor() and absf(velocity.x) > 10.0:
		_bob += delta * 10.0
	else:
		_bob = 0.0
	if _sprite:
		_sprite.position.y = -1.0 if sin(_bob) > 0.6 else 0.0
		_sprite.scale.y = 0.82 if crouching else 1.0
	move_and_slide()
