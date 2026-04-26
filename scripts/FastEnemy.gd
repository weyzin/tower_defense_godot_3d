extends Enemy
class_name FastEnemy

const ALIEN_FAST_TEXTURE = preload("res://assets/sprites/unit_alien_fast.png")

func _configure_stats() -> void:
	max_health = BalanceData.FAST_ENEMY_HEALTH
	speed = BalanceData.FAST_ENEMY_SPEED
	damage = BalanceData.FAST_ENEMY_DAMAGE
	attack_cooldown = BalanceData.FAST_ENEMY_ATTACK_COOLDOWN

func _build_visuals() -> void:
	_create_visual_root()
	unit_sprite = _add_unit_sprite("AlienFastSprite", ALIEN_FAST_TEXTURE, Vector3(0.0, 0.5, 0.0), 0.0061)
	glow_mesh = _add_box("AlienFastGlow", Vector3(0.0, 0.05, 0.0), Vector3(0.86, 0.035, 0.48), _make_material(Color(0.68, 0.2, 1.0, 0.42), Color(0.7, 0.15, 1.0), 0.75))
	_create_health_bar()

func _play_damage_animation() -> void:
	_play_damage_recoil(Color(1.0, 0.58, 1.0, 1.0), Vector3(0.2, 0.1, 0.0), Vector3(0.0, 0.0, 12.0), Vector3(1.16, 0.86, 1.04))

func _play_death_animation() -> void:
	var fragment_colors: Array[Color] = [
		Color(0.82, 0.24, 1.0),
		Color(0.35, 0.1, 0.64),
		Color(1.0, 0.5, 1.0)
	]
	_spawn_death_fragments(fragment_colors, 7, 1.08, 0.62)
	_play_death_collapse(Vector3(0.22, 0.18, 1.65), Vector3(0.0, 0.0, 72.0), 0.28)
