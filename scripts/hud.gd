extends CanvasLayer

signal camera_requested(value: int)
signal scenario_requested(value: int)
signal weather_requested(value: int)
signal quality_requested(value: int)
signal control_requested(axis: String, value: float)

var readout: Label
var message: Label
var camera_index := 0
var scenario_index := 0
var weather_index := 0
var quality_index := 1

func _ready() -> void:
    var panel := PanelContainer.new()
    panel.anchor_left = 0.02
    panel.anchor_top = 0.025
    panel.anchor_right = 0.98
    panel.anchor_bottom = 0.975
    panel.add_theme_stylebox_override("panel", _panel_style())
    add_child(panel)

    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 6)
    panel.add_child(root)

    var top := HBoxContainer.new()
    root.add_child(top)
    var title := Label.new()
    title.text = "SKY DISASTER"
    title.add_theme_font_size_override("font_size", 22)
    top.add_child(title)
    readout = Label.new()
    readout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    readout.add_theme_font_size_override("font_size", 14)
    top.add_child(readout)

    message = Label.new()
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(message)

    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    root.add_child(spacer)

    var flight := HBoxContainer.new()
    flight.add_theme_constant_override("separation", 8)
    root.add_child(flight)
    var left_col := VBoxContainer.new()
    left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    flight.add_child(left_col)
    _hold_button(left_col, "◀ КРЕН", "roll", -1.0)
    _hold_button(left_col, "▶ КРЕН", "roll", 1.0)

    var right_col := VBoxContainer.new()
    right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    flight.add_child(right_col)
    _hold_button(right_col, "▲ НАБОР", "pitch", -1.0)
    _hold_button(right_col, "▼ СНИЖЕНИЕ", "pitch", 1.0)
    _hold_button(right_col, "+ СКОРОСТЬ", "throttle", 1.0)
    _hold_button(right_col, "− СКОРОСТЬ", "throttle", -1.0)

    var row := HBoxContainer.new()
    root.add_child(row)
    _button(row, "КАМЕРА", func():
        camera_index = (camera_index + 1) % 5
        camera_requested.emit(camera_index))
    _button(row, "СЦЕНАРИЙ", func():
        scenario_index = (scenario_index + 1) % 4
        scenario_requested.emit(scenario_index))

    var row2 := HBoxContainer.new()
    root.add_child(row2)
    _button(row2, "ПОГОДА", func():
        weather_index = (weather_index + 1) % 3
        weather_requested.emit(weather_index))
    _button(row2, "КАЧЕСТВО / FPS", func():
        quality_index = 1 - quality_index
        quality_requested.emit(quality_index))

func _hold_button(parent: VBoxContainer, caption: String, axis: String, value: float) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, 48)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.button_down.connect(func(): control_requested.emit(axis, value))
    b.button_up.connect(func(): control_requested.emit(axis, 0.0))
    parent.add_child(b)

func _button(parent: HBoxContainer, caption: String, callback: Callable) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, 48)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.pressed.connect(callback)
    parent.add_child(b)

func _panel_style() -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = Color(0.025, 0.055, 0.09, 0.78)
    s.border_color = Color(0.38, 0.66, 0.84, 0.7)
    s.set_border_width_all(1)
    s.set_corner_radius_all(14)
    s.content_margin_left = 12
    s.content_margin_right = 12
    s.content_margin_top = 8
    s.content_margin_bottom = 8
    return s

func update_readout(altitude: float, speed: float, state: String) -> void:
    readout.text = "ALT %04d m  •  SPEED %03d km/h  •  %s" % [int(altitude), int(speed), state]

func show_message(value: String) -> void:
    message.text = value
