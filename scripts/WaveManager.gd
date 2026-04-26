extends Node
class_name WaveManager

signal wave_started(wave_number: int, total_waves: int)
signal spawn_requested(enemy_type: String, row: int)
signal all_waves_spawned

const BalanceData = preload("res://scripts/Balance.gd")

const WAVES: Array = [
	[
		{"type": "basic", "count": 3, "delay": 1.2},
	],
	[
		{"type": "basic", "count": 5, "delay": 1.0},
	],
	[
		{"type": "basic", "count": 4, "delay": 0.9},
		{"type": "fast", "count": 2, "delay": 1.1},
	],
	[
		{"type": "basic", "count": 6, "delay": 0.8},
		{"type": "fast", "count": 4, "delay": 0.9},
	],
	[
		{"type": "basic", "count": 8, "delay": 0.7},
		{"type": "fast", "count": 6, "delay": 0.75},
	],
]

var current_wave := 0
var is_running := false

func start_waves() -> void:
	if is_running:
		return

	is_running = true
	await get_tree().create_timer(1.0).timeout

	for wave_index in range(WAVES.size()):
		current_wave = wave_index + 1
		wave_started.emit(current_wave, WAVES.size())

		var wave_groups: Array = WAVES[wave_index] as Array
		for group_index in range(wave_groups.size()):
			var group: Dictionary = wave_groups[group_index] as Dictionary
			var enemy_type: String = String(group["type"])
			var enemy_count: int = int(group["count"])
			var enemy_delay: float = float(group["delay"])

			for _i in range(enemy_count):
				var row := randi_range(0, BalanceData.ROW_COUNT - 1)
				spawn_requested.emit(enemy_type, row)
				await get_tree().create_timer(enemy_delay).timeout

		if wave_index < WAVES.size() - 1:
			await get_tree().create_timer(4.0).timeout

	all_waves_spawned.emit()
