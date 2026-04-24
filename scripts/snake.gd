extends Node2D

# ---- Tunables ----
@export var segment_count: int = 14
@export var head_radius: float = 18.0
@export var segment_radius: float = 14.0
@export var segment_spacing: float = 22.0
@export var move_speed: float = 260.0
@export var turn_speed: float = 6.0        # radians/sec, how fast the head rotates to face input
@export var follow_smoothing: float = 18.0 # higher = tighter chain, lower = loosier wiggle

# ---- State ----
var head: Node2D
var segments: Array[Node2D] = []           # body segments only (not the head)
var facing: float = 0.0                    # current head angle, radians
var bg: ColorRect

func _ready() -> void:
	_build_background()
	_build_snake()

func _build_background() -> void:
	# A dark grassy backdrop so the snake pops.
	bg = ColorRect.new()
	bg.color = Color(0.11, 0.16, 0.13)
	bg.size = get_viewport_rect().size
	bg.z_index = -10
	add_child(bg)
	get_viewport().size_changed.connect(func(): bg.size = get_viewport_rect().size)

func _build_snake() -> void:
	var center: Vector2 = get_viewport_rect().size * 0.5

	# Head
	head = _make_circle(head_radius, Color(0.35, 0.78, 0.35), Color(0.18, 0.45, 0.20))
	head.position = center
	add_child(head)
	_add_eyes(head)

	# Body segments, placed in a line trailing to the left of the head
	for i in segment_count:
		var t: float = float(i + 1) / float(segment_count)
		# Taper: first segments ~ segment_radius, tail thinner.
		var r: float = lerpf(segment_radius, segment_radius * 0.5, t)
		# Slight hue shift along the body for a nice gradient.
		var body_col: Color = Color(0.30, 0.72, 0.32).lerp(Color(0.20, 0.55, 0.25), t)
		var outline_col: Color = Color(0.15, 0.38, 0.18)
		var seg: Node2D = _make_circle(r, body_col, outline_col)
		seg.position = center - Vector2((i + 1) * segment_spacing, 0)
		add_child(seg)
		segments.append(seg)

func _make_circle(radius: float, fill: Color, outline: Color) -> Node2D:
	var node: Node2D = Node2D.new()
	node.set_script(_circle_script(radius, fill, outline))
	return node

# Small inline GDScript that draws a filled circle with an outline.
func _circle_script(radius: float, fill: Color, outline: Color) -> GDScript:
	var src: String = """
extends Node2D
var radius: float = %f
var fill: Color = Color(%f, %f, %f, %f)
var outline: Color = Color(%f, %f, %f, %f)
func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, fill)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, outline, 2.0, true)
""" % [
		radius,
		fill.r, fill.g, fill.b, fill.a,
		outline.r, outline.g, outline.b, outline.a,
	]
	var gd: GDScript = GDScript.new()
	gd.source_code = src
	gd.reload()
	return gd

func _add_eyes(parent: Node2D) -> void:
	# Two little white eyes on the head, offset "forward".
	for side in [-1, 1]:
		var eye: Node2D = Node2D.new()
		eye.set_script(_circle_script(4.5, Color.WHITE, Color(0.05, 0.05, 0.05, 0.7)))
		eye.position = Vector2(head_radius * 0.55, side * head_radius * 0.45)
		parent.add_child(eye)
		var pupil: Node2D = Node2D.new()
		pupil.set_script(_circle_script(2.0, Color.BLACK, Color.BLACK))
		pupil.position = Vector2(1.2, 0)
		eye.add_child(pupil)

func _physics_process(delta: float) -> void:
	_update_head(delta)
	_update_body(delta)

func _update_head(delta: float) -> void:
	var dir: Vector2 = Vector2(
		Input.get_action_strength("snake_right") - Input.get_action_strength("snake_left"),
		Input.get_action_strength("snake_down") - Input.get_action_strength("snake_up"),
	)
	if dir.length() > 0.01:
		var target: float = dir.angle()
		# Smoothly rotate facing toward target for a more snake-like turn.
		facing = rotate_toward(facing, target, turn_speed * delta)
		head.position += Vector2.RIGHT.rotated(facing) * move_speed * delta

		# Keep the snake on screen with a soft clamp.
		var vp: Vector2 = get_viewport_rect().size
		head.position.x = clamp(head.position.x, head_radius, vp.x - head_radius)
		head.position.y = clamp(head.position.y, head_radius, vp.y - head_radius)
	head.rotation = facing

func _update_body(delta: float) -> void:
	# Each segment eases toward a point `segment_spacing` behind the previous one,
	# along the vector between them. This produces smooth, slithery trailing.
	var prev: Node2D = head
	for seg in segments:
		var to_prev: Vector2 = prev.position - seg.position
		var dist: float = to_prev.length()
		if dist > 0.001:
			var desired: Vector2 = prev.position - to_prev.normalized() * segment_spacing
			seg.position = seg.position.lerp(desired, clamp(follow_smoothing * delta, 0.0, 1.0))
			seg.rotation = to_prev.angle()
		prev = seg
