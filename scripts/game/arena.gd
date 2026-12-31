extends Node3D

const TOON_SHADER = preload("res://assets/shaders/toon.gdshader")
const OUTLINE_SHADER = preload("res://assets/shaders/outline.gdshader")

var _time: float = 0.0
var _hero: Node3D
var _enemy: Node3D
var _crystals: Array = []

func _ready() -> void:
	_build_environment()
	_build_arena()
	_build_hero()
	_build_enemy()
	_build_crystals()
	_build_ui()

func _toon_material(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TOON_SHADER
	material.set_shader_parameter("base_color", color)
	return material

func _outline_material(width: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = OUTLINE_SHADER
	material.set_shader_parameter("outline_width", width)
	return material

func _outlined(mesh: Mesh, color: Color, width: float = 0.04) -> Node3D:
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = mesh
	body.material_override = _toon_material(color)
	root.add_child(body)
	var outline := MeshInstance3D.new()
	outline.mesh = mesh
	outline.material_override = _outline_material(width)
	root.add_child(outline)
	return root

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("090b16")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("b8c7ff")
	environment.ambient_light_energy = 0.65
	environment.fog_enabled = true
	environment.fog_light_color = Color("090b16")
	environment.fog_density = 0.018
	world.environment = environment
	add_child(world)
	var camera := Camera3D.new()
	camera.position = Vector3(8, 6.4, 11)
	add_child(camera)
	camera.look_at(Vector3(0, 1.1, 0))
	camera.current = true
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-48, -32, 0)
	key.light_energy = 1.4
	key.shadow_enabled = true
	add_child(key)
	var rim := OmniLight3D.new()
	rim.position = Vector3(-5, 3, -4)
	rim.light_color = Color("9b7bff")
	rim.light_energy = 2.0
	add_child(rim)

func _build_arena() -> void:
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 4.6
	floor_mesh.bottom_radius = 4.8
	floor_mesh.height = 0.35
	floor_mesh.radial_segments = 64
	var floor := _outlined(floor_mesh, Color("18213b"), 0.0)
	floor.position.y = -0.2
	add_child(floor)
	for radius in [4.15, 3.25]:
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = float(radius) - 0.035
		ring_mesh.outer_radius = float(radius) + 0.035
		ring_mesh.rings = 96
		ring_mesh.ring_segments = 8
		var ring := MeshInstance3D.new()
		ring.mesh = ring_mesh
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color("70f6d2") if float(radius) == 4.15 else Color("9b7bff")
		ring.material_override = material
		ring.position.y = 0.04
		add_child(ring)

func _build_hero() -> void:
	_hero = Node3D.new()
	_hero.position = Vector3(-2.2, 0, 0)
	add_child(_hero)
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.48
	body_mesh.height = 1.8
	var body := _outlined(body_mesh, Color("45e6c0"))
	body.position.y = 1.25
	_hero.add_child(body)
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.42
	head_mesh.height = 0.84
	var head := _outlined(head_mesh, Color("f2f6ff"))
	head.position.y = 2.25
	_hero.add_child(head)
	var sword_mesh := BoxMesh.new()
	sword_mesh.size = Vector3(0.12, 1.25, 0.18)
	var sword := _outlined(sword_mesh, Color("ffd166"), 0.02)
	sword.position = Vector3(0.72, 1.35, 0)
	sword.rotation.z = -0.35
	_hero.add_child(sword)

func _build_enemy() -> void:
	_enemy = Node3D.new()
	_enemy.position = Vector3(2.2, 0, 0)
	add_child(_enemy)
	var body_mesh := SphereMesh.new()
	body_mesh.radius = 0.88
	body_mesh.height = 1.76
	var body := _outlined(body_mesh, Color("9b7bff"), 0.06)
	body.position.y = 0.72
	body.scale.y = 0.78
	_enemy.add_child(body)
	for x in [-0.25, 0.25]:
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.09
		eye_mesh.height = 0.18
		var eye := MeshInstance3D.new()
		eye.mesh = eye_mesh
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color("090b16")
		eye.material_override = material
		eye.position = Vector3(float(x), 0.9, 0.72)
		_enemy.add_child(eye)

func _build_crystals() -> void:
	for index in range(9):
		var angle: float = float(index) / 9.0 * TAU
		var mesh := BoxMesh.new()
		var size: float = 0.3 + float(index % 3) * 0.08
		mesh.size = Vector3(size, 0.5, size)
		var color := Color("9b7bff") if index % 2 == 1 else Color("55d9ff")
		var crystal := _outlined(mesh, color, 0.025)
		crystal.position = Vector3(cos(angle) * 4.45, 0.45, sin(angle) * 4.45)
		crystal.set_meta("offset", angle)
		add_child(crystal)
		_crystals.append(crystal)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var back := Button.new()
	back.text = "Retour au journal"
	back.position = Vector2(20, 20)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	layer.add_child(back)
	var label := Label.new()
	label.text = "Arène cell shading — référence visuelle"
	label.position = Vector2(20, 64)
	label.add_theme_color_override("font_color", Color("8ecae6"))
	layer.add_child(label)

func _process(delta: float) -> void:
	_time += delta
	for crystal in _crystals:
		var offset: float = float(crystal.get_meta("offset"))
		crystal.rotation.y += delta * 0.8
		crystal.position.y = 0.45 + sin(_time * 1.5 + offset) * 0.12
	if _hero != null:
		_hero.rotation.y = sin(_time * 0.7) * 0.08
	if _enemy != null:
		_enemy.rotation.y = sin(_time * 0.9) * 0.12
