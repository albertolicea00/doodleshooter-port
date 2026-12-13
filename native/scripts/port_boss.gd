class_name DoodlePortBoss
extends DoodleEnemy

const WINDUP = 1.0
const SWEEP_WIDTH = 2.6
const COMPASS_RADIUS = 8.0
const INK_WIDTH = 3.0
const FLIGHT_CENTER = Vector3(0, 1.7, 0)
var warning: MeshInstance3D
var attack_from := Vector3.ZERO
var attack_to := Vector3.ZERO

func think_boss(delta: float, target: Vector3, distance: float) -> void:
	if attack.is_empty():
		if kind == "paper_plane":
			var angle: float = elapsed * 0.36 + strafe * 1.3
			var orbit := target + Vector3(sin(angle) * 10, 4.0 + sin(elapsed * 1.6), cos(angle) * 10)
			var destination: Vector3 = game.flyer_spawn_point(orbit)
			velocity = velocity.lerp((destination - global_position).limit_length(float(stats.speed)), minf(1.0, delta * 3))
		else:
			follow(target, delta)
		if cooldown <= 0 and target_los and distance < float(stats.range):
			prepare_attack(target)
		return

	attack_time += delta
	velocity.x = move_toward(velocity.x, 0, delta * 24)
	velocity.z = move_toward(velocity.z, 0, delta * 24)
	if kind == "paper_plane":
		velocity.y = move_toward(velocity.y, 0, delta * 24)
	var progress := clampf(attack_time / WINDUP, 0.0, 1.0)
	var path := attack_to - attack_from
	model.rotation.y = atan2(path.x, path.z)
	match kind:
		"ruler":
			var blade := model.get_node("ruler_blade") as Node3D
			blade.rotation.z = lerpf(0.0, -1.25, progress) if not attack_done else lerpf(-1.25, 0.0, smoothstep(1.0, 2.0, attack_time))
			if attack_time >= WINDUP and not attack_done:
				attack_done = true
				if in_strip(target, SWEEP_WIDTH):
					strike(target)
			if attack_time >= 2.0:
				finish_attack()
		"compass":
			if not attack_done:
				var radius := lerpf(1.6, COMPASS_RADIUS, progress)
				warning.scale = Vector3(radius, 1.0, radius)
				model.rotation.y += progress * TAU
			if attack_time >= WINDUP and not attack_done:
				attack_done = true
				if absf(target.y - attack_from.y) < 1.8 and flat_distance(target, attack_from) <= COMPASS_RADIUS:
					strike(target)
			if attack_time >= 2.1:
				finish_attack()
		"stapler":
			var lid := model.get_node("stapler_lid") as Node3D
			lid.rotation.x = -sin(clampf((attack_time - WINDUP) / 1.4, 0.0, 1.0) * PI) * 0.65
			if shots < 3 and attack_time >= WINDUP + shots * 0.14:
				launch_at_mark(0.11 * (shots - 1), 27.0)
				shots += 1
			if not attack_done and attack_time >= 1.55:
				attack_done = true
				drop_staples()
			if attack_time >= 2.4:
				finish_attack()
		"highlighter":
			if attack_time >= WINDUP:
				if in_strip(target, INK_WIDTH):
					game.player.ink_slow_time = 0.2
					if not attack_done:
						attack_done = true
						strike(target)
				if attack_time >= 3.6:
					finish_attack()
		"paper_plane":
			if attack_time >= WINDUP and attack_time < 1.85 and not attack_done:
				var remaining := attack_to - (global_position + FLIGHT_CENTER)
				velocity = remaining.limit_length(34.0 * delta) / delta
				model.rotation.x = -0.30
				if remaining.length() < 0.8 or is_on_wall() or is_on_floor() or is_on_ceiling():
					attack_done = true
				if game.player.camera.global_position.distance_to(global_position + FLIGHT_CENTER) < 1.9:
					attack_done = true
					strike(target)
			elif attack_time >= 1.85 or attack_done:
				model.rotation.x = move_toward(model.rotation.x, 0.0, delta * 2.0)
			if attack_time >= 2.65:
				finish_attack()
		"binder":
			var opening := smoothstep(0.55, 1.0, attack_time) * (1.0 - smoothstep(2.4, 2.85, attack_time))
			(model.get_node("cover_l") as Node3D).rotation.y = -1.8 * opening
			(model.get_node("cover_r") as Node3D).rotation.y = 1.8 * opening
			if shots < 5 and attack_time >= WINDUP + shots * 0.09:
				launch_at_mark(0.14 * (shots - 2), 22.0)
				shots += 1
			if attack_time >= 2.85:
				finish_attack()
	if is_instance_valid(warning) and attack_time >= WINDUP and kind != "highlighter":
		warning.visible = false

