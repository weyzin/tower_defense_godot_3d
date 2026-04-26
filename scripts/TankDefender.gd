extends Defender
class_name TankDefender

func _configure_stats() -> void:
	cost = BalanceData.TANK_DEFENDER_COST
	max_health = BalanceData.TANK_DEFENDER_HEALTH
	damage = 0
	attack_cooldown = 999.0
	can_shoot = false
	if body != null:
		body.color = Color(0.84, 0.63, 0.22, 1.0)
