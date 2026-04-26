extends Node3D
class_name Defender

signal died(defender: Defender)

const BalanceData = preload("res://scripts/Balance.gd")
const SHOOTER_TEXTURE = preload("res://assets/sprites/unit_tower_shooter.png")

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

var is_dying := false
var visual_root: Node3D
var unit_sprite: Sprite3D
var glow_mesh: MeshInstance3D
var health_fill: MeshInstance3D
var hit_tween: Tween = null
var death_tween: Tween = null

func setup(new_row: int, new_column: int, manager: Node) -> void:
	row = new_row
	column = new_column
	game_manager = manager

func _ready() -> void:
	_configure_stats()
	_build_visuals()
	health = max_health
	attack_timer = attack_cooldown * 0.35
	_update_health_bar()

func _process(delta: float) -> void:
	if is_dying or not can_shoot or game_manager == null:
		return

	attack_timer -= delta
	if attack_timer > 0.0:
		return

	var target: Enemy = game_manager.get_first_enemy_in_row(row, global_position.x) as Enemy
	if target != null:
		var muzzle_position := global_position + Vector3(0.62, BalanceData.PROJECTILE_HEIGHT_3D - global_position.y, 0.0)
		game_manager.spawn_projectile(row, muzzle_position, damage)
		attack_timer = attack_cooldown

func take_damage(amount: int) -> void:
	if is_dying:
		return

	health -= amount
	_update_health_bar()

	if health <= 0:
		_die()
	else:
		_play_damage_animation()

func _configure_stats() -> void:
	cost = BalanceData.BASIC_DEFENDER_COST
	max_health = BalanceData.BASIC_DEFENDER_HEALTH
	damage = BalanceData.BASIC_DEFENDER_DAMAGE
	attack_cooldown = BalanceData.BASIC_DEFENDER_ATTACK_COOLDOWN
	can_shoot = true

func _build_visuals() -> void:
	_create_visual_root()
	unit_sprite = _add_unit_sprite("ShooterSprite", SHOOTER_TEXTURE, Vector3(0.0, 0.46, 0.0), 0.0063)
	glow_mesh = _add_box("BaseGlow", Vector3(0.0, 0.05, 0.0), Vector3(0.92, 0.035, 0.58), _make_material(Color(0.05, 0.68, 1.0, 0.52), Color(0.0, 0.8, 1.0), 0.75))
	_create_health_bar()

func _create_visual_root() -> void:
	visual_root = Node3D.new()
	visual_root.name = "VisualRoot"
	add_child(visual_root)

func _play_damage_animation() -> void:
	_play_damage_recoil(Color(1.0, 1.0, 1.0, 1.0), Vector3(-0.14, 0.08, 0.0), Vector3(0.0, 0.0, -7.0), Vector3(1.08, 0.94, 1.08))

func _play_death_animation() -> void:
	var fragment_colors: Array[Color] = [
		Color(0.18, 0.85, 1.0),
		Color(0.86, 0.92, 0.95),
		Color(0.12, 0.34, 0.66)
	]
	_spawn_death_fragments(fragment_colors, 8, 0.78, 0.46)
	_play_death_collapse(Vector3(1.25, 0.18, 1.25), Vector3(0.0, 22.0, 0.0), 0.34)

