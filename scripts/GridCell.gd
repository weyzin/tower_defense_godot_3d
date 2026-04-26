extends Area2D
class_name GridCell

signal selected(row: int, column: int)

const BalanceData = preload("res://scripts/Balance.gd")
const TILE_SPACE_A = preload("res://assets/sprites/tile_space_a.png")
const TILE_SPACE_B = preload("res://assets/sprites/tile_space_b.png")

var row := 0
var column := 0
var occupied := false
var is_selected := false
var is_hovered := false

@onready var visual: ColorRect = $Visual
@onready var tile_sprite: Sprite2D = $TileSprite
@onready var highlight: ColorRect = $Highlight
@onready var occupied_mark: ColorRect = $OccupiedMark

func setup(new_row: int, new_column: int) -> void:
	row = new_row
	column = new_column

func _ready() -> void:
	input_pickable = true
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_update_visuals()

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		selected.emit(row, column)
		get_viewport().set_input_as_handled()

func set_occupied(value: bool) -> void:
	occupied = value
	_update_visuals()

func set_selected(value: bool) -> void:
	is_selected = value
	_update_visuals()

func show_blocked_feedback() -> void:
	highlight.visible = true
	highlight.color = Color(1.0, 0.15, 0.12, 0.45)
	await get_tree().create_timer(0.18).timeout
	_update_visuals()

func _on_mouse_entered() -> void:
	is_hovered = true
	_update_visuals()

func _on_mouse_exited() -> void:
	is_hovered = false
	_update_visuals()

func _update_visuals() -> void:
	if visual == null:
		return

	var checker: int = (row + column) % 2
	visual.color = Color(0.04, 0.06, 0.15, 1.0) if checker == 0 else Color(0.06, 0.05, 0.18, 1.0)
	tile_sprite.texture = TILE_SPACE_A if checker == 0 else TILE_SPACE_B
	occupied_mark.visible = occupied

	if is_selected:
		highlight.visible = true
		highlight.color = Color(0.48, 0.92, 1.0, 0.32)
	elif is_hovered:
		highlight.visible = true
		highlight.color = Color(0.8, 0.95, 1.0, 0.18)
	else:
		highlight.visible = false
