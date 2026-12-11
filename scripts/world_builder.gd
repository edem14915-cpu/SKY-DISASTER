extends Node3D

var sun: DirectionalLight3D
var world_env: WorldEnvironment

func _ready() -> void:
    _lighting()
    _ocean()
    _island(Vector3(0, -2, -180), 170, Color(0.16, 0.34, 0.20))
    _island(Vector3(-230, -4, 80), 115, Color(0.58, 0.43, 0.24))
    _island(Vector3(245, -2, -20), 135, Color(0.34, 0.39, 0.30))
    _mountains()
    _forest()
    _clouds()

func configure(weather: int, _quality: int) -> void:
    if not is_instance_valid(world_env):
        return
    var e = world_env.environment
    e.background_color = [Color(0.36, 0.60, 0.84), Color(0.43, 0.49, 0.57), Color(0.24, 0.31, 0.39)][weather]
    sun.light_energy = [1.15, 0.75, 0.45][weather]
    e.ambient_light_energy = [0.8, 0.55, 0.35][weather]

func _lighting() -> void:
    world_env = WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sm := ProceduralSkyMaterial.new()
    sm.sky_top_color = Color(0.12, 0.32, 0.62)
    sm.sky_horizon_color = Color(0.66, 0.77, 0.88)
    sky.sky_material = sm
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.62, 0.70, 0.82)
    e.ambient_light_energy = 0.8
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = e
    add_child(world_env)
    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 100
    add_child(sun)

func _ocean() -> void:
    var n := MeshInstance3D.new()
    var p := PlaneMesh.new()
    p.size = Vector2(1800, 1800)
    n.mesh = p
    n.position.y = -5
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.025, 0.20, 0.31)
    m.metallic = 0.32
    m.roughness = 0.24
    n.material_override = m
    add_child(n)

func _island(center: Vector3, radius: float, color: Color) -> void:
    var n := MeshInstance3D.new()
    var s := SphereMesh.new()
    s.radius = radius
    s.height = radius * 0.55
    n.mesh = s
    n.position = center + Vector3(0, -radius * 0.34, 0)
    n.scale = Vector3(1, 0.35, 0.78)
    n.material_override = _mat(color)
    add_child(n)

func _mountains() -> void:
    for i in range(9):
        var n := MeshInstance3D.new()
        var c := CylinderMesh.new()
        c.top_radius = 2
        c.bottom_radius = 32 + float(i % 3) * 12
        c.height = 75 + float(i % 4) * 24
        n.mesh = c
        n.position = Vector3(-340 + i * 78, 26, -420 - (i % 3) * 35)
        n.material_override = _mat(Color(0.30, 0.34, 0.37))
        add_child(n)

func _forest() -> void:
    for i in range(90):
        var x = sin(float(i) * 12.989) * 115
        var z = -180 + cos(float(i) * 7.13) * 95
        var trunk := MeshInstance3D.new()
        var cy := CylinderMesh.new()
        cy.top_radius = 0.55
        cy.bottom_radius = 0.8
        cy.height = 7
        trunk.mesh = cy
        trunk.position = Vector3(x, 1.5, z)
        trunk.material_override = _mat(Color(0.20, 0.12, 0.07))
        add_child(trunk)
        var crown := MeshInstance3D.new()
        var sp := SphereMesh.new()
        sp.radius = 4.2
        sp.height = 8
        crown.mesh = sp
        crown.position = Vector3(x, 7, z)
        crown.material_override = _mat(Color(0.07, 0.25, 0.12))
        add_child(crown)

func _clouds() -> void:
    var cm = _mat(Color(0.88, 0.92, 0.97))
    for i in range(18):
        var n := MeshInstance3D.new()
        var s := SphereMesh.new()
        s.radius = 10 + float(i % 4) * 4
        s.height = 8
        n.mesh = s
        n.position = Vector3(sin(float(i) * 3.1) * 380, 155 + (i % 5) * 8, cos(float(i) * 2.7) * 380)
        n.material_override = cm
        add_child(n)

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.92
    return m
