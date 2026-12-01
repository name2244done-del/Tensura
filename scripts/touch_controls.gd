extends Control

var move_vector := Vector2.ZERO
var camera_delta := Vector2.ZERO
var jump_pressed := false
var skill_pressed := false
var transform_pressed := false
var joystick_touch := -1
var camera_touch := -1
var joystick_origin := Vector2.ZERO
var joystick_position := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)

func _input(event: InputEvent) -> void:
	var size := get_viewport_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.42 and joystick_touch == -1:
				joystick_touch = event.index
				joystick_origin = event.position
				joystick_position = event.position
			elif event.position.x > size.x * 0.55:
				if _inside_button(event.position, size, 0):
					jump_pressed = true
				elif _inside_button(event.position, size, 1):
					skill_pressed = true
				elif _inside_button(event.position, size, 2):
					transform_pressed = true
				else:
					camera_touch = event.index
		else:
			if event.index == joystick_touch:
				joystick_touch = -1
				move_vector = Vector2.ZERO
			if event.index == camera_touch:
				camera_touch = -1
			queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch:
			joystick_position = event.position
			var offset := (joystick_position - joystick_origin) / 62.0
			move_vector = Vector2(clampf(offset.x, -1.0, 1.0), clampf(offset.y, -1.0, 1.0))
			if move_vector.length() > 1.0:
				move_vector = move_vector.normalized()
		elif event.index == camera_touch:
			camera_delta += event.relative
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed:
		if _inside_button(event.position, size, 0):
			jump_pressed = true
		elif _inside_button(event.position, size, 1):
			skill_pressed = true
		elif _inside_button(event.position, size, 2):
			transform_pressed = true

func _inside_button(point: Vector2, size: Vector2, button_index: int) -> bool:
	return point.distance_to(_button_center(size, button_index)) <= 43.0

func _button_center(size: Vector2, button_index: int) -> Vector2:
	var base := Vector2(size.x - 82.0, size.y - 105.0)
	match button_index:
		0: return base + Vector2(-105.0, -5.0)
		1: return base + Vector2(0.0, -100.0)
		_: return base

func _draw() -> void:
	var size := get_viewport_rect().size
	var base := Vector2(112.0, size.y - 112.0)
	var knob := joystick_position if joystick_touch != -1 else base
	draw_circle(base, 62.0, Color(0.08, 0.15, 0.24, 0.28))
	draw_arc(base, 62.0, 0.0, TAU, 48, Color(0.55, 0.80, 1.0, 0.45), 3.0)
	draw_circle(knob, 27.0, Color(0.25, 0.65, 0.95, 0.62))
	_draw_button(_button_center(size, 0), "JUMP", Color(0.25, 0.65, 0.92))
	_draw_button(_button_center(size, 1), "SKILL", Color(0.20, 0.48, 0.82))
	_draw_button(_button_center(size, 2), "FORM", Color(0.40, 0.32, 0.78))

func _draw_button(center: Vector2, caption: String, tint: Color) -> void:
	draw_circle(center, 40.0, Color(tint.r, tint.g, tint.b, 0.65))
	draw_arc(center, 40.0, 0.0, TAU, 40, Color(0.85, 0.94, 1.0, 0.8), 2.5)
	draw_string(ThemeDB.fallback_font, center + Vector2(-22.0, 5.0), caption, HORIZONTAL_ALIGNMENT_LEFT, 48.0, 13, Color.WHITE)
