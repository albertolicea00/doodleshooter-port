class_name DoodlePortEnemy
extends DoodleEnemy

var patient: DoodleEnemy
var scan_time := 0.0
var retreat_point := Vector3.ZERO
var stolen_slot := -1
var stolen_rounds := 0
var smoke_cooldown := 0.0

func think_gun(delta: float, target: Vector3, distance: float) -> void:
	match kind:
		"pocket_picker":
			think_picker(delta, target, distance)
		"chalk_puffer":
			think_puffer(delta, target, distance)
		"scrap_spider":
			think_spider(delta, target, distance)
		"skater":
			think_rusher(delta, target, distance)
		"slinger":
			think_slinger(delta, target, distance)
		"blotter":
			think_blotter(delta, target, distance)
		"ram":
			think_ram(delta, target, distance)
		"medic":
			think_medic(delta, target)
		_:
			super.think_gun(delta, target, distance)

func think_picker(delta: float, target: Vector3, distance: float) -> void:
	if attack == "escape":
		if retreat(delta, 3.0, 1.2):
			attack = ""
			cooldown = 0.9
		return
	var player: DoodlePlayer = game.player
	if stolen_rounds > 0 or player.reserves[player.weapon_index] <= 0 or attack == "slash":
		think_rusher(delta, target, distance)
		return
	if not target_los or distance > 1.25 or cooldown > 0.0:
		follow(target, delta)
		return
	if player.try_block_melee(global_position):
		yank(target)
		cooldown = 1.8
		return
	stolen_slot = player.weapon_index
	var magazine := int(player.weapons[player.weapon_names[stolen_slot]].magazine)
	var grab := clampi(ceili(magazine * 0.45), 1, 12)
	stolen_rounds = mini(player.reserves[stolen_slot], grab)
	player.reserves[stolen_slot] -= stolen_rounds
	(model.get_node("loot_pack") as Node3D).scale = Vector3.ONE * 1.38
	game.hud.popup(tr("Ammo stolen: %d") % stolen_rounds)
	game.sound.play_effect("pickup", global_position)
	begin_attack("escape")
	retreat_point = find_retreat(target)
	path_timer = 0.0

func think_puffer(delta: float, target: Vector3, distance: float) -> void:
	smoke_cooldown -= delta
	if attack == "hide":
		if retreat(delta, 3.7, 1.15):
			attack = ""
		return
	if attack.is_empty():
		if not target_los or distance > 8.0 or smoke_cooldown > 0.0:
			super.think_gun(delta, target, distance)
			return
		begin_attack("panic")
		burst_left = 0
		game.sound.play_effect("fuse", global_position)
	attack_time += delta
	brake(delta)
	if attack_time < 0.28:
		return
	if game.smokes.size() + game.grenades.size() < 5:
		var toward := (target - global_position).slide(Vector3.UP).normalized()
		game.throw_grenade(global_position + Vector3.UP * 0.95, toward * 2.8 + Vector3.UP * 3.3, false, true)
	smoke_cooldown = 11.0
	begin_attack("hide")
	retreat_point = find_retreat(target)
	path_timer = 0.0

func retreat(delta: float, duration: float, speed_factor: float) -> bool:
	attack_time += delta
	if global_position.distance_to(retreat_point) > 1.2:
		follow(retreat_point, delta, speed_factor)
		if Vector2(velocity.x, velocity.z).length_squared() > 0.3:
			model.rotation.y = atan2(velocity.x, velocity.z)
	else:
		brake(delta)
	if attack_time >= duration:
		path_timer = 0.0
		return true
	return false

func find_retreat(target: Vector3) -> Vector3:
	var navigation := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(navigation) == 0:
		return global_position
	var eye: Vector3 = game.player.camera.global_position
	var space := get_world_3d().direct_space_state
	var chosen := global_position
	var best := -INF
	var away := (global_position - target).slide(Vector3.UP).normalized()
	for angle in [0.0, -0.55, 0.55, -1.1, 1.1]:
		var goal := global_position + away.rotated(Vector3.UP, angle) * 10.0
		var route := NavigationServer3D.map_get_path(navigation, global_position, goal, true)
		if route.size() < 2:
			continue
		var candidate := route[route.size() - 1]
		if candidate.distance_to(global_position) < 2.0:
			continue
		var cover := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, candidate + Vector3.UP, 1 | 16))
		var score := candidate.distance_to(target) - candidate.distance_to(goal) * 0.5
		if not cover.is_empty():
			score += 12.0
		if score > best:
			best = score
			chosen = candidate
	return chosen

