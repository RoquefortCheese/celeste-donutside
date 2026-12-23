class_name Util

static func randv3(scale: float = 1) -> Vector3:
	return Vector3(randf(), randf(), randf()) * scale

static func flatten(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)

static func posheight(pos: Vector2, height: float = 0) -> Vector3:
	return Vector3(pos.x, height, pos.y)
