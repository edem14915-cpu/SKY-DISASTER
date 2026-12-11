extends Node3D

var target: Node3D
var mode := 0
var simulation_time := 0.0
var orbit := Vector2.ZERO
var camera: Camera3D

func _ready() -> void:
    camera = Camera3D.new()
    camera.fov = 62
    add_child(camera)
    camera.current = true

func set_target(value: Node3D) -> void:
    target = value

func set_mode(value: int) -> void:
    mode = posmod(value, 5)

func _process(_delta: float) -> void:
    if not is_instance_valid(target):
        return
    var focus = target.global_position
    var offset = Vector3(0, 13, 48)
    match mode:
        1: offset = Vector3(0, 7, 26)
        2: offset = Vector3(0, 3, 90)
        3: offset = Vector3(0, 145, 5)
        4: offset = Vector3(sin(simulation_time * 0.12) * 85, 28, cos(simulation_time * 0.12) * 85)
    camera.global_position = camera.global_position.lerp(focus + offset.rotated(Vector3.UP, orbit.x), 0.08)
    camera.look_at(focus, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenDrag:
        orbit.x -= event.relative.x * 0.004
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        orbit.x -= event.relative.x * 0.004