func think_spider(delta: float, target: Vector3, distance: float) -> void:
	if attack.is_empty():
		if not target_los or distance > 1.75 or cooldown > 0.0:
			follow(target, delta)
			return
		begin_attack("pounce")
		attack_direction = (target - global_position).slide(Vector3.UP).normalized()
	attack_time += delta
	if attack_time >= 0.16 and attack_time < 0.40 and not attack_done:
		if distance <= 0.95 and target_los:
			attack_done = true
			brake(delta)
			if game.player.try_block_melee(global_position):
				yank(target)
			else:
				game.player.take_damage(float(stats.dmg) * game.damage_modifier)
		else:
			velocity.x = attack_direction.x * 6.8
			velocity.z = attack_direction.z * 6.8
	else:
		brake(delta)
	if attack_time >= 0.58:
		attack = ""
		cooldown = 1.35

func animate(delta: float) -> void:
	if kind != "scrap_spider":
		super.animate(delta)
		return
	var legs := model.get_node("spider_legs")
	var stride := clampf(Vector2(velocity.x, velocity.z).length() / 3.0, 0.0, 1.0)
	for index in legs.get_child_count():
		var leg := legs.get_child(index) as Node3D
		var lift := sin(elapsed * 29.0 + index * PI) * stride
		leg.rotation.y = float(leg.get_meta("rest_yaw")) + lift * 0.25
		leg.rotation.z = lift * 0.10

func think_slinger(delta: float, target: Vector3, distance: float) -> void:
	if attack.is_empty():
		if distance < 5.0 and target_los:
			var away := (global_position - target).slide(Vector3.UP).normalized()
			follow(global_position + away * 5.0, delta, 0.8)
			return
		if not target_los or distance > 23.0:
			follow(target, delta, 0.75)
			return
		if cooldown > 0.0:
			brake(delta)
			return
		begin_attack("lob")
		aim_point = target
		game.sound.play_effect("fuse", global_position)
	attack_time += delta
	brake(delta)
	if attack_time >= 0.75:
		var origin := global_position + Vector3.UP * 1.25
		var travel := 1.55
		var launch: Vector3 = (aim_point - origin) / travel + Vector3.UP * 11.0 * travel
		game.throw_grenade(origin, launch, false, false, 26.0 * game.damage_modifier, 3.4)
		attack = ""
		cooldown = randf_range(3.8, 4.9)

func think_blotter(delta: float, target: Vector3, distance: float) -> void:
	if attack.is_empty():
		if not target_los or distance > 18.0 or cooldown > 0.0:
			follow(target, delta)
			return
		begin_attack("ink_fan")
		aim_point = game.player.camera.global_position
	brake(delta)
	attack_time += delta
	var origin := global_position + Vector3.UP * 1.15
	if attack_time < 0.55:
		laser.visible = true
		game.line_between(laser, origin, aim_point)
	elif shots < 5 and attack_time >= 0.55 + shots * 0.11:
		var direction: Vector3 = (aim_point - origin).normalized().rotated(Vector3.UP, (shots - 2) * 0.13)
		game.fire_projectile(origin, direction, 24.0, float(stats.dmg) * game.damage_modifier)
		shots += 1
	if attack_time >= 1.45:
		attack = ""
		cooldown = randf_range(2.1, 3.2)

func think_ram(delta: float, target: Vector3, distance: float) -> void:
	if attack.is_empty():
		if not target_los or distance > 12.0 or absf(target.y - global_position.y) > 2.0 or cooldown > 0.0:
			follow(target, delta)
			return
		begin_attack("ram")
		attack_direction = (target - global_position).slide(Vector3.UP).normalized()
		game.sound.play_effect("lunge", global_position)
	attack_time += delta
	model.rotation.y = atan2(attack_direction.x, attack_direction.z)
	if attack_time < 0.64:
		brake(delta)
		laser.visible = true
		var from := global_position + Vector3.UP * 0.35
		game.line_between(laser, from, from + attack_direction * 11.0)
	elif attack_time < 1.38 and not is_on_wall() and not attack_done:
		velocity.x = attack_direction.x * 15.0
		velocity.z = attack_direction.z * 15.0
		if target_los and distance < 2.1:
			attack_done = true
			if game.player.try_block_melee(global_position):
				yank(target)
			else:
				game.player.take_damage(float(stats.dmg) * game.damage_modifier)
	else:
		brake(delta)
		attack_done = true
	if attack_time >= 2.0:
		attack = ""
		cooldown = randf_range(2.2, 3.1)

