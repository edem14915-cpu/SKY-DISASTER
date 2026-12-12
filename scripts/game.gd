extends Node3D

const WorldBuilder = preload("res://scripts/world_builder.gd")
const Aircraft = preload("res://scripts/aircraft.gd")
const CameraRig = preload("res://scripts/camera_rig.gd")
const Hud = preload("res://scripts/hud.gd")

var aircraft
var camera_rig
var hud
var world
var elapsed := 0.0
var scenario := 0
var weather := 0
var quality := 1

func _ready() -> void:
    world = WorldBuilder.new()
    add_child(world)
    aircraft = Aircraft.new()
    add_child(aircraft)
    camera_rig = CameraRig.new()
    add_child(camera_rig)
    camera_rig.set_target(aircraft)
    hud = Hud.new()
    add_child(hud)
    hud.camera_requested.connect(func(v): camera_rig.set_mode(v))
    hud.scenario_requested.connect(_on_scenario)
    hud.weather_requested.connect(_on_weather)
    hud.quality_requested.connect(_on_quality)
    hud.control_requested.connect(_on_control)
    hud.show_message("НАБЛЮДЕНИЕ ЗА ПОЛЁТОМ")

func _process(delta: float) -> void:
    elapsed += delta
    aircraft.simulation_time = elapsed
    camera_rig.simulation_time = elapsed
    if elapsed > 24.0 and not aircraft.damage_started:
        aircraft.begin_visual_incident(scenario)
    if elapsed > 50.0 and aircraft.damage_started and not aircraft.impact_finished:
        aircraft.finish_visual_incident()
    hud.update_readout(aircraft.altitude, aircraft.speed, aircraft.incident_state)

func _on_control(axis: String, value: float) -> void:
    aircraft.set_control(axis, value)

func _on_scenario(value: int) -> void:
    scenario = value
    elapsed = 0.0
    aircraft.reset_simulation()
    hud.show_message("СЦЕНАРИЙ %d" % (scenario + 1))

func _on_weather(value: int) -> void:
    weather = value
    world.configure(weather, quality)
    hud.show_message(["ЯСНО", "ОБЛАЧНО", "ТУМАН"][weather])

func _on_quality(value: int) -> void:
    quality = value
    world.configure(weather, quality)
    Engine.max_fps = 30 if quality == 0 else 60
    hud.show_message("ЛИМИТ %d FPS" % Engine.max_fps)
