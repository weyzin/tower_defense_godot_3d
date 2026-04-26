extends Area2D
class_name Projectile

const BalanceData = preload("res://scripts/Balance.gd")

var row := 0
var damage := BalanceData.PROJECTILE_DAMAGE
var speed := BalanceData.PROJECTILE_SPEED
var game_manager

func setup(new_row: int, new_damage: int, manager: Node) -> void:
	row = new_row
	damage = new_damage
	game_manager = manager

func _physics_process(delta: float) -> void:
	if game_manager == null:
		return

	global_position.x += speed * delta

	var enemy: Enemy = game_manager.get_projectile_hit_enemy(row, global_position.x) as Enemy
	if enemy != null:
		enemy.take_damage(damage)
		queue_free()
		return

	if global_position.x > game_manager.projectile_limit_x:
		queue_free()
