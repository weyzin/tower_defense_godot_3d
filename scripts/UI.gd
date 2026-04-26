extends CanvasLayer
class_name GameUI

signal defender_type_selected(defender_type: String)
signal restart_requested

const BalanceData = preload("res://scripts/Balance.gd")

@onready var energy_label: Label = $Root/TopBar/EnergyLabel
@onready var lives_label: Label = $Root/TopBar/LivesLabel
@onready var wave_label: Label = $Root/TopBar/WaveLabel
@onready var status_label: Label = $Root/StatusLabel
@onready var top_bar: Panel = $Root/TopBar
@onready var defender_panel: Panel = $Root/DefenderPanel
@onready var basic_button: Button = $Root/DefenderPanel/BasicButton
@onready var tank_button: Button = $Root/DefenderPanel/TankButton
@onready var message_panel: Panel = $Root/MessagePanel
@onready var message_label: Label = $Root/MessagePanel/MessageLabel
@onready var restart_button: Button = $Root/MessagePanel/RestartButton

func _ready() -> void:
	_apply_visual_style()
	basic_button.text = "Nave Laser\n%d energia" % BalanceData.BASIC_DEFENDER_COST
	tank_button.text = "Nave Escudo\n%d energia" % BalanceData.TANK_DEFENDER_COST
	basic_button.pressed.connect(_on_basic_button_pressed)
	tank_button.pressed.connect(_on_tank_button_pressed)
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	message_panel.visible = false
	set_selected_defender("basic")

func update_energy(value: int) -> void:
	energy_label.text = "Energia: %d" % value

func update_lives(value: int) -> void:
	lives_label.text = "Vida: %d" % value

func update_wave(current: int, total: int) -> void:
	wave_label.text = "Onda: %d/%d" % [current, total]

func set_selected_defender(defender_type: String) -> void:
	basic_button.button_pressed = defender_type == "basic"
	tank_button.button_pressed = defender_type == "tank"
	status_label.text = "Selecionado: Nave Laser" if defender_type == "basic" else "Selecionado: Nave Escudo"

func show_status(message: String) -> void:
	status_label.text = message

func show_end_message(message: String) -> void:
	message_label.text = message
	message_panel.visible = true

func _on_basic_button_pressed() -> void:
	defender_type_selected.emit("basic")

func _on_tank_button_pressed() -> void:
	defender_type_selected.emit("tank")

func _apply_visual_style() -> void:
	top_bar.add_theme_stylebox_override("panel", _panel_style(Color(0.03, 0.05, 0.13, 0.96), Color(0.15, 0.76, 1.0), 6, 2))
	defender_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.05, 0.12, 0.96), Color(0.49, 0.24, 0.91), 6, 2))
	message_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.05, 0.12, 0.98), Color(0.15, 0.76, 1.0), 8, 2))

	_style_button(basic_button, Color(0.08, 0.13, 0.34), Color(0.12, 0.24, 0.58), Color(0.08, 0.5, 0.86))
	_style_button(tank_button, Color(0.19, 0.12, 0.36), Color(0.34, 0.18, 0.56), Color(0.6, 0.33, 0.9))
	_style_button(restart_button, Color(0.08, 0.2, 0.28), Color(0.12, 0.32, 0.42), Color(0.08, 0.5, 0.6))

	_style_label(energy_label, 17)
	_style_label(lives_label, 17)
	_style_label(wave_label, 17)
	_style_label(status_label, 17)
	_style_label(message_label, 20)

func _style_button(button: Button, normal_color: Color, hover_color: Color, pressed_color: Color) -> void:
	button.add_theme_stylebox_override("normal", _panel_style(normal_color, Color(0.06, 0.08, 0.08), 6, 1))
	button.add_theme_stylebox_override("hover", _panel_style(hover_color, Color(0.72, 0.82, 0.66), 6, 2))
	button.add_theme_stylebox_override("pressed", _panel_style(pressed_color, Color(0.94, 0.87, 0.44), 6, 2))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", Color(0.96, 0.97, 0.91))
	button.add_theme_color_override("font_pressed_color", Color(1.0, 0.96, 0.72))
	button.add_theme_font_size_override("font_size", 16)

func _style_label(label: Label, font_size: int) -> void:
	label.add_theme_color_override("font_color", Color(0.94, 0.96, 0.9))
	label.add_theme_font_size_override("font_size", font_size)

func _panel_style(bg_color: Color, border_color: Color, radius: int, border_width: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border_width)
	return style
