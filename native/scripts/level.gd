class_name DoodleLevel
extends Node3D

var data: Dictionary
var start: Vector3
var flight_bounds: Rect2
var spawns: Array[Vector3] = []
var snipers: Array[Vector3] = []
var pickup_spots: Array[Vector3] = []
var breakables: Dictionary = {}
var movers: Array[Node3D] = []
var elapsed = 0.0
var map_animations: Array[Dictionary] = []

func keep_flyer_in_bounds(point: Vector3) -> Vector3:
	return Vector3(clampf(point.x, flight_bounds.position.x, flight_bounds.end.x), point.y,
		clampf(point.z, flight_bounds.position.y, flight_bounds.end.y))

func load_map(key: String, arena: bool = false) -> void:
	data = ReferenceAssets.read_json(key + ("_arena" if arena else ""))
	ReferenceAssets.set_map_style(data.get("style", {}))
	start = ReferenceAssets.vector(data.player_start)
	# Port maps start their collider list with the floor. Original maps have authored limits.
	var floor_box: Dictionary = data.boxes[0]
	var map_limits: Dictionary = data.get("bounds", {})
	if key == "district":
		map_limits = {"minX": -55, "maxX": 55, "minZ": -55, "maxZ": 55}
	elif key == "mexico":
		map_limits = {"minX": -62, "maxX": 62, "minZ": -62, "maxZ": 62}
	var min_flight := Vector2(map_limits.get("minX", floor_box.min[0]), map_limits.get("minZ", floor_box.min[2]))
	var max_flight := Vector2(map_limits.get("maxX", floor_box.max[0]), map_limits.get("maxZ", floor_box.max[2]))
	flight_bounds = Rect2(min_flight, max_flight - min_flight).grow(-4.0)
	for p in data.spawns:
		spawns.append(ReferenceAssets.vector(p))
	for p in data.snipers:
		snipers.append(ReferenceAssets.vector(p))
	for p in data.pickups:
		pickup_spots.append(ReferenceAssets.vector(p))
	var geometry = Node3D.new()
	add_child(geometry)
	for item in data.children:
		geometry.add_child(ReferenceAssets.build(item))
	for br in data.breakables:
		breakables[int(br.id)] = {"visual": geometry.get_child(int(br.node)), "hp": float(br.hp), "kind": br.kind, "body": null, "position": ReferenceAssets.vector(br.position)}
	for box in data.boxes:
		var body = StaticBody3D.new()
		var shape = CollisionShape3D.new()
		var low = ReferenceAssets.vector(box.min)
		var high = ReferenceAssets.vector(box.max)
		# Round props on the port maps collide as upright cylinders; everything else is a box.
		if box.get("shape", "box") == "cylinder":
			var round = CylinderShape3D.new()
			round.radius = float(box.radius)
			round.height = high.y - low.y
			shape.shape = round
		else:
			var bounds = BoxShape3D.new()
			bounds.size = high - low
			shape.shape = bounds
		body.position = (low + high) * 0.5
		body.set_meta("no_grapple", box.no_grapple)
		body.set_meta("no_shoot", box.no_shoot)
		body.set_meta("breakable", int(box.breakable))
		body.add_child(shape)
		add_child(body)
		if int(box.breakable) >= 0:
			breakables[int(box.breakable)].body = body
	for i in data.movers:
		var mover = geometry.get_child(int(i))
		movers.append(mover)
		var body = AnimatableBody3D.new()
		body.collision_layer = 16
		body.collision_mask = 0
		body.sync_to_physics = false
		var shape = CollisionShape3D.new()
		var box = BoxShape3D.new()
		box.size = Vector3(3.0, 0.2, 3.0)
		shape.shape = box
		body.add_child(shape)
		mover.add_child(body)

	for target in data.get("grapple_targets", []):
		var mover = geometry.get_child(int(target.node))
		var body = AnimatableBody3D.new()
		body.collision_layer = 16
		body.collision_mask = 0
		body.sync_to_physics = false
		var shape = CollisionShape3D.new()
		var sphere = SphereShape3D.new()
		sphere.radius = float(target.radius)
		shape.shape = sphere
		body.add_child(shape)
		mover.add_child(body)
	for animation in data.get("animations", []):
		var entry: Dictionary = animation.duplicate()
		entry.visual = geometry.get_child(int(entry.node))
		if entry.has("rope"):
			entry.rope_visual = geometry.get_child(int(entry.rope))
		map_animations.append(entry)
	animate_at(0.0)

