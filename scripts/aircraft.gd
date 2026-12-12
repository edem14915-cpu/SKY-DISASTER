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
var roll_input := 0.0
var pitch_input := 0.0
var throttle_input := 0.0
var roll_angle := 0.0
var pitch_angle := 0.0
var visual_parts: Array[MeshInstance3D] = []
var aircraft_model: Node3D
var debris: Array[RigidBody3D] = []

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
    visual_parts.append(n)
    return n

func set_control(axis: String, value: float) -> void:
    match axis:
        "roll": roll_input = value
        "pitch": pitch_input = value
        "throttle": throttle_input = value

func _build_aircraft() -> void:
    var model_scene := load("res://assets/airplane_crj-900_cityjet.glb") as PackedScene

    if model_scene != null:
        aircraft_model = model_scene.instantiate() as Node3D
        if aircraft_model != null:
            add_child(aircraft_model)
            aircraft_model.rotation.x = -PI / 2.0
            aircraft_model.position.z = 17.3
            aircraft_model.scale = Vector3.ONE * 9.5
        else:
            push_error("CRJ-900 model root is not Node3D")
    else:
        push_error("CRJ-900 model not found")

    smoke = GPUParticles3D.new()
    smoke.amount = 48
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
    fire.amount = 24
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
    simulation_time += delta
    if not damage_started:
        roll_angle = lerpf(roll_angle, roll_input * 0.48, delta * 2.8)
        pitch_angle = lerpf(pitch_angle, pitch_input * 0.22, delta * 2.0)
        speed = clampf(speed + throttle_input * delta * 18.0, 150.0, 320.0)
        position.x += roll_input * delta * 23.0
        position.y += -pitch_input * delta * 13.0
        position.y = clampf(position.y, 25.0, 260.0)
        position.z -= delta * (speed / 20.0)
        rotation.z = roll_angle + sin(simulation_time * 0.25) * 0.012
        rotation.x = pitch_angle
        altitude = position.y
    elif not impact_finished:
        var t = maxf(0.0, simulation_time - 24.0)
        position.y = maxf(4.0, position.y - delta * (3.0 + t * 1.5))
        position.z -= delta * 9.0
        rotation.z = lerpf(rotation.z, 0.8, delta * 0.18)
        rotation.x = lerpf(rotation.x, -0.4, delta * 0.12)
        altitude = position.y
        speed = minf(360.0, speed + delta * 2.0)
    else:
        altitude = 0.0
        speed = 0.0

func _spawn_debris() -> void:
    var shapes := [
        Vector3(2.2, 2.0, 12.0),
        Vector3(15.0, 0.45, 6.0),
        Vector3(10.0, 0.4, 2.5),
        Vector3(1.0, 3.0, 2.0)
    ]
    var offsets := [
        Vector3(0, 0, 0),
        Vector3(-8, 0, -1),
        Vector3(8, 0, -1),
        Vector3(0, 1.5, 9)
    ]
    var colors := [
        Color(0.72, 0.78, 0.84),
        Color(0.64, 0.70, 0.78),
        Color(0.64, 0.70, 0.78),
        Color(0.45, 0.52, 0.62)
    ]
    for part in visual_parts:
        part.visible = false
    if is_instance_valid(aircraft_model):
        aircraft_model.visible = false
    for i in range(shapes.size()):
        var body := RigidBody3D.new()
        body.mass = 2.0 + float(i)
        body.position = global_position + offsets[i]
        body.linear_damp = 0.12
        body.angular_damp = 0.18
        var mesh_instance := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = shapes[i]
        mesh_instance.mesh = mesh
        mesh_instance.material_override = _material(colors[i], 0.38, 0.5)
        body.add_child(mesh_instance)
        get_parent().add_child(body)
        body.apply_central_impulse(Vector3(randf_range(-8.0, 8.0), randf_range(3.0, 11.0), randf_range(-10.0, 4.0)))
        body.apply_torque_impulse(Vector3(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)))
        debris.append(body)

func begin_visual_incident(kind: int) -> void:
    if damage_started:
        return
    damage_started = true
    incident_state = "INCIDENT"
    smoke.emitting = true
    fire.emitting = (kind % 2 == 0)
    _spawn_debris()

func finish_visual_incident() -> void:
    impact_finished = true
    incident_state = "SCENE COMPLETE"
    smoke.emitting = true
    fire.emitting = true

func reset_simulation() -> void:
    for body in debris:
        if is_instance_valid(body):
            body.queue_free()
    debris.clear()
    for part in visual_parts:
        part.visible = true
    if is_instance_valid(aircraft_model):
        aircraft_model.visible = true
    simulation_time = 0.0
    position = initial_position
    rotation = Vector3.ZERO
    speed = 220.0
    roll_input = 0.0
    pitch_input = 0.0
    throttle_input = 0.0
    roll_angle = 0.0
    pitch_angle = 0.0
    damage_started = false
    impact_finished = false
    incident_state = "NORMAL"
    smoke.emitting = false
    fire.emitting = false