func _play_damage_recoil(flash_color: Color, recoil_offset: Vector3, recoil_rotation: Vector3, recoil_scale: Vector3) -> void:
	if visual_root == null:
		return

	if hit_tween != null and hit_tween.is_valid():
		hit_tween.kill()

	visual_root.position = Vector3.ZERO
	visual_root.rotation_degrees = Vector3.ZERO
	visual_root.scale = Vector3.ONE
	if unit_sprite != null:
		unit_sprite.modulate = flash_color

	hit_tween = create_tween()
	hit_tween.tween_property(visual_root, "position", recoil_offset, 0.055).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	hit_tween.parallel().tween_property(visual_root, "rotation_degrees", recoil_rotation, 0.055).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	hit_tween.parallel().tween_property(visual_root, "scale", recoil_scale, 0.055).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if unit_sprite != null:
		hit_tween.parallel().tween_property(unit_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.12)
	hit_tween.tween_property(visual_root, "position", Vector3.ZERO, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hit_tween.parallel().tween_property(visual_root, "rotation_degrees", Vector3.ZERO, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hit_tween.parallel().tween_property(visual_root, "scale", Vector3.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _die() -> void:
	is_dying = true
	can_shoot = false
	died.emit(self)
	_play_death_animation()

func _play_death_collapse(target_scale: Vector3, spin_rotation: Vector3, duration: float) -> void:
	if hit_tween != null and hit_tween.is_valid():
		hit_tween.kill()
	if death_tween != null and death_tween.is_valid():
		death_tween.kill()

	death_tween = create_tween()
	death_tween.set_parallel(true)
	if visual_root != null:
		death_tween.tween_property(visual_root, "scale", target_scale, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		death_tween.tween_property(visual_root, "rotation_degrees", spin_rotation, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		death_tween.tween_property(visual_root, "position", Vector3(0.0, -0.2, 0.0), duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if unit_sprite != null:
		death_tween.tween_property(unit_sprite, "modulate", Color(1.0, 1.0, 1.0, 0.0), duration * 0.85)
	if glow_mesh != null:
		death_tween.tween_property(glow_mesh, "scale", Vector3(1.6, 0.04, 1.6), duration * 0.75)
	death_tween.chain().tween_callback(queue_free)

func _spawn_death_fragments(colors: Array[Color], count: int, radius: float, height: float) -> void:
	var fragment_tween := create_tween()
	fragment_tween.set_parallel(true)

	for index in count:
		var color: Color = colors[index % colors.size()]
		var fragment := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3.ONE
		fragment.mesh = mesh
		fragment.name = "DeathFragment"
		fragment.position = Vector3(0.0, 0.55, 0.0)
		fragment.scale = Vector3(0.09, 0.05, 0.09)
		fragment.material_override = _make_material(color, color, 0.9)
		add_child(fragment)

		var angle: float = (TAU / float(count)) * float(index)
		var target_position := Vector3(cos(angle) * radius, height + (0.05 * float(index % 3)), sin(angle) * radius)
		var target_rotation := Vector3(80.0 + float(index * 9), 30.0 + float(index * 17), 140.0 + float(index * 11))
		fragment_tween.tween_property(fragment, "position", target_position, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		fragment_tween.tween_property(fragment, "scale", Vector3.ZERO, 0.32).set_delay(0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		fragment_tween.tween_property(fragment, "rotation_degrees", target_rotation, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _add_engine_flame(node_position: Vector3, flame_color: Color, energy: float) -> void:
	_add_cylinder("EngineFlame", node_position, Vector3(0.0, 0.0, 90.0), 0.0, 0.18, 0.45, _make_material(flame_color, flame_color, energy))

func _create_health_bar() -> void:
	_add_box("HealthBack", Vector3(0.0, 1.28, 0.0), Vector3(0.82, 0.055, 0.055), _make_material(Color(0.02, 0.02, 0.04)))
	health_fill = _add_box("HealthFill", Vector3(0.0, 1.32, 0.0), Vector3(0.78, 0.05, 0.05), _make_material(Color(0.2, 1.0, 0.38), Color(0.2, 1.0, 0.38), 0.45))

func _update_health_bar() -> void:
	if health_fill == null:
		return

	var ratio: float = clampf(float(health) / float(max_health), 0.0, 1.0)
	health_fill.scale.x = 0.78 * ratio
	health_fill.position.x = -0.39 + (0.39 * ratio)

func _add_box(node_name: String, node_position: Vector3, node_scale: Vector3, material: Material, node_rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = node_position
	instance.scale = node_scale
	instance.rotation_degrees = node_rotation
	instance.material_override = material
	if visual_root != null:
		visual_root.add_child(instance)
	else:
		add_child(instance)
	return instance

func _add_sphere(node_name: String, node_position: Vector3, node_scale: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = node_position
	instance.scale = node_scale
	instance.material_override = material
	if visual_root != null:
		visual_root.add_child(instance)
	else:
		add_child(instance)
	return instance

func _add_cylinder(node_name: String, node_position: Vector3, node_rotation: Vector3, top_radius: float, bottom_radius: float, height: float, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 24
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = node_position
	instance.rotation_degrees = node_rotation
	instance.material_override = material
	if visual_root != null:
		visual_root.add_child(instance)
	else:
		add_child(instance)
	return instance

func _add_unit_sprite(node_name: String, texture: Texture2D, node_position: Vector3, pixel_size: float) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.name = node_name
	sprite.texture = texture
	sprite.pixel_size = pixel_size
	sprite.position = node_position
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	if visual_root != null:
		visual_root.add_child(sprite)
	else:
		add_child(sprite)
	return sprite

func _make_material(albedo: Color, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = albedo
	if albedo.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material
