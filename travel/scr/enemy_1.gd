extends CharacterBody2D

@export var shoot_range: float = 300.0
@export var shoot_cooldown: float = 2.0
@export var arrow_scene = load("res://sce/arrow.tscn") as PackedScene
@export var arrow_speed: float = 400.0
@export var knockback_force: float = 200
@export var combo_reset_time: float = 1.5
@export var gravity: float = 900.0

var player: CharacterBody2D
var sprite: AnimatedSprite2D
var can_shoot: bool = true
var original_pos2d_x: float

# عداد الضربات
var combo_step: int = 0
var combo_timer: float = 0.0

func _ready():
	sprite = $Sprite2D
	player = get_tree().get_root().find_child("Player", true, false)
	original_pos2d_x = $Position2D.position.x
	sprite.play("idle")

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y  = 0

	if player and is_instance_valid(player):
		var distance = global_position.distance_to(player.global_position)

		# قلب الوجه حسب اللاعب
		if player.global_position.x < global_position.x:
			sprite.flip_h = true
			$Position2D.position.x = -original_pos2d_x
		else:
			sprite.flip_h = false
			$Position2D.position.x = original_pos2d_x

		# إذا اللاعب قريب، هاجمه
		if distance <= shoot_range and can_shoot:
			attack_player()

	# تحديث عداد الضربات
	if combo_timer > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			combo_step = 0

	# تطبيق الدفع إذا كان في سرعة
	if velocity.length() > 0:
		move_and_slide()
		velocity = velocity.move_toward(Vector2.ZERO, delta * 500)

func attack_player():
	can_shoot = false
	sprite.play("shot")
	await get_tree().create_timer(0.5).timeout
	shoot_arrow()
	sprite.play("idle")
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true

func shoot_arrow():
	if not arrow_scene:
		return
	var arrow = arrow_scene.instantiate()
	arrow.position = $Position2D.global_position
	var dir = Vector2(1, 0) if not sprite.flip_h else Vector2(-1, 0)
	if arrow is RigidBody2D:
		arrow.linear_velocity = dir * arrow_speed
	get_parent().add_child(arrow)

# استدعاء هذه عند إصابة العدو
func take_hit(from_direction: Vector2):
	combo_step += 1
	combo_timer = combo_reset_time

	match combo_step:
		1:
			sprite.play("hit_1")
		2:
			sprite.play("hit_2")
			apply_knockback(from_direction)
			combo_step = 0  # إعادة العداد بعد الضربة الثانية

func apply_knockback(from_direction: Vector2):
	velocity = from_direction.normalized() * knockback_force
