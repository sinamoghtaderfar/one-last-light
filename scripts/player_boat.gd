class_name RescueBoat
extends CharacterBody2D
## The boat owns movement and its manifest. Currency and round results live in GameManager.

signal passenger_count_changed
## The sinking animation has ended: the boat is under water (see start_sinking).
signal sank

@export_category("Handling")
@export var base_speed: float = 100.0
@export var acceleration: float = 300.0
@export var deceleration: float = 240.0
@export var pickup_radius: float = 48.0
@export var proximity_radius: float = 64.0
@export var turn_speed: float = 10.0
@export_category("Upgrades")
@export_range(1, 12) var initial_capacity: int = 1
@export var speed_bonus_per_level: float = 0.18

var capacity: int = 1
var passengers: Array[Survivor] = []
var speed_multiplier: float = 1.0
var controls_enabled: bool = true
var heading: float = PI
## Owned engine upgrades. From level 1 the stern shows an exhaust while the boat moves.
var speed_level: int = 0
## Set while the "engine upgraded" moment is on screen: a big exhaust even at rest.
var showcase_exhaust: bool = false
var _collision_flash: float = 0.0
var _engine_time: float = 0.0
## The level's whirlpools (set by the game manager). Their current carries the boat while it sails.
var whirlpools: Array[Whirlpool] = []
## The current that moved the boat in the last physics step, in px/s (zero outside every whirlpool).
var drift: Vector2 = Vector2.ZERO
## Seconds the boat takes to go under once its centre reaches a whirlpool's core.
const SINK_SECONDS := 1.3
## The boat is being pulled under: no controls, no current, the animation plays once.
var sinking: bool = false
var _sink_time: float = 0.0
var _sink_from: Vector2 = Vector2.ZERO
var _sink_centre: Vector2 = Vector2.ZERO
var _sink_reported: bool = false


func _ready() -> void:
	capacity = initial_capacity
	queue_redraw()


func _process(delta: float) -> void:
	_engine_time += delta
	if sinking:
		_advance_sinking(delta)
		return
	if speed_level > 0 and (showcase_exhaust or velocity.length_squared() > 100.0):
		queue_redraw()


func _physics_process(delta: float) -> void:
	if not controls_enabled:
		velocity = Vector2.ZERO
		queue_redraw()
		return
	var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var desired_velocity := movement * base_speed * speed_multiplier
	var rate := acceleration if movement.length_squared() > 0.0 else deceleration
	velocity = velocity.move_toward(desired_velocity, rate * delta)
	# A whirlpool's current carries the water, and the boat with it: it is added to the boat's own
	# velocity for the move and taken off again afterwards. The keys still steer the boat relative
	# to the water, so a boat heading straight out at full speed always gains ground (the current
	# stays below the starting speed, see Whirlpool).
	drift = current_at(global_position)
	velocity += drift
	move_and_slide()
	velocity = (velocity - drift).limit_length(base_speed * speed_multiplier)
	_collision_flash = maxf(0.0, _collision_flash - delta)
	if get_slide_collision_count() > 0:
		_collision_flash = 0.18
	if velocity.length_squared() > 16.0:
		heading = lerp_angle(heading, velocity.angle(), minf(turn_speed * delta, 1.0))
	queue_redraw()


## The economy owns the real values; the boat only applies them. capacity is the total seat count.
func apply_upgrades(total_capacity: int, speed_level: int) -> void:
	capacity = maxi(total_capacity, 1)
	self.speed_level = maxi(speed_level, 0)
	speed_multiplier = 1.0 + self.speed_level * speed_bonus_per_level
	passenger_count_changed.emit()
	queue_redraw()


func try_board(survivor: Survivor) -> bool:
	if not is_instance_valid(survivor) or is_full():
		return false
	if global_position.distance_to(survivor.global_position) > pickup_radius:
		return false
	if not survivor.pick_up():
		return false
	passengers.append(survivor)
	passenger_count_changed.emit()
	queue_redraw()
	return true


