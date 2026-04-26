extends Enemy
class_name FastEnemy

func _configure_stats() -> void:
	max_health = BalanceData.FAST_ENEMY_HEALTH
	speed = BalanceData.FAST_ENEMY_SPEED
	damage = BalanceData.FAST_ENEMY_DAMAGE
	attack_cooldown = BalanceData.FAST_ENEMY_ATTACK_COOLDOWN
	if body != null:
		body.color = Color(0.82, 0.28, 0.76, 1.0)
