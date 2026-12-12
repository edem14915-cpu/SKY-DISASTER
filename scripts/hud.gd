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
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)

    var layout := VBoxContainer.new()
    layout.anchor_left = 0.025
    layout.anchor_top = 0.025
    layout.anchor_right = 0.975
    layout.anchor_bottom = 0.975
    layout.add_theme_constant_override("separation", 8)
    root.add_child(layout)

    var top := HBoxContainer.new()
    layout.add_child(top)
    var title := Label.new()
    title.text = "SKY DISASTER"
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(1, 1, 1, 0.96))
    top.add_child(title)

    readout = Label.new()
    readout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    readout.add_theme_font_size_override("font_size", 15)
    readout.add_theme_color_override("font_color", Color(1, 1, 1, 0.96))
    top.add_child(readout)

    message = Label.new()
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
    message.add_theme_font_size_override("font_size", 16)
    layout.add_child(message)

    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(spacer)

    var flight := HBoxContainer.new()
    flight.add_theme_constant_override("separation", 14)
    layout.add_child(flight)

    var left_col := VBoxContainer.new()
    left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    left_col.add_theme_constant_override("separation", 10)
    flight.add_child(left_col)
    _hold_button(left_col, "◀  КРЕН ВЛЕВО", "roll", -1.0, 66)
    _hold_button(left_col, "КРЕН ВПРАВО  ▶", "roll", 1.0, 66)

    var right_col := VBoxContainer.new()
    right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    right_col.add_theme_constant_override("separation", 8)
    flight.add_child(right_col)
    _hold_button(right_col, "▲  НАБОР", "pitch", -1.0, 58)
    _hold_button(right_col, "▼  СНИЖЕНИЕ", "pitch", 1.0, 58)
    _hold_button(right_col, "+  СКОРОСТЬ", "throttle", 1.0, 58)
    _hold_button(right_col, "−  СКОРОСТЬ", "throttle", -1.0, 58)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 10)
    layout.add_child(row)
    _button(row, "КАМЕРА", func():
        camera_index = (camera_index + 1) % 5
        camera_requested.emit(camera_index))
    _button(row, "СЦЕНАРИЙ", func():
        scenario_index = (scenario_index + 1) % 4
        scenario_requested.emit(scenario_index))

    var row2 := HBoxContainer.new()
    row2.add_theme_constant_override("separation", 10)
    layout.add_child(row2)
    _button(row2, "ПОГОДА", func():
        weather_index = (weather_index + 1) % 3
        weather_requested.emit(weather_index))
    _button(row2, "КАЧЕСТВО / FPS", func():
        quality_index = 1 - quality_index
        quality_requested.emit(quality_index))

func _style_button(b: Button, flight_control := false) -> void:
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.025, 0.07, 0.12, 0.62)
    normal.border_color = Color(0.65, 0.82, 0.96, 0.72)
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(12)
    normal.content_margin_left = 10
    normal.content_margin_right = 10
    normal.content_margin_top = 7
    normal.content_margin_bottom = 7
    var pressed := normal.duplicate()
    pressed.bg_color = Color(0.12, 0.34, 0.52, 0.9)
    b.add_theme_stylebox_override("normal", normal)
    b.add_theme_stylebox_override("hover", pressed)
    b.add_theme_stylebox_override("pressed", pressed)
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_color_override("font_hover_color", Color.WHITE)
    b.add_theme_font_size_override("font_size", 17 if flight_control else 15)

func _hold_button(parent: VBoxContainer, caption: String, axis: String, value: float, height: float) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, height)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    _style_button(b, true)
    b.button_down.connect(func(): control_requested.emit(axis, value))
    b.button_up.connect(func(): control_requested.emit(axis, 0.0))
    parent.add_child(b)

func _button(parent: HBoxContainer, caption: String, callback: Callable) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, 52)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_button(b)
    b.pressed.connect(callback)
    parent.add_child(b)

func update_readout(altitude: float, speed: float, state: String) -> void:
    readout.text = "ALT %04d m  •  SPEED %03d km/h  •  %s" % [int(altitude), int(speed), state]

func show_message(value: String) -> void:
    message.text = value