func prepare_attack(target: Vector3) -> void:
	begin_attack(kind)
	attack_from = global_position
	var reach := 14.0 if kind == "ruler" else 20.0
	var heading := (target - attack_from).slide(Vector3.UP).normalized()
	var floor_start := attack_from + Vector3.UP * 0.18
	attack_to = clipped_point(floor_start, floor_start + heading * reach)
	match kind:
		"ruler", "highlighter":
			var width := SWEEP_WIDTH if kind == "ruler" else INK_WIDTH
			var length := flat_distance(attack_from, attack_to)
			warning = PortBossDesigns.box(self, Vector3(width, 0.04, maxf(0.1, length)), Vector3.ZERO, 1 if kind == "ruler" else 6, true)
			warning.top_level = true
			warning.global_position = (floor_start + attack_to) * 0.5
			warning.rotation.y = atan2(heading.x, heading.z)
		"compass":
			warning = MeshInstance3D.new()
			var ring := TorusMesh.new()
			ring.inner_radius = 0.94
			ring.outer_radius = 1.0
			warning.mesh = ring
			warning.material_override = ReferenceAssets.material(9, true)
			add_child(warning)
			warning.top_level = true
			warning.global_position = floor_start
		"paper_plane", "stapler", "binder":
			attack_from += FLIGHT_CENTER if kind == "paper_plane" else Vector3.UP * 1.3
			attack_to = clipped_point(attack_from, game.player.camera.global_position)
			warning = game.make_line(1, 0.055)
			warning.reparent(self)
			warning.top_level = true
			game.line_between(warning, attack_from, attack_to)
	game.sound.play_effect("fuse", global_position)

func strike(target: Vector3) -> void:
	var eye: Vector3 = game.player.camera.global_position
	if clipped_point(global_position + Vector3.UP, eye).distance_to(eye) > 0.2:
		return
	game.player.take_damage(float(stats.dmg) * game.damage_modifier)
	var push := (target - global_position).slide(Vector3.UP).normalized()
	game.player.velocity += push * 7.0

func launch_at_mark(angle: float, speed: float) -> void:
	var origin := global_position + Vector3.UP * 1.3
	var direction := (attack_to - origin).normalized().rotated(Vector3.UP, angle)
	var shot: MeshInstance3D = game.fire_projectile(origin, direction, speed, float(stats.dmg) * game.damage_modifier)
	shot.mesh = null
	if kind == "binder":
		PortBossDesigns.box(shot, Vector3(0.23, 0.48, 0.035), Vector3.ZERO, 8)
	else:
		for side in [-1, 1]:
			PortBossDesigns.box(shot, Vector3(0.045, 0.32, 0.045), Vector3(side * 0.084, 0.0, 0.0), 2)
		PortBossDesigns.box(shot, Vector3(0.21, 0.055, 0.045), Vector3(0.0, 0.16, 0.0), 2)

func drop_staples() -> void:
	var path := (attack_to - attack_from).slide(Vector3.UP)
	if path.length() < 4.0:
		return
	var across := path.normalized().cross(Vector3.UP)
	for lane in range(-1, 2):
		var candidate := attack_from + path * 0.73 + across * lane * 2.5
		var floor := raw_hit(candidate + Vector3.UP * 2.0, candidate - Vector3.UP * 5.0)
		if floor.is_empty() or floor.normal.y < 0.65:
			continue
		var at: Vector3 = floor.position + Vector3.UP * 0.8
		if at.distance_to(game.player.global_position + Vector3.UP * 0.8) < 1.5:
			continue
		if clipped_point(attack_from, at).distance_to(at) > 0.2:
			continue
		var staple := StaticBody3D.new()
		staple.set_meta("no_grapple", true)
		staple.collision_mask = 0
		for side in [-1, 1]:
			add_staple_piece(staple, Vector3(0.19, 1.6, 0.25), Vector3(side * 0.55, 0, 0))
		add_staple_piece(staple, Vector3(1.3, 0.22, 0.25), Vector3(0, 0.69, 0))
		game.add_child(staple)
		staple.global_position = at
		staple.rotation.y = atan2(path.x, path.z)
		game.effects.append({"node": staple, "life": 4.0})

func add_staple_piece(staple: StaticBody3D, dimensions: Vector3, at: Vector3) -> void:
	PortBossDesigns.box(staple, dimensions, at, 2)
	var collision := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = dimensions
	collision.shape = bounds
	collision.position = at
	staple.add_child(collision)

func in_strip(target: Vector3, width: float) -> bool:
	if absf(target.y - attack_from.y) > 1.4:
		return false
	var path := (attack_to - attack_from).slide(Vector3.UP)
	var offset := (target - attack_from).slide(Vector3.UP)
	var along := offset.dot(path.normalized())
	return along >= 0.0 and along <= path.length() and absf(offset.cross(path.normalized()).y) <= width * 0.5

func flat_distance(from: Vector3, to: Vector3) -> float:
	return (to - from).slide(Vector3.UP).length()

func raw_hit(from: Vector3, to: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1 | 16, [get_rid()]))

func clipped_point(from: Vector3, to: Vector3) -> Vector3:
	var hit := raw_hit(from, to)
	return to if hit.is_empty() else hit.position

func finish_attack() -> void:
	if is_instance_valid(warning):
		warning.queue_free()
		warning = null
	end_attack()

func take_damage(amount: float, point: Vector3 = Vector3.INF) -> void:
	if kind == "binder" and (attack.is_empty() or attack_time < 0.78 or attack_time > 2.65):
		var toward: Vector3 = (game.player.global_position - global_position).slide(Vector3.UP).normalized()
		if model.global_basis.z.normalized().dot(toward) > 0.5:
			amount *= 0.25
			game.sound.play_effect("shieldHit", global_position)
	super.take_damage(amount, point)
