extends Node2D

const BalanceData = preload("res://scripts/Balance.gd")
const GridCellScene = preload("res://scenes/GridCell.tscn")
const DefenderScene = preload("res://scenes/Defender.tscn")
const TankDefenderScene = preload("res://scenes/TankDefender.tscn")
const EnemyScene = preload("res://scenes/Enemy.tscn")
const FastEnemyScene = preload("res://scenes/FastEnemy.tscn")
const ProjectileScene = preload("res://scenes/Projectile.tscn")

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

@onready var grid_root: Node2D = $GridCells
@onready var defenders_root: Node2D = $Defenders
@onready var enemies_root: Node2D = $Enemies
@onready var projectiles_root: Node2D = $Projectiles
@onready var ui: GameUI = $UI
@onready var wave_manager: WaveManager = $WaveManager

func _ready() -> void:
	randomize()
	projectile_limit_x = BalanceData.BOARD_ORIGIN.x + BalanceData.CELL_SIZE.x * BalanceData.COLUMN_COUNT + 180.0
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

func _input(event: InputEvent) -> void:
	if game_finished:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var local_position := get_global_mouse_position() - BalanceData.BOARD_ORIGIN
		var column := int(floor(local_position.x / BalanceData.CELL_SIZE.x))
		var row := int(floor(local_position.y / BalanceData.CELL_SIZE.y))
		if _is_inside_grid(row, column):
			_on_cell_selected(row, column)
			get_viewport().set_input_as_handled()

func get_first_enemy_in_row(row: int, shooter_x: float) -> Enemy:
	var best_enemy: Enemy = null
	var best_x := INF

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
		if enemy.row == row and abs(enemy.global_position.x - projectile_x) <= BalanceData.PROJECTILE_HIT_RADIUS:
			return enemy

	return null

func get_blocking_defender(row: int, enemy_x: float) -> Defender:
	for key in defenders_by_cell.keys():
		if key.x != row:
			continue

		var defender := defenders_by_cell[key] as Defender
		if not is_instance_valid(defender):
			continue

		var distance := enemy_x - defender.global_position.x
		if distance <= 52.0 and distance >= -20.0:
			return defender

	return null

func spawn_projectile(row: int, start_position: Vector2, damage: int) -> void:
	if game_finished:
		return

	var projectile := ProjectileScene.instantiate() as Projectile
	projectile.setup(row, damage, self)
	projectile.global_position = start_position
	projectiles_root.add_child(projectile)

func _create_grid() -> void:
	grid_cells.clear()

	for row in range(BalanceData.ROW_COUNT):
		var row_cells: Array = []
		for column in range(BalanceData.COLUMN_COUNT):
			var cell := GridCellScene.instantiate() as GridCell
			cell.setup(row, column)
			cell.position = _cell_center(row, column)
			cell.selected.connect(_on_cell_selected)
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
	var cell := grid_cells[row][column] as GridCell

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
	defender.global_position = _cell_center(row, column)
	defender.died.connect(_on_defender_died)
	defenders_root.add_child(defender)

	defenders_by_cell[key] = defender
	cell.set_occupied(true)
	energy -= cost
	ui.update_energy(energy)
	ui.show_status("Defensor colocado")

func _on_defender_died(defender: Defender) -> void:
	var key := Vector2i(defender.row, defender.column)
	defenders_by_cell.erase(key)
	if _is_inside_grid(defender.row, defender.column):
		grid_cells[defender.row][defender.column].set_occupied(false)

func _on_spawn_requested(enemy_type: String, row: int) -> void:
	if game_finished:
		return

	var enemy: Enemy
	if enemy_type == "fast":
		enemy = FastEnemyScene.instantiate() as Enemy
	else:
		enemy = EnemyScene.instantiate() as Enemy

	var leak_x := BalanceData.BOARD_ORIGIN.x - 48.0
	var spawn_x := BalanceData.BOARD_ORIGIN.x + BalanceData.CELL_SIZE.x * BalanceData.COLUMN_COUNT + 36.0
	enemy.setup(row, self, leak_x)
	enemy.global_position = Vector2(spawn_x, _cell_center(row, 0).y)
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
		ui.show_end_message("Derrota! Os inimigos atravessaram a defesa.")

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
		grid_cells[selected_cell.x][selected_cell.y].set_selected(false)

	selected_cell = Vector2i(row, column)
	grid_cells[row][column].set_selected(true)

func _cell_center(row: int, column: int) -> Vector2:
	return BalanceData.BOARD_ORIGIN + Vector2(
		BalanceData.CELL_SIZE.x * column + BalanceData.CELL_SIZE.x * 0.5,
		BalanceData.CELL_SIZE.y * row + BalanceData.CELL_SIZE.y * 0.5
	)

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
