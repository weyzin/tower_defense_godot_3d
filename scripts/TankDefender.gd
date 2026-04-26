extends Defender
class_name TankDefender

const TANK_TEXTURE = preload("res://assets/sprites/unit_tower_tank.png")

func _configure_stats() -> void:
	cost = BalanceData.TANK_DEFENDER_COST
	max_health = BalanceData.TANK_DEFENDER_HEALTH
	damage = 0
	attack_cooldown = 999.0
	can_shoot = false

func _build_visuals() -> void:
	_create_visual_root()
	unit_sprite = _add_unit_sprite("TankSprite", TANK_TEXTURE, Vector3(0.0, 0.46, 0.0), 0.0064)
	glow_mesh = _add_box("BaseGlow", Vector3(0.0, 0.05, 0.0), Vector3(0.98, 0.035, 0.62), _make_material(Color(1.0, 0.55, 0.08, 0.5), Color(1.0, 0.45, 0.05), 0.7))
	_create_health_bar()

func _play_damage_animation() -> void:
	_play_damage_recoil(Color(1.0, 0.86, 0.48, 1.0), Vector3(-0.07, 0.04, 0.0), Vector3(0.0, 0.0, -3.0), Vector3(1.03, 0.88, 1.12))

func _play_death_animation() -> void:
	var fragment_colors: Array[Color] = [
		Color(1.0, 0.62, 0.12),
		Color(0.9, 0.92, 0.86),
		Color(0.25, 0.25, 0.22)
	]
	_spawn_death_fragments(fragment_colors, 12, 0.95, 0.38)
	_play_death_collapse(Vector3(1.45, 0.12, 1.45), Vector3(0.0, -16.0, 0.0), 0.42)
