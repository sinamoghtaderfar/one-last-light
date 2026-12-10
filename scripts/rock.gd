class_name NavigationRock
extends StaticBody2D
## The exported radius controls both the navigation obstacle and its drawing: the rock art is
## scaled so its solid stone has the collision circle's area and is centred on it.

@export var radius: float = 25.0
## Which of the eight rock illustrations to show; -1 picks one from the rock's place in the scene.
@export_range(-1, 7) var variant: int = -1


func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle
	queue_redraw()


func art_index() -> int:
	return variant if variant >= 0 else get_index() % GameArt.ROCKS.size()


func _draw() -> void:
	var index := art_index()
	var texture: Texture2D = GameArt.ROCKS[index]
	var scale: float = radius / GameArt.ROCK_BODY_RADIUS[index]
	draw_texture_rect(texture, Rect2(-GameArt.ROCK_BODY_CENTER[index] * scale, texture.get_size() * scale), false)
