extends Area2D
class_name Enemy

signal died(enemy: Enemy)
signal reached_left(enemy: Enemy)

const BalanceData = preload("res://scripts/Balance.gd")

var row := 0
var max_health := BalanceData.BASIC_ENEMY_HEALTH
var health := BalanceData.BASIC_ENEMY_HEALTH
var speed := BalanceData.BASIC_ENEMY_SPEED
var damage := BalanceData.BASIC_ENEMY_DAMAGE
var attack_cooldown := BalanceData.BASIC_ENEMY_ATTACK_COOLDOWN
var attack_timer := 0.0
var left_limit_x := 0.0
var game_manager

@onready var body: ColorRect = $Body
@onready var health_fill: ColorRect = $HealthBack/HealthFill

func setup(new_row: int, manager: Node, leak_x: float) -> void:
	row = new_row
	game_manager = manager
	left_limit_x = leak_x

func _ready() -> void:
	_configure_stats()
	health = max_health
	_update_health_bar()

func _physics_process(delta: float) -> void:
	if game_manager == null:
		return

	var blocker: Defender = game_manager.get_blocking_defender(row, global_position.x) as Defender
	if blocker != null:
		attack_timer -= delta
		if attack_timer <= 0.0:
			blocker.take_damage(damage)
			attack_timer = attack_cooldown
	else:
		global_position.x -= speed * delta
		attack_timer = minf(attack_timer, attack_cooldown * 0.5)

	if global_position.x <= left_limit_x:
		reached_left.emit(self)
		queue_free()

func take_damage(amount: int) -> void:
	health -= amount
	_update_health_bar()

	if health <= 0:
		died.emit(self)
		queue_free()

func _configure_stats() -> void:
	max_health = BalanceData.BASIC_ENEMY_HEALTH
	speed = BalanceData.BASIC_ENEMY_SPEED
	damage = BalanceData.BASIC_ENEMY_DAMAGE
	attack_cooldown = BalanceData.BASIC_ENEMY_ATTACK_COOLDOWN
	if body != null:
		body.color = Color(0.77, 0.2, 0.2, 1.0)

func _update_health_bar() -> void:
	if health_fill == null:
		return

	var ratio: float = clampf(float(health) / float(max_health), 0.0, 1.0)
	health_fill.size.x = 52.0 * ratio
