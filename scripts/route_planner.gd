class_name RoutePlanner
extends RefCounted
## Visibility graph over the level's static colliders, queried with the real boat hull. Every edge is
## checked with the boat's own physics body, so routes are collision-free by construction.
## Used by the Rescue Dinghy to find its way, and by the balance suite's bot.

const CIRCLE_STEPS := 12
const CLEARANCE := 2.0

var _boat: CharacterBody2D
var _world: Node2D
var _radius: float
## Extra room kept beside every rock, on top of the hull. Steering by keys wobbles, so routes need slack.
var _margin: float
var _graph := AStar2D.new()
var _built := false
## Circles that routes keep out of besides the colliders (the whirlpools): [centre, radius], with the
## hull and the margin added on top. A segment that starts inside one may leave it.
var _keep_out: Array = []


func _init(boat: CharacterBody2D, world: Node2D, hull_radius: float, margin: float = 0.15) -> void:
	_boat = boat
	_world = world
	_radius = hull_radius
	_margin = margin


## Replaces the keep-out circles (see _keep_out). The graph is rebuilt on the next route.
func set_keep_out(circles: Array) -> void:
	_keep_out = circles.duplicate(true)
	_graph.clear()
	_built = false


func keep_out() -> Array:
	return _keep_out


func clear_segment(start: Vector2, finish: Vector2) -> bool:
	for circle: Array in _keep_out:
		var centre: Vector2 = circle[0]
		var reach: float = float(circle[1]) + _radius + _margin
		if start.distance_to(centre) >= reach and Geometry2D.get_closest_point_to_segment(centre, start, finish).distance_to(centre) < reach:
			return false
	var pose := _boat.global_transform
	pose.origin = start
	return not _boat.test_move(pose, finish - start, null, _margin, true)


func route(start: Vector2, finish: Vector2) -> PackedVector2Array:
	if clear_segment(start, finish):
		return PackedVector2Array([finish])
	if not _built:
		_build_graph()
	var start_id := _add_endpoint(start)
	var finish_id := _add_endpoint(finish)
	var path := _graph.get_point_path(start_id, finish_id)
	_graph.remove_point(start_id)
	_graph.remove_point(finish_id)
	if not path.is_empty():
		path.remove_at(0)
	return path


## Builds the graph now (about a tenth of a second), so the first route later costs nothing.
func warm_up() -> void:
	if not _built:
		_build_graph()


func _add_endpoint(point: Vector2) -> int:
	var neighbors := _graph.get_point_ids()
	var id := _graph.get_available_point_id()
	_graph.add_point(id, point)
	for other in neighbors:
		if clear_segment(point, _graph.get_point_position(other)):
			_graph.connect_points(id, other)
	return id


func _build_graph() -> void:
	_built = true
	for node in _world.find_children("*", "CollisionShape2D", true, false):
		var collider := node as CollisionShape2D
		var body := collider.get_parent() as StaticBody2D
		if collider.disabled or body == null or (body.collision_layer & _boat.collision_mask) == 0:
			continue
		if collider.shape is CircleShape2D:
			var circle := collider.shape as CircleShape2D
			var scale_factor := collider.global_scale.abs()
			# Tangent chords between adjacent vertices clear the rock plus the hull.
			var radius := (circle.radius * maxf(scale_factor.x, scale_factor.y) + _radius + _margin + CLEARANCE) / cos(PI / CIRCLE_STEPS)
			for step in range(CIRCLE_STEPS):
				var point := collider.global_position + Vector2.from_angle(TAU * step / CIRCLE_STEPS) * radius
				_add_waypoint(point)
		elif collider.shape is RectangleShape2D:
			var rectangle := collider.shape as RectangleShape2D
			var half_size := rectangle.size * 0.5 * collider.global_scale.abs() + Vector2.ONE * (_radius + _margin + CLEARANCE)
			for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var offset: Vector2 = half_size * corner
				_add_waypoint(collider.global_position + offset.rotated(collider.global_rotation))
	for circle: Array in _keep_out:
		var radius := (float(circle[1]) + _radius + _margin + CLEARANCE) / cos(PI / CIRCLE_STEPS)
		for step in range(CIRCLE_STEPS):
			_add_waypoint((circle[0] as Vector2) + Vector2.from_angle(TAU * step / CIRCLE_STEPS) * radius)


func _add_waypoint(point: Vector2) -> void:
	# Another rock, the boundary or a whirlpool can cover a candidate on a nearby shape.
	for circle: Array in _keep_out:
		if point.distance_to(circle[0]) < float(circle[1]) + _radius + _margin:
			return
	if clear_segment(point, point):
		_add_endpoint(point)