func unload_passengers() -> Array[Survivor]:
	var delivered: Array[Survivor] = passengers.duplicate()
	# Clear the manifest before signals fire so every observer sees the same state.
	passengers.clear()
	for survivor in delivered:
		if is_instance_valid(survivor):
			survivor.deliver()
	passenger_count_changed.emit()
	queue_redraw()
	return delivered


## The summed current of every whirlpool at a point (zero outside them all).
func current_at(point: Vector2) -> Vector2:
	var total := Vector2.ZERO
	for whirlpool in whirlpools:
		if is_instance_valid(whirlpool) and whirlpool.visible:
			total += whirlpool.current_at(point)
	return total


## The boat reached a whirlpool's core: the controls go off and it spirals into the eye, spinning
## faster and shrinking under the water. `sank` is emitted once, at the end. A second call does nothing.
func start_sinking(centre: Vector2) -> void:
	if sinking:
		return
	sinking = true
	controls_enabled = false
	velocity = Vector2.ZERO
	drift = Vector2.ZERO
	_sink_time = 0.0
	_sink_from = global_position
	_sink_centre = centre
	_sink_reported = false
	queue_redraw()


## 0 while afloat, rising to 1 when the boat is fully under.
func sink_progress() -> float:
	return clampf(_sink_time / SINK_SECONDS, 0.0, 1.0) if sinking else 0.0


func _advance_sinking(delta: float) -> void:
	_sink_time = minf(_sink_time + delta, SINK_SECONDS)
	var progress := sink_progress()
	global_position = _sink_from.lerp(_sink_centre, 1.0 - pow(1.0 - progress, 2.0))
	heading = wrapf(heading - delta * (5.0 + 16.0 * progress), -PI, PI) # Turns with the water, faster and faster.
	queue_redraw()
	if progress >= 1.0 and not _sink_reported:
		_sink_reported = true
		sank.emit()


