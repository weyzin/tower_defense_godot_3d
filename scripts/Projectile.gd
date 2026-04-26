extends Node3D
class_name Projectile

const BalanceData = preload("res://scripts/Balance.gd")

var row := 0
var damage := BalanceData.PROJECTILE_DAMAGE
var speed := BalanceData.PROJECTILE_SPEED_3D
var game_manager

func setup(new_row: int, new_damage: int, manager: Node) -> void:
	row = new_row
	damage = new_damage
	game_manager = manager

func _ready() -> void:
	_build_visuals()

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

func _build_visuals() -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 8
	var orb := MeshInstance3D.new()
	orb.name = "EnergyOrb"
	orb.mesh = mesh
	orb.scale = Vector3(0.12, 0.12, 0.12)
	orb.material_override = _make_material(Color(0.7, 1.0, 1.0), Color(0.2, 0.95, 1.0), 1.2)
	add_child(orb)

	var trail_mesh := BoxMesh.new()
	trail_mesh.size = Vector3.ONE
	var trail := MeshInstance3D.new()
	trail.name = "Trail"
	trail.mesh = trail_mesh
	trail.position = Vector3(-0.16, 0.0, 0.0)
	trail.scale = Vector3(0.28, 0.035, 0.035)
	trail.material_override = _make_material(Color(0.25, 0.8, 1.0, 0.42), Color(0.25, 0.8, 1.0), 0.8)
	add_child(trail)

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
