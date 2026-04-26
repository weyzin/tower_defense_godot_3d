extends Node3D

const BalanceData = preload("res://scripts/Balance.gd")
const GridCellScene = preload("res://scenes/GridCell.tscn")
const DefenderScene = preload("res://scenes/Defender.tscn")
const TankDefenderScene = preload("res://scenes/TankDefender.tscn")
const EnemyScene = preload("res://scenes/Enemy.tscn")
const FastEnemyScene = preload("res://scenes/FastEnemy.tscn")
const ProjectileScene = preload("res://scenes/Projectile.tscn")
const SPACE_TEXTURE = preload("res://assets/sprites/space_background.png")

var energy := BalanceData.STARTING_ENERGY
var lives := BalanceData.STARTING_LIVES
var selected_defender_type := "basic"
var selected_cell := Vector2i(-1, -1)
var energy_timer := 0.0
var waves_finished_spawning := false
var game_finished := false
var projectile_limit_x := 0.0

var grid_cells: Array = []
var defenders_by_cell: Dictionary = {}
var enemies: Array[Enemy] = []

@onready var stage_root: Node3D = $Stage
@onready var grid_root: Node3D = $GridCells
@onready var defenders_root: Node3D = $Defenders
@onready var enemies_root: Node3D = $Enemies
@onready var projectiles_root: Node3D = $Projectiles
@onready var camera: Camera3D = $Camera3D
@onready var ui: GameUI = $UI
@onready var wave_manager: WaveManager = $WaveManager

func _ready() -> void:
	randomize()
	projectile_limit_x = _board_right_x() + BalanceData.PROJECTILE_LIMIT_OFFSET_X_3D
	_configure_camera()
	_create_space_stage()
	_create_grid()
	_connect_ui()
	_connect_waves()
	_refresh_ui()
	wave_manager.start_waves()

func _process(delta: float) -> void:
	if game_finished:
		return

	energy_timer += delta
	if energy_timer >= BalanceData.ENERGY_GAIN_INTERVAL:
		energy_timer = 0.0
		energy += BalanceData.ENERGY_GAIN_AMOUNT
		ui.update_energy(energy)

	_cleanup_enemy_list()
	_check_victory()

func _unhandled_input(event: InputEvent) -> void:
	if game_finished:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var cell := _cell_from_screen(event.position)
		if _is_inside_grid(cell.x, cell.y):
			_on_cell_selected(cell.x, cell.y)
			get_viewport().set_input_as_handled()

func get_first_enemy_in_row(row: int, shooter_x: float) -> Enemy:
	var best_enemy: Enemy = null
	var best_x: float = INF

	for enemy in enemies:
		if not _is_valid_enemy(enemy):
			continue
		if enemy.row != row or enemy.global_position.x <= shooter_x:
			continue
		if enemy.global_position.x < best_x:
			best_x = enemy.global_position.x
			best_enemy = enemy

	return best_enemy

func get_projectile_hit_enemy(row: int, projectile_x: float) -> Enemy:
	for enemy in enemies:
		if not _is_valid_enemy(enemy):
			continue
		if enemy.row == row and absf(enemy.global_position.x - projectile_x) <= BalanceData.PROJECTILE_HIT_RADIUS_3D:
			return enemy

	return null

func get_blocking_defender(row: int, enemy_x: float) -> Defender:
	for key in defenders_by_cell.keys():
		var cell_key: Vector2i = key as Vector2i
		if cell_key.x != row:
			continue

		var defender: Defender = defenders_by_cell[cell_key] as Defender
		if not is_instance_valid(defender):
			continue

		var distance := enemy_x - defender.global_position.x
		if distance <= BalanceData.ENEMY_BLOCK_DISTANCE_3D and distance >= -0.25:
			return defender

	return null

func spawn_projectile(row: int, start_position: Vector3, damage: int) -> void:
	if game_finished:
		return

	var projectile := ProjectileScene.instantiate() as Projectile
	projectile.setup(row, damage, self)
	projectile.global_position = start_position
	projectiles_root.add_child(projectile)

func _configure_camera() -> void:
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13.2
	var board_focus := _board_center(0.0)
	var camera_target := board_focus + Vector3(-3.05, 0.0, 0.15)
	camera.global_position = camera_target + Vector3(0.0, 7.45, 6.1)
	camera.look_at(camera_target, Vector3.UP)

