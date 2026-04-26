extends Area3D
class_name GridCell

const BalanceData = preload("res://scripts/Balance.gd")

var row := 0
var column := 0
var occupied := false
var is_selected := false
var is_hovered := false

var tile_mesh: MeshInstance3D
var panel_mesh: MeshInstance3D
var highlight_mesh: MeshInstance3D
var occupied_mesh: MeshInstance3D
var rail_meshes: Array[MeshInstance3D] = []
var node_meshes: Array[MeshInstance3D] = []

func setup(new_row: int, new_column: int) -> void:
	row = new_row
	column = new_column

func _ready() -> void:
	input_ray_pickable = true
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_build_visuals()
	_update_visuals()

func set_occupied(value: bool) -> void:
	occupied = value
	_update_visuals()

func set_selected(value: bool) -> void:
	is_selected = value
	_update_visuals()

func show_blocked_feedback() -> void:
	highlight_mesh.visible = true
	highlight_mesh.material_override = _make_material(Color(1.0, 0.12, 0.22, 0.55), Color(1.0, 0.05, 0.12), 1.0)
	await get_tree().create_timer(0.18).timeout
	_update_visuals()

func _on_mouse_entered() -> void:
	is_hovered = true
	_update_visuals()

func _on_mouse_exited() -> void:
	is_hovered = false
	_update_visuals()

func _build_visuals() -> void:
	var collision_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(BalanceData.CELL_SIZE_3D * 0.96, 0.16, BalanceData.CELL_SIZE_3D * 0.96)
	collision_shape.shape = box_shape
	add_child(collision_shape)

	tile_mesh = MeshInstance3D.new()
	tile_mesh.name = "TileBase"
	var tile_box := BoxMesh.new()
	tile_box.size = Vector3(BalanceData.CELL_SIZE_3D * 0.98, BalanceData.CELL_HEIGHT_3D, BalanceData.CELL_SIZE_3D * 0.98)
	tile_mesh.mesh = tile_box
	tile_mesh.position.y = -BalanceData.CELL_HEIGHT_3D * 0.5
	add_child(tile_mesh)

	panel_mesh = MeshInstance3D.new()
	panel_mesh.name = "InsetPanel"
	var panel_box := BoxMesh.new()
	panel_box.size = Vector3(BalanceData.CELL_SIZE_3D * 0.78, 0.055, BalanceData.CELL_SIZE_3D * 0.78)
	panel_mesh.mesh = panel_box
	panel_mesh.position.y = 0.022
	add_child(panel_mesh)

	_add_rail("NorthRail", Vector3(0.0, 0.07, -BalanceData.CELL_SIZE_3D * 0.43), Vector3(BalanceData.CELL_SIZE_3D * 0.78, 0.055, 0.055))
	_add_rail("SouthRail", Vector3(0.0, 0.07, BalanceData.CELL_SIZE_3D * 0.43), Vector3(BalanceData.CELL_SIZE_3D * 0.78, 0.055, 0.055))
	_add_rail("WestRail", Vector3(-BalanceData.CELL_SIZE_3D * 0.43, 0.07, 0.0), Vector3(0.055, 0.055, BalanceData.CELL_SIZE_3D * 0.78))
	_add_rail("EastRail", Vector3(BalanceData.CELL_SIZE_3D * 0.43, 0.07, 0.0), Vector3(0.055, 0.055, BalanceData.CELL_SIZE_3D * 0.78))
	_add_node_light(Vector3(-BalanceData.CELL_SIZE_3D * 0.43, 0.115, -BalanceData.CELL_SIZE_3D * 0.43))
	_add_node_light(Vector3(BalanceData.CELL_SIZE_3D * 0.43, 0.115, -BalanceData.CELL_SIZE_3D * 0.43))
	_add_node_light(Vector3(-BalanceData.CELL_SIZE_3D * 0.43, 0.115, BalanceData.CELL_SIZE_3D * 0.43))
	_add_node_light(Vector3(BalanceData.CELL_SIZE_3D * 0.43, 0.115, BalanceData.CELL_SIZE_3D * 0.43))

	highlight_mesh = MeshInstance3D.new()
	highlight_mesh.name = "Highlight"
	var highlight_box := BoxMesh.new()
	highlight_box.size = Vector3(BalanceData.CELL_SIZE_3D * 0.84, 0.032, BalanceData.CELL_SIZE_3D * 0.84)
	highlight_mesh.mesh = highlight_box
	highlight_mesh.position.y = 0.13
	add_child(highlight_mesh)

	occupied_mesh = MeshInstance3D.new()
	occupied_mesh.name = "OccupiedBeacon"
	var beacon_mesh := CylinderMesh.new()
	beacon_mesh.top_radius = 0.09
	beacon_mesh.bottom_radius = 0.09
	beacon_mesh.height = 0.12
	occupied_mesh.mesh = beacon_mesh
	occupied_mesh.position = Vector3(-0.55, 0.12, -0.55)
	add_child(occupied_mesh)

func _update_visuals() -> void:
	if tile_mesh == null:
		return

	var checker: int = (row + column) % 2
	var base_color := Color(0.12, 0.13, 0.15, 1.0) if checker == 0 else Color(0.16, 0.15, 0.18, 1.0)
	var panel_color := Color(0.24, 0.25, 0.27, 1.0) if checker == 0 else Color(0.2, 0.21, 0.24, 1.0)
	tile_mesh.material_override = _make_material(base_color, Color(0.02, 0.04, 0.06), 0.05)
	panel_mesh.material_override = _make_material(panel_color, Color(0.04, 0.08, 0.11), 0.06)
	for rail in rail_meshes:
		rail.material_override = _make_material(Color(0.045, 0.05, 0.06), Color(0.0, 0.18, 0.35), 0.16)
	for node_light in node_meshes:
		node_light.material_override = _make_material(Color(0.28, 0.82, 1.0), Color(0.05, 0.78, 1.0), 0.9)

	occupied_mesh.visible = occupied
	occupied_mesh.material_override = _make_material(Color(0.75, 0.92, 1.0, 0.85), Color(0.35, 0.9, 1.0), 0.8)

	if is_selected:
		highlight_mesh.visible = true
		highlight_mesh.material_override = _make_material(Color(0.35, 0.95, 1.0, 0.38), Color(0.2, 0.95, 1.0), 1.1)
	elif is_hovered:
		highlight_mesh.visible = true
		highlight_mesh.material_override = _make_material(Color(0.75, 0.9, 1.0, 0.22), Color(0.6, 0.9, 1.0), 0.35)
	else:
		highlight_mesh.visible = false

func _make_material(albedo: Color, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = albedo
	material.metallic = 0.52
	material.roughness = 0.3
	if albedo.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material

func _add_rail(node_name: String, node_position: Vector3, node_scale: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	var rail := MeshInstance3D.new()
	rail.name = node_name
	rail.mesh = mesh
	rail.position = node_position
	rail.scale = node_scale
	add_child(rail)
	rail_meshes.append(rail)

func _add_node_light(node_position: Vector3) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.075
	mesh.bottom_radius = 0.075
	mesh.height = 0.04
	mesh.radial_segments = 12
	var light_node := MeshInstance3D.new()
	light_node.name = "GridNodeLight"
	light_node.mesh = mesh
	light_node.position = node_position
	add_child(light_node)
	node_meshes.append(light_node)
