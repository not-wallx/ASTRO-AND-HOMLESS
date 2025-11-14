extends CharacterBody2D

@export var speed: float = 150
@export var jump: float = 300
@export var gravity: float = 900.0
@export var fall: float = 250

@export var dash_speed: float = 300
@export var dash_time: float = 0.3
@export var dash_cooldown: float = 1.0

@export var attack_cooldown: float = 1
@export var attack_duration: float = 0.5

var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0

var is_attacking: bool = false
var attack_timer: float = 0.0
var attack_cooldown_timer: float = 0.0

var sprite: AnimatedSprite2D
var attack_ray: RayCast2D

func _ready():
	sprite = $Sprite2D
	attack_ray = $attack

func _physics_process(delta):
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta

	if attack_cooldown_timer > 0:
		attack_cooldown_timer -= delta

	if attack_timer > 0:
		attack_timer -= delta
		velocity.x = 0
		is_attacking = true
	else:
		is_attacking = false

	if not is_on_floor() and not is_dashing and not is_attacking:
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("dash") and not is_dashing and not is_attacking and is_on_floor() and dash_cooldown_timer <= 0:
		is_dashing = true
		dash_timer = dash_time
		dash_cooldown_timer = dash_cooldown

	if is_dashing:
		dash_timer -= delta
		$CollisionShape2D.disabled = true
		if sprite.flip_h:
			velocity.x = -dash_speed
		else:
			velocity.x = dash_speed

		if dash_timer <= 0:
			is_dashing = false
			$CollisionShape2D.disabled = false
	else:
		$CollisionShape2D.disabled = false
		if not is_attacking:
			if Input.is_action_pressed("left"):
				velocity.x = -speed
				sprite.flip_h = true
				attack_ray.target_position.x = -abs(attack_ray.target_position.x)
			elif Input.is_action_pressed("right"):
				velocity.x = speed
				sprite.flip_h = false
				attack_ray.target_position.x = abs(attack_ray.target_position.x)
			else:
				velocity.x = 0

			if Input.is_action_just_pressed("up") and is_on_floor():
				velocity.y = -jump
			elif Input.is_action_just_pressed("fall"):
				velocity.y += fall

	if Input.is_action_just_pressed("attack") and not is_attacking and not is_dashing and is_on_floor() and attack_cooldown_timer <= 0:
		perform_attack()

	if is_dashing:
		sprite.play("flip")
	elif is_attacking:
		sprite.play("attack")
	elif not is_on_floor():
		sprite.play("jump")
	elif velocity.x != 0:
		sprite.play("move")
	else:
		sprite.play("idle")

	move_and_slide()

func perform_attack():
	attack_timer = attack_duration
	attack_cooldown_timer = attack_cooldown

	# فحص إذا RayCast2D أصاب العدو
	if attack_ray.is_colliding():
		var target = attack_ray.get_collider()
		if target and target.has_method("take_hit"):
			var dir = (target.global_position - global_position).normalized()
			target.take_hit(dir)
