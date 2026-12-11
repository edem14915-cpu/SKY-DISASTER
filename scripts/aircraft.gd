extends Node3D

var simulation_time := 0.0
var altitude := 115.0
var speed := 220.0
var damage_started := false
var impact_finished := false
var incident_state := "NORMAL"
var smoke: GPUParticles3D
var fire: GPUParticles3D
var initial_position := Vector3(0, 115, -210)

func _ready() -> void:
    _build_aircraft()

func _material(color: Color, roughness := 0.45, metallic := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func _part(mesh: Mesh, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.mesh = mesh
    n.position = pos
    n.scale = size
    n.material_override = mat
    add_child(n)
    return n

func _build_aircraft() -> void:
    var metal = _material(Color(0.72, 0.78, 0.84), 0.32, 0.6)
    var dark = _material(Color(0.12, 0.18, 0.24), 0.5)
    _part(BoxMesh.new(), Vector3.ZERO, Vector3(2.2, 2.0, 25.0), metal)
    _part(BoxMesh.new(), Vector3(0, 0, -1), Vector3(34, 0.65, 6.5), metal)
    _part(BoxMesh.new(), Vector3(0, 1.2, 9.2), Vector3(12, 0.45, 3), dark)
    _part(BoxMesh.new(), Vector3(0, 2.1, 9.4), Vector3(1, 3.8, 2.5), metal)
    for side in [-1.0, 1.0]:
        _part(CylinderMesh.new(), Vector3(side * 8.5, -1, -2), Vector3(1.1, 1.1, 4.5), dark)
    smoke = GPUParticles3D.new()
    smoke.amount = 72
    smoke.lifetime = 4.0
    smoke.emitting = false
    var smoke_quad := QuadMesh.new()
    smoke_quad.size = Vector2(2.2, 2.2)
    var sm := _material(Color(0.18, 0.18, 0.18, 0.6))
    sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    smoke_quad.material = sm
    smoke.draw_pass_1 = smoke_quad
    smoke.position = Vector3(0, 0, -4)
    add_child(smoke)
    fire = GPUParticles3D.new()
    fire.amount = 40
    fire.lifetime = 0.8
    fire.emitting = false
    var fire_quad := QuadMesh.new()
    fire_quad.size = Vector2(1.2, 1.2)
    var fm := _material(Color(1, 0.28, 0.04))
    fm.emission_enabled = true
    fm.emission = Color(1, 0.15, 0.01)
    fire_quad.material = fm
    fire.draw_pass_1 = fire_quad
    fire.position = Vector3(0, 0, -4)
    add_child(fire)

func _process(delta: float) -> void:
    if not damage_started:
        position = initial_position + Vector3(sin(simulation_time * 0.18) * 32, sin(simulation_time * 0.55) * 2, -simulation_time * 11)
        rotation.z = sin(simulation_time * 0.32) * 0.025
        altitude = position.y
        speed = 220.0 + sin(simulation_time * 0.4) * 4.0
    elif not impact_finished:
        var t = maxf(0.0, simulation_time - 18.0)
        position.y = maxf(4.0, 115.0 - t * t * 0.72)
        position.z -= delta * 15.0
        rotation.z = sin(t * 0.8) * minf(0.8, t * 0.025)
        rotation.x = -minf(0.65, t * 0.018)
        altitude = position.y
        speed = 220.0 + t * 2.0
    else:
        altitude = 0.0
        speed = 0.0

func begin_visual_incident(kind: int) -> void:
    if damage_started:
        return
    damage_started = true
    incident_state = "INCIDENT"
    smoke.emitting = true
    fire.emitting = (kind % 2 == 0)

func finish_visual_incident() -> void:
    impact_finished = true
    incident_state = "SCENE COMPLETE"
    smoke.emitting = true
    fire.emitting = true

func reset_simulation() -> void:
    simulation_time = 0.0
    position = initial_position
    rotation = Vector3.ZERO
    damage_started = false
    impact_finished = false
    incident_state = "NORMAL"
    smoke.emitting = false
    fire.emitting = false
