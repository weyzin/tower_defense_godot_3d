extends Area2D
class_name Defender

signal died(defender: Defender)

const BalanceData = preload("res://scripts/Balance.gd")

var row := 0
var column := 0
var cost := BalanceData.BASIC_DEFENDER_COST
var max_health := BalanceData.BASIC_DEFENDER_HEALTH
var damage := BalanceData.BASIC_DEFENDER_DAMAGE
var attack_cooldown := BalanceData.BASIC_DEFENDER_ATTACK_COOLDOWN
var can_shoot := true
var health := BalanceData.BASIC_DEFENDER_HEALTH
var attack_timer := 0.0
var game_manager

@onready var body: ColorRect = $Body
@onready var health_fill: ColorRect = $HealthBack/HealthFill

func setup(new_row: int, new_column: int, manager: Node) -> void:
	row = new_row
	column = new_column
	game_manager = manager

func _ready() -> void:
	_configure_stats()
	health = max_health
	attack_timer = attack_cooldown * 0.35
	_update_health_bar()

func _process(delta: float) -> void:
	if not can_shoot or game_manager == null:
		return

	attack_timer -= delta
	if attack_timer > 0.0:
		return

	var target: Enemy = game_manager.get_first_enemy_in_row(row, global_position.x) as Enemy
	if target != null:
		game_manager.spawn_projectile(row, global_position + Vector2(38.0, -8.0), damage)
		attack_timer = attack_cooldown

func take_damage(amount: int) -> void:
	health -= amount
	_update_health_bar()

	if health <= 0:
		died.emit(self)
		queue_free()

func _configure_stats() -> void:
	cost = BalanceData.BASIC_DEFENDER_COST
	max_health = BalanceData.BASIC_DEFENDER_HEALTH
	damage = BalanceData.BASIC_DEFENDER_DAMAGE
	attack_cooldown = BalanceData.BASIC_DEFENDER_ATTACK_COOLDOWN
	can_shoot = true
	if body != null:
		body.color = Color(0.22, 0.54, 0.95, 1.0)

func _update_health_bar() -> void:
	if health_fill == null:
		return

	var ratio: float = clampf(float(health) / float(max_health), 0.0, 1.0)
	health_fill.size.x = 48.0 * ratio
