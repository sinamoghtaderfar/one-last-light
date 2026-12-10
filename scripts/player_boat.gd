class_name RescueBoat
extends CharacterBody2D
## The boat owns movement and its manifest. Currency and round results live in GameManager.

signal passenger_count_changed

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


func _ready() -> void:
	capacity = initial_capacity
	queue_redraw()


func _process(delta: float) -> void:
	_engine_time += delta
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
	move_and_slide()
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


func reset_boat(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	heading = PI
	_collision_flash = 0.0
	passengers.clear()
	controls_enabled = true
	passenger_count_changed.emit()
	queue_redraw()


func is_full() -> bool:
	return passengers.size() >= capacity


func _draw() -> void:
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