func reset_boat(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	drift = Vector2.ZERO
	sinking = false
	_sink_time = 0.0
	_sink_reported = false
	heading = PI
	_collision_flash = 0.0
	passengers.clear()
	controls_enabled = true
	passenger_count_changed.emit()
	queue_redraw()


func is_full() -> bool:
	return passengers.size() >= capacity


func _draw() -> void:
	if sinking:
		_draw_sinking()
		return
	var accent := Color("ffca79") if is_full() else Color("7fe0d8")
	# This faint ring exposes the actual interaction range during route planning.
	draw_arc(Vector2.ZERO, pickup_radius, 0.0, TAU, 48, Color(accent, 0.13), 1.0, true)
	draw_set_transform(Vector2.ZERO, heading)
	var moving := velocity.length_squared() > 100.0
	if moving:
		var wake_length := clampf(velocity.length() * 0.11, 3.0, 26.0)
		draw_line(Vector2(-24, -5), Vector2(-26 - wake_length, -10), Color(0.65, 0.88, 0.91, 0.32), 1.5, true)
		draw_line(Vector2(-24, 5), Vector2(-26 - wake_length, 10), Color(0.65, 0.88, 0.91, 0.32), 1.5, true)
	if speed_level > 0 and (moving or showcase_exhaust):
		_draw_exhaust(2.0 if showcase_exhaust else 1.0)
	# The boat illustration for the seats bought (1-, 2- or 3-Seat-Boat). The art's bow points left,
	# so it is turned half a turn to point along the heading; it is centred on the hull's collision.
	var texture: Texture2D = GameArt.BOATS[clampi(capacity, 1, GameArt.BOATS.size()) - 1]
	draw_set_transform(Vector2.ZERO, heading + PI, Vector2.ONE * GameArt.BOAT_SCALE)
	var tint := Color(1.0, 0.62, 0.58) if _collision_flash > 0.0 else Color.WHITE
	draw_texture(texture, -texture.get_size() * 0.5, tint)
	# A rescued survivor sits on a seat: orange life jacket and a head, so a loaded boat is obvious.
	for index in range(mini(passengers.size(), GameArt.BOAT_SEATS.size())):
		var spot: Vector2 = GameArt.BOAT_SEATS[index]
		draw_circle(spot, 9.0, Color("ff8a2a"))
		draw_circle(spot, 5.5, Color("f5d7b0"))
		draw_arc(spot, 9.0, 0.0, TAU, 16, Color("5a2a2e"), 2.0, true)
	draw_set_transform(Vector2.ZERO)
	# Passenger badge above the boat (never rotated): one green person per survivor aboard.
	if not passengers.is_empty():
		var count := passengers.size()
		var width := 10.0 + count * 14.0
		draw_style_box(GameArt.style(GameArt.HEADER_FILL.darkened(0.2), GameArt.HEADER_BORDER, 9), Rect2(Vector2(-width * 0.5, -36), Vector2(width, 18)))
		for index in range(count):
			GameArt.draw_centered(self, GameArt.PERSON_PICKED_UP, Vector2(-width * 0.5 + 12.0 + index * 14.0, -27), 14.0)


## The boat going under: the real boat art (with its passengers) turning and shrinking into the eye,
## fading as it sinks, with rings of foam spreading where it went down.
func _draw_sinking() -> void:
	var progress := sink_progress()
	for ring in range(3):
		var wave := fposmod(progress * 1.6 - ring * 0.28, 1.0) if progress * 1.6 >= ring * 0.28 else -1.0
		if wave >= 0.0:
			draw_arc(Vector2.ZERO, 8.0 + wave * 30.0, 0.0, TAU, 32, Color(GameArt.LIGHT, 0.55 * (1.0 - wave)), 2.0, true)
	var size := 1.0 - smoothstep(0.15, 1.0, progress) * 0.85
	var fade := 1.0 - smoothstep(0.55, 1.0, progress)
	var texture: Texture2D = GameArt.BOATS[clampi(capacity, 1, GameArt.BOATS.size()) - 1]
	draw_set_transform(Vector2.ZERO, heading + PI, Vector2.ONE * GameArt.BOAT_SCALE * size)
	draw_texture(texture, -texture.get_size() * 0.5, Color(0.75, 0.88, 0.95, fade))
	for index in range(mini(passengers.size(), GameArt.BOAT_SEATS.size())):
		draw_circle(GameArt.BOAT_SEATS[index], 9.0, Color("ff8a2a", fade))
	draw_set_transform(Vector2.ZERO)
	if progress > 0.7:
		var splash := (progress - 0.7) / 0.3
		for spray in range(8):
			var direction := Vector2.from_angle(TAU * spray / 8.0 + 0.3)
			draw_circle(direction * (6.0 + splash * 16.0), 2.6 * (1.0 - splash) + 0.6, Color(GameArt.LIGHT, 0.8 * (1.0 - splash)))


## Puffs of engine exhaust drifting back from the stern; bigger during the upgrade showcase.
func _draw_exhaust(strength: float) -> void:
	var puffs := 5 + speed_level * 2
	for index in range(puffs):
		var phase := fposmod(_engine_time * (1.6 + 0.4 * speed_level) + index / float(puffs), 1.0)
		var side := -1.0 if index % 2 == 0 else 1.0
		var point := Vector2(-27.0 - phase * 26.0 * strength, side * (3.0 + phase * 5.0))
		var radius := (2.0 + phase * 4.5) * (0.7 + 0.3 * strength)
		var color := Color("ffb35c").lerp(Color("b8c4c8"), phase)
		draw_circle(point, radius, Color(color, (1.0 - phase) * 0.75))
	draw_circle(Vector2(-26, 0), 2.6 * strength, Color("ffcf6b", 0.9))