func think_medic(delta: float, target: Vector3) -> void:
	scan_time -= delta
	if scan_time <= 0.0:
		scan_time = 0.35
		patient = null
		var best := 14.0
		for candidate in game.enemies:
			if candidate == self or not candidate.alive or candidate.stats.get("boss", false) or candidate.kind == "medic":
				continue
			var range_to_patient := global_position.distance_to(candidate.global_position)
			if candidate.max_hp - candidate.hp >= 10.0 and range_to_patient < best:
				best = range_to_patient
				patient = candidate
		if not is_instance_valid(patient):
			cooldown = maxf(cooldown, 0.35)
	if not is_instance_valid(patient) or not patient.alive:
		follow(target, delta, 0.75)
		return
	var patient_position := patient.global_position
	if global_position.distance_to(patient_position) > 5.0:
		follow(patient_position, delta)
		return
	brake(delta)
	if cooldown > 0.0:
		return
	var origin := global_position + Vector3.UP
	var destination := patient_position + Vector3.UP
	var cover := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(origin, destination, 1 | 16, [get_rid()]))
	if not cover.is_empty():
		follow(patient_position, delta)
		return
	patient.hp = minf(patient.max_hp, patient.hp + 34.0)
	game.tracer(origin, destination, 4)
	game.burst(destination, 4, 8)
	cooldown = 2.7

func think_flyer(delta: float, target: Vector3) -> void:
	var angle: float = elapsed * 0.55 + strafe * 1.7
	var route := target + Vector3(sin(angle) * 9.0, 4.6 + sin(elapsed * 2.3), cos(angle) * 9.0)
	var destination: Vector3 = game.flyer_spawn_point(route)
	velocity = velocity.move_toward((destination - global_position).limit_length(float(stats.speed)), 18.0 * delta)
	if target_los and cooldown <= 0.0 and global_position.distance_to(target) < 23.0:
		shoot(global_position + Vector3.UP, game.player.camera.global_position, 0.03, 23.0, float(stats.dmg))
		game.sound.play_effect("enemyShot", global_position)
		cooldown = randf_range(1.7, 2.5)

func brake(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0, 28.0 * delta)
	velocity.z = move_toward(velocity.z, 0, 28.0 * delta)

func take_damage(amount: float, point: Vector3 = Vector3.INF) -> void:
	if alive and amount >= hp and stolen_rounds > 0 and is_instance_valid(game.player):
		game.player.reserves[stolen_slot] += stolen_rounds
		game.hud.popup(tr("Ammo recovered: %d") % stolen_rounds)
		stolen_rounds = 0
	if kind == "ram" and attack.is_empty():
		var toward: Vector3 = (game.player.global_position - global_position).slide(Vector3.UP).normalized()
		if model.global_basis.z.normalized().dot(toward) > 0.55:
			amount *= 0.45
			game.sound.play_effect("shieldHit", global_position)
	if kind == "splitter" and alive and amount >= hp:
		call_deferred("release_rushers", global_position, model.global_basis.x.normalized())
	super.take_damage(amount, point)

func release_rushers(death_position: Vector3, across: Vector3) -> void:
	if not is_instance_valid(game) or not game.playing or not game.player.alive:
		return
	for side in [-1, 1]:
		if game.enemies.size() >= 28:
			break
		var eye := death_position + Vector3.UP * 0.8
		var candidate: Vector3 = eye + across * side * 1.4
		var space := get_world_3d().direct_space_state
		var wall := PhysicsRayQueryParameters3D.create(eye, candidate, 1 | 16)
		if not space.intersect_ray(wall).is_empty():
			continue
		var floor := PhysicsRayQueryParameters3D.create(candidate, candidate - Vector3.UP * 2.4, 1 | 16)
		var hit := space.intersect_ray(floor)
		if hit.is_empty() or hit.normal.y < 0.65:
			continue
		var child: DoodleEnemy = game.spawn_enemy_at("rusher", hit.position)
		child.hp *= 0.5
		child.max_hp = child.hp