func _create_space_stage() -> void:
	var background_mesh := PlaneMesh.new()
	background_mesh.size = Vector2(36.0, 24.0)

	var background_material := StandardMaterial3D.new()
	background_material.albedo_texture = SPACE_TEXTURE
	background_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	background_material.emission_enabled = true
	background_material.emission_texture = SPACE_TEXTURE
	background_material.emission_energy_multiplier = 0.35

	var background := MeshInstance3D.new()
	background.name = "SpaceBackground"
	background.mesh = background_mesh
	background.material_override = background_material
	background.position = _board_center(-0.68)
	stage_root.add_child(background)

	var board_width := _board_width()
	var board_depth := _board_depth()
	var board_center := _board_center(-0.18)
	var metal_dark := _make_material(Color(0.055, 0.065, 0.08), Color(0.04, 0.08, 0.12), 0.08)
	var metal_mid := _make_material(Color(0.18, 0.19, 0.22), Color(0.05, 0.08, 0.12), 0.08)
	var metal_edge := _make_material(Color(0.12, 0.13, 0.15), Color(0.07, 0.12, 0.17), 0.15)
	var blue_glow := _make_material(Color(0.05, 0.65, 1.0, 0.92), Color(0.0, 0.72, 1.0), 1.15)
	var red_glow := _make_material(Color(1.0, 0.17, 0.18, 0.92), Color(1.0, 0.08, 0.08), 1.15)

	_add_stage_box("PlatformUnderside", board_center + Vector3(0.0, -0.28, 0.0), Vector3(board_width + 2.4, 0.42, board_depth + 1.9), metal_dark)
	_add_stage_box("PlatformDeck", board_center + Vector3(0.0, 0.04, 0.0), Vector3(board_width + 1.35, 0.18, board_depth + 1.0), metal_mid)

	for column in range(BalanceData.COLUMN_COUNT):
		var x := BalanceData.BOARD_ORIGIN_3D.x + BalanceData.CELL_SIZE_3D * column + BalanceData.CELL_SIZE_3D * 0.5
		var top_z := BalanceData.BOARD_ORIGIN_3D.z - 0.66
		var bottom_z := BalanceData.BOARD_ORIGIN_3D.z + board_depth + 0.66
		_add_stage_box("TopHull%02d" % column, Vector3(x, 0.28, top_z), Vector3(1.28, 0.48, 0.58), metal_edge)
		_add_stage_box("BottomHull%02d" % column, Vector3(x, 0.28, bottom_z), Vector3(1.28, 0.48, 0.58), metal_edge)
		_add_stage_box("TopGlow%02d" % column, Vector3(x, 0.57, top_z + 0.24), Vector3(0.56, 0.05, 0.05), blue_glow)
		_add_stage_box("BottomGlow%02d" % column, Vector3(x, 0.57, bottom_z - 0.24), Vector3(0.56, 0.05, 0.05), blue_glow if column < 4 else red_glow)

	for row in range(BalanceData.ROW_COUNT):
		var z := BalanceData.BOARD_ORIGIN_3D.z + BalanceData.CELL_SIZE_3D * row + BalanceData.CELL_SIZE_3D * 0.5
		_add_stage_box("BlueBase%02d" % row, Vector3(BalanceData.BOARD_ORIGIN_3D.x - 0.74, 0.36, z), Vector3(0.68, 0.74, 1.25), metal_edge)
		_add_stage_box("BlueCore%02d" % row, Vector3(BalanceData.BOARD_ORIGIN_3D.x - 1.09, 0.52, z), Vector3(0.08, 0.42, 0.84), blue_glow)
		_add_stage_box("RedGate%02d" % row, Vector3(_board_right_x() + 0.74, 0.36, z), Vector3(0.68, 0.74, 1.25), metal_edge)
		_add_stage_box("RedCore%02d" % row, Vector3(_board_right_x() + 1.09, 0.52, z), Vector3(0.08, 0.42, 0.84), red_glow)

	var left_x := BalanceData.BOARD_ORIGIN_3D.x - 0.72
	var right_x := _board_right_x() + 0.72
	var top_z_corner := BalanceData.BOARD_ORIGIN_3D.z - 0.66
	var bottom_z_corner := BalanceData.BOARD_ORIGIN_3D.z + board_depth + 0.66
	_add_stage_box("CornerTopLeft", Vector3(left_x, 0.46, top_z_corner), Vector3(1.05, 0.92, 1.05), metal_edge)
	_add_stage_box("CornerBottomLeft", Vector3(left_x, 0.46, bottom_z_corner), Vector3(1.05, 0.92, 1.05), metal_edge)
	_add_stage_box("CornerTopRight", Vector3(right_x, 0.46, top_z_corner), Vector3(1.05, 0.92, 1.05), metal_edge)
	_add_stage_box("CornerBottomRight", Vector3(right_x, 0.46, bottom_z_corner), Vector3(1.05, 0.92, 1.05), metal_edge)