# Parameters and equations come from the deployed original Jungle builder.
func animate_at(time: float) -> void:
	for animation in map_animations:
		var visual: Node3D = animation.visual
		match animation.type:
			"vine":
				var anchor = ReferenceAssets.vector(animation.anchor)
				var angle = 0.45 * sin(time * 1.1 + float(animation.phase))
				var reach = sin(angle) * float(animation.length)
				visual.position = anchor + Vector3(reach * cos(float(animation.yaw)), -cos(angle) * float(animation.length), reach * sin(float(animation.yaw)))
				visual.rotation.y = time * 0.6
				var rope: Node3D = animation.rope_visual
				var toward = visual.position - anchor
				rope.position = (anchor + visual.position) * 0.5
				rope.quaternion = Quaternion(Vector3.UP, toward.normalized())
				rope.scale = Vector3(0.07, toward.length(), 0.07)
			"bird":
				var angle = float(animation.direction) * time * float(animation.speed) + float(animation.phase)
				var next = angle + float(animation.direction) * 0.05
				var radius = float(animation.radius)
				var height = float(animation.height)
				visual.position = Vector3(cos(angle) * radius, height + sin(angle * 1.7) * 2.5, sin(angle) * radius * 0.8)
				visual.look_at(Vector3(cos(next) * radius, height + sin(next * 1.7) * 2.5, sin(next) * radius * 0.8), Vector3.UP, true)
				var flap = sin(time * 7 + float(animation.phase)) * 0.55
				visual.get_child(3).rotation.z = flap
				visual.get_child(4).rotation.z = -flap
			"flame":
				visual.scale = Vector3(1 + sin(time * 9 + float(animation.x)) * 0.12, 1 + sin(time * 13 + float(animation.z)) * 0.25, 1 + cos(time * 11) * 0.12)
				visual.rotation.y = time * 2

func _physics_process(delta: float) -> void:
	if not get_parent().get_parent().playing:
		return
	elapsed += delta
	animate_at(elapsed)
	for i in movers.size():
		var a = elapsed * (0.11 + i * 0.01) + i * 2.1
		var radius = 30.0 + i * 8.0
		var h = (26.0 if data.key == "mexico" else 30.0) + i * 6.0
		var pos = Vector3(cos(a) * radius, h + sin(a * 2.3) * 3.0, sin(a) * radius * 0.7)
		var next = Vector3(cos(a + 0.05) * radius, h + sin((a + 0.05) * 2.3) * 3.0, sin(a + 0.05) * radius * 0.7)
		movers[i].position = pos
		movers[i].look_at(next, Vector3.UP, true)

func hit_prop(body: Object, amount: float, broadcast: bool = true) -> void:
	var id = int(body.get_meta("breakable", -1))
	if id < 0 or not breakables.has(id):
		return
	var prop: Dictionary = breakables[id]
	prop.hp -= amount
	if prop.hp <= 0:
		get_parent().get_parent().burst(prop.position, 3, 22)
		get_parent().get_parent().sound.play_effect("smash", prop.position)
		prop.visual.visible = false
		prop.body.queue_free()
		if prop.kind == "pinata":
			get_parent().get_parent().spawn_pickup("health", prop.position)
		if broadcast and get_parent().get_parent().network.in_match:
			get_parent().get_parent().network.send_packet({"type": "broken", "id": id})
		breakables.erase(id)
