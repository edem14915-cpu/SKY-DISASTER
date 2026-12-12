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

func _terrain_vertex(st: SurfaceTool, x: float, z: float, center: Vector3, radius: float, noise: FastNoiseLite, base_color: Color) -> void:
    var distance := Vector2(x, z).length()
    var falloff := clampf(1.0 - distance / radius, 0.0, 1.0)
    var n := noise.get_noise_2d(x * 0.8, z * 0.8)
    var height := pow(falloff, 0.62) * (11.0 + n * 8.0)
    var beach := Color(0.66, 0.58, 0.39)
    var terrain_color := beach.lerp(base_color, clampf(height / 9.0, 0.0, 1.0))
    if height > 12.0:
        terrain_color = base_color.darkened(0.18)
    st.set_color(terrain_color)
    st.add_vertex(center + Vector3(x, height, z))

func _terrain_triangle(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2, center: Vector3, radius: float, noise: FastNoiseLite, base_color: Color) -> void:
    _terrain_vertex(st, a.x, a.y, center, radius, noise, base_color)
    _terrain_vertex(st, b.x, b.y, center, radius, noise, base_color)
    _terrain_vertex(st, c.x, c.y, center, radius, noise, base_color)

func _island(center: Vector3, radius: float, color: Color) -> void:
    var noise := FastNoiseLite.new()
    noise.seed = int(absf(center.x * 13.0 + center.z * 7.0)) + 37
    noise.frequency = 0.035
    noise.fractal_octaves = 4
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rings := 24
    var segments := 64
    for ring in range(rings):
        var r0 := radius * float(ring) / float(rings)
        var r1 := radius * float(ring + 1) / float(rings)
        for seg in range(segments):
            var a0 := TAU * float(seg) / float(segments)
            var a1 := TAU * float(seg + 1) / float(segments)
            var p00 := Vector2(sin(a0) * r0, cos(a0) * r0)
            var p01 := Vector2(sin(a1) * r0, cos(a1) * r0)
            var p10 := Vector2(sin(a0) * r1, cos(a0) * r1)
            var p11 := Vector2(sin(a1) * r1, cos(a1) * r1)
            _terrain_triangle(st, p00, p10, p11, center, radius, noise, color)
            _terrain_triangle(st, p00, p11, p01, center, radius, noise, color)
    st.generate_normals()
    var terrain := MeshInstance3D.new()
    terrain.mesh = st.commit()
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo = true
    mat.roughness = 0.96
    terrain.material_override = mat
    add_child(terrain)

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