func _add_stage_box(node_name: String, node_position: Vector3, node_scale: Vector3, material: Material, node_rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.scale = node_scale
	instance.position = node_position
	instance.rotation_degrees = node_rotation
	instance.material_override = material
	stage_root.add_child(instance)
	return instance

func _create_grid() -> void:
	grid_cells.clear()

	for row in range(BalanceData.ROW_COUNT):
		var row_cells: Array = []
		for column in range(BalanceData.COLUMN_COUNT):
			var cell := GridCellScene.instantiate() as GridCell
			cell.setup(row, column)
			cell.position = _cell_center(row, column, 0.0)
			grid_root.add_child(cell)
			row_cells.append(cell)
		grid_cells.append(row_cells)

func _connect_ui() -> void:
	ui.defender_type_selected.connect(_on_defender_type_selected)
	ui.restart_requested.connect(_on_restart_requested)
	ui.set_selected_defender(selected_defender_type)

func _connect_waves() -> void:
	wave_manager.wave_started.connect(_on_wave_started)
	wave_manager.spawn_requested.connect(_on_spawn_requested)
	wave_manager.all_waves_spawned.connect(_on_all_waves_spawned)

func _on_defender_type_selected(defender_type: String) -> void:
	selected_defender_type = defender_type
	ui.set_selected_defender(defender_type)

func _on_cell_selected(row: int, column: int) -> void:
	if game_finished:
		return

	_set_selected_cell(row, column)
	var key := Vector2i(row, column)
	var cell: GridCell = grid_cells[row][column] as GridCell

	if defenders_by_cell.has(key):
		ui.show_status("Celula ocupada")
		cell.show_blocked_feedback()
		return

	var cost := _selected_defender_cost()
	if energy < cost:
		ui.show_status("Energia insuficiente")
		cell.show_blocked_feedback()
		return

	_place_defender(row, column, key, cell, cost)

func _place_defender(row: int, column: int, key: Vector2i, cell: GridCell, cost: int) -> void:
	var defender: Defender
	if selected_defender_type == "tank":
		defender = TankDefenderScene.instantiate() as Defender
	else:
		defender = DefenderScene.instantiate() as Defender

	defender.setup(row, column, self)
	defender.global_position = _cell_center(row, column, BalanceData.UNIT_HEIGHT_3D)
	defender.died.connect(_on_defender_died)
	defenders_root.add_child(defender)

	defenders_by_cell[key] = defender
	cell.set_occupied(true)
	energy -= cost
	ui.update_energy(energy)
	ui.show_status("Nave posicionada")

func _on_defender_died(defender: Defender) -> void:
	var key := Vector2i(defender.row, defender.column)
	defenders_by_cell.erase(key)
	if _is_inside_grid(defender.row, defender.column):
		var cell: GridCell = grid_cells[defender.row][defender.column] as GridCell
		cell.set_occupied(false)

func _on_spawn_requested(enemy_type: String, row: int) -> void:
	if game_finished:
		return

	var enemy: Enemy
	if enemy_type == "fast":
		enemy = FastEnemyScene.instantiate() as Enemy
	else:
		enemy = EnemyScene.instantiate() as Enemy

	var spawn_x := _board_right_x() + BalanceData.SPAWN_OFFSET_X_3D
	enemy.setup(row, self, BalanceData.LEAK_X_3D)
	enemy.global_position = Vector3(spawn_x, BalanceData.UNIT_HEIGHT_3D, _cell_center(row, 0, 0.0).z)
	enemy.died.connect(_on_enemy_died)
	enemy.reached_left.connect(_on_enemy_reached_left)
	enemies_root.add_child(enemy)
	enemies.append(enemy)

func _on_enemy_died(enemy: Enemy) -> void:
	enemies.erase(enemy)
	_check_victory()

func _on_enemy_reached_left(enemy: Enemy) -> void:
	enemies.erase(enemy)
	if game_finished:
		return

	lives -= 1
	ui.update_lives(lives)
	if lives <= 0:
		_end_game(false)

func _on_wave_started(wave_number: int, total_waves: int) -> void:
	ui.update_wave(wave_number, total_waves)
	ui.show_status("Onda %d iniciada" % wave_number)

func _on_all_waves_spawned() -> void:
	waves_finished_spawning = true
	_check_victory()

func _check_victory() -> void:
	if game_finished or not waves_finished_spawning:
		return

	_cleanup_enemy_list()
	if enemies.is_empty():
		_end_game(true)

func _end_game(victory: bool) -> void:
	game_finished = true
	if victory:
		ui.show_end_message("Vitoria! Voce sobreviveu a todas as ondas.")
	else:
		ui.show_end_message("Derrota! Os ETs atravessaram a defesa.")

func _on_restart_requested() -> void:
	get_tree().reload_current_scene()

func _refresh_ui() -> void:
	ui.update_energy(energy)
	ui.update_lives(lives)
	ui.update_wave(0, WaveManager.WAVES.size())

func _selected_defender_cost() -> int:
	if selected_defender_type == "tank":
		return BalanceData.TANK_DEFENDER_COST
	return BalanceData.BASIC_DEFENDER_COST

func _set_selected_cell(row: int, column: int) -> void:
	if _is_inside_grid(selected_cell.x, selected_cell.y):
		var previous_cell: GridCell = grid_cells[selected_cell.x][selected_cell.y] as GridCell
		previous_cell.set_selected(false)

	selected_cell = Vector2i(row, column)
	var current_cell: GridCell = grid_cells[row][column] as GridCell
	current_cell.set_selected(true)

func _cell_center(row: int, column: int, height: float) -> Vector3:
	return BalanceData.BOARD_ORIGIN_3D + Vector3(
		BalanceData.CELL_SIZE_3D * column + BalanceData.CELL_SIZE_3D * 0.5,
		height,
		BalanceData.CELL_SIZE_3D * row + BalanceData.CELL_SIZE_3D * 0.5
	)

func _cell_from_screen(screen_position: Vector2) -> Vector2i:
	var ray_origin := camera.project_ray_origin(screen_position)
	var ray_direction := camera.project_ray_normal(screen_position)
	var board_plane := Plane(Vector3.UP, 0.0)
	var hit: Variant = board_plane.intersects_ray(ray_origin, ray_direction)
	if not hit is Vector3:
		return Vector2i(-1, -1)

	var board_position: Vector3 = hit
	var local_x := board_position.x - BalanceData.BOARD_ORIGIN_3D.x
	var local_z := board_position.z - BalanceData.BOARD_ORIGIN_3D.z
	var column := int(floor(local_x / BalanceData.CELL_SIZE_3D))
	var row := int(floor(local_z / BalanceData.CELL_SIZE_3D))
	return Vector2i(row, column)

func _board_right_x() -> float:
	return BalanceData.BOARD_ORIGIN_3D.x + BalanceData.CELL_SIZE_3D * BalanceData.COLUMN_COUNT

func _board_width() -> float:
	return BalanceData.CELL_SIZE_3D * BalanceData.COLUMN_COUNT

func _board_depth() -> float:
	return BalanceData.CELL_SIZE_3D * BalanceData.ROW_COUNT

func _board_center(height: float = 0.0) -> Vector3:
	return BalanceData.BOARD_ORIGIN_3D + Vector3(_board_width() * 0.5, height, _board_depth() * 0.5)

func _is_inside_grid(row: int, column: int) -> bool:
	return row >= 0 and row < BalanceData.ROW_COUNT and column >= 0 and column < BalanceData.COLUMN_COUNT

func _cleanup_enemy_list() -> void:
	var alive_enemies: Array[Enemy] = []
	for enemy in enemies:
		if _is_valid_enemy(enemy):
			alive_enemies.append(enemy)
	enemies = alive_enemies

func _is_valid_enemy(enemy: Enemy) -> bool:
	return enemy != null and is_instance_valid(enemy) and not enemy.is_queued_for_deletion()

func _make_material(albedo: Color, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = albedo
	material.metallic = 0.48
	material.roughness = 0.32
	if albedo.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material
