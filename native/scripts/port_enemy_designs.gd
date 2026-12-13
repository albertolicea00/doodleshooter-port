class_name PortEnemyDesigns
extends RefCounted

const STATS = {
	"skater": {"name": "Skater", "wave": 2, "hp": 54, "score": 135, "speed": 8.6, "dmg": 13, "scale": 0.92, "ink": 9},
	"sentry": {"name": "Sentry", "wave": 3, "hp": 86, "score": 155, "speed": 3.0, "dmg": 4, "scale": 1.0, "ink": 8,
		"range": 36, "stop": 22, "keep": 10, "pspeed": 39, "burst": 5, "burstInt": 0.11, "spread": 0.044, "cool": [2.4, 3.3], "stationary": true},
	"slinger": {"name": "Slinger", "wave": 4, "hp": 76, "score": 175, "speed": 4.7, "scale": 1.0, "ink": 3},
	"blotter": {"name": "Blotter", "wave": 5, "hp": 108, "score": 190, "speed": 4.8, "dmg": 8, "scale": 1.08, "ink": 5},
	"moth": {"name": "Ink Moth", "wave": 6, "hp": 48, "score": 205, "speed": 7.2, "dmg": 9, "scale": 0.92, "ink": 8, "flying": true},
	"ram": {"name": "Ram", "wave": 7, "hp": 145, "score": 225, "speed": 4.2, "dmg": 22, "scale": 1.1, "ink": 1},
	"medic": {"name": "Page Medic", "wave": 8, "hp": 78, "score": 240, "speed": 5.4, "scale": 1.0, "ink": 4},
	"splitter": {"name": "Splitter", "wave": 9, "hp": 138, "score": 250, "speed": 5.0, "dmg": 7, "scale": 1.15, "ink": 6,
		"range": 25, "stop": 12, "keep": 6, "pspeed": 31, "burst": 2, "burstInt": 0.22, "spread": 0.058, "cool": [2.0, 3.0]},
	"scrap_spider": {"name": "Scrap Spider", "wave": 10, "hp": 22, "score": 115, "speed": 9.0, "dmg": 9, "scale": 0.40, "ink": 2},
	"pocket_picker": {"name": "Pocket Picker", "wave": 11, "hp": 66, "score": 240, "speed": 7.8, "dmg": 7, "scale": 0.93, "ink": 3},
	"chalk_puffer": {"name": "Chalk Puffer", "wave": 12, "hp": 68, "score": 260, "speed": 6.6, "dmg": 4, "scale": 0.98, "ink": 9,
		"range": 22, "stop": 12, "keep": 6, "pspeed": 29, "burst": 2, "burstInt": 0.18, "spread": 0.072, "cool": [2.0, 3.0]},
}
const HIT_SPHERES = [["head", 0.25], ["torso", 0.31], ["legs", 0.27]]
const SPIDER_HITS = [["head", 0.28], ["torso", 0.40]]
const MOTH_HITS = [["head", 0.22], ["torso", 0.30], ["left_wing", 0.24], ["right_wing", 0.24]]

static func model(id: String) -> Node3D:
	var root := Node3D.new()
	var ink: int = STATS[id].ink
	if id == "scrap_spider":
		return spider_model(root)
	if id == "moth":
		var wing := PortBossDesigns.joint(root, "wl", Vector3(-0.24, 0.88, 0.0))
		add_wing(wing, -1, ink, "hit_left_wing")
		wing = PortBossDesigns.joint(root, "wr", Vector3(0.24, 0.88, 0.0))
		add_wing(wing, 1, ink, "hit_right_wing")
		PortBossDesigns.box(root, Vector3(0.24, 0.67, 0.24), Vector3(0, 0.85, 0), 2)
		PortBossDesigns.face(root, 1.19, 0.13, ink)
		for side in [-1, 1]:
			var antenna := PortBossDesigns.box(root, Vector3(0.038, 0.25, 0.04), Vector3(side * 0.12, 1.39, 0.07), 2)
			antenna.rotation.z = -side * 0.25
		PortBossDesigns.joint(root, "hit_torso", Vector3(0, 0.84, 0))
		return root
	var body_size := Vector3(0.66, 0.61, 0.29) if id in ["ram", "splitter"] else Vector3(0.46, 0.56, 0.26)
	PortBossDesigns.box(root, body_size, Vector3(0, 0.90, 0), ink, true)
	PortBossDesigns.face(root, 1.36, 0.13, ink)
	PortBossDesigns.joint(root, "hit_torso", Vector3(0, 0.91, 0))
	PortBossDesigns.joint(root, "hit_legs", Vector3(0, 0.31, 0))
	for side in [-1, 1]:
		var leg := PortBossDesigns.joint(root, "legL" if side < 0 else "legR", Vector3(side * 0.14, 0.63, 0))
		PortBossDesigns.box(leg, Vector3(0.081, 0.51, 0.081), Vector3(0, -0.26, 0), 2)
		PortBossDesigns.box(leg, Vector3(0.17, 0.11, 0.23), Vector3(0, -0.54, 0.047), ink, true)
		var arm := PortBossDesigns.joint(root, "armL" if side < 0 else "armR", Vector3(side * (0.09 + body_size.x * 0.5), 1.03, 0))
		PortBossDesigns.box(arm, Vector3(0.09, 0.43, 0.09), Vector3(0, -0.20, 0), ink)
	match id:
		"skater":
			PortBossDesigns.box(root, Vector3(0.51, 0.075, 0.14), Vector3(0, 1.43, 0.21), 9, true)
			var blade := PortBossDesigns.box(root.get_node("armR"), Vector3(0.08, 0.53, 0.07), Vector3(0, -0.49, 0.03), 2)
			blade.rotation.z = -0.25
			for tag in ["legL", "legR"]:
				for wheel_z in [-0.06, 0.13]:
					PortBossDesigns.box(root.get_node(tag), Vector3(0.12, 0.07, 0.07), Vector3(0, -0.60, wheel_z), 2)
		"sentry":
			PortBossDesigns.box(root, Vector3(0.45, 0.14, 0.26), Vector3(0, 1.49, 0.11), 2, true)
			PortBossDesigns.box(root, Vector3(0.29, 0.12, 0.09), Vector3(0, 1.46, 0.28), 8, true)
			PortBossDesigns.box(root.get_node("armR"), Vector3(0.21, 0.22, 0.43), Vector3(0, -0.34, 0.19), 2)
		"slinger":
			PortBossDesigns.box(root, Vector3(0.46, 0.59, 0.22), Vector3(0, 0.97, -0.22), 3, true)
			for i in 3:
				PortBossDesigns.box(root, Vector3(0.08, 0.20, 0.07), Vector3(-0.12 + i * 0.12, 0.92, 0.16), 2)
		"blotter":
			PortBossDesigns.box(root, Vector3(0.47, 0.13, 0.31), Vector3(0, 1.51, 0.07), 5, true)
			for side in ["armL", "armR"]:
				PortBossDesigns.box(root.get_node(side), Vector3(0.20, 0.30, 0.22), Vector3(0, -0.31, 0.07), 5, true)
		"ram":
			for side in [-1, 1]:
				var horn := PortBossDesigns.box(root, Vector3(0.11, 0.25, 0.12), Vector3(side * 0.24, 1.51, 0.10), 1, true)
				horn.rotation.z = -side * 0.52
				PortBossDesigns.box(root, Vector3(0.21, 0.24, 0.22), Vector3(side * 0.43, 1.03, 0.04), 2, true)
			PortBossDesigns.box(root, Vector3(0.54, 0.32, 0.10), Vector3(0, 0.91, 0.19), 1, true)
		"medic":
			PortBossDesigns.box(root, Vector3(0.33, 0.33, 0.08), Vector3(0, 0.93, 0.16), 2, true)
			PortBossDesigns.box(root, Vector3(0.22, 0.063, 0.035), Vector3(0, 0.93, 0.216), 4, true)
			PortBossDesigns.box(root, Vector3(0.063, 0.22, 0.035), Vector3(0, 0.93, 0.216), 4, true)
			PortBossDesigns.box(root, Vector3(0.40, 0.093, 0.26), Vector3(0, 1.51, 0.13), 4, true)
		"pocket_picker":
			var pack := PortBossDesigns.joint(root, "loot_pack", Vector3(0, 0.93, -0.24))
			PortBossDesigns.box(pack, Vector3(0.54, 0.54, 0.37), Vector3.ZERO, 2, true)
			PortBossDesigns.box(pack, Vector3(0.43, 0.17, 0.04), Vector3(0, 0.11, -0.20), 6, true)
			for x in [-0.13, 0.13]:
				PortBossDesigns.box(root, Vector3(0.058, 0.52, 0.05), Vector3(x, 0.96, 0.15), 2, true)
			PortBossDesigns.box(root, Vector3(0.39, 0.075, 0.12), Vector3(0, 1.39, 0.20), 2, true)
		"chalk_puffer":
			PortBossDesigns.box(root, Vector3(0.59, 0.29, 0.31), Vector3(0, 1.42, 0.03), 9, true)
			PortBossDesigns.box(root, Vector3(0.49, 0.105, 0.34), Vector3(0, 1.31, 0.04), 2, true)
			for side in ["armL", "armR"]:
				var arm := root.get_node(side) as Node3D
				PortBossDesigns.box(arm, Vector3(0.15, 0.27, 0.16), Vector3(0, -0.38, 0.08), 2, true)
				PortBossDesigns.box(arm, Vector3(0.11, 0.058, 0.12), Vector3(0, -0.21, 0.08), 9, true)

		"splitter":
			for side in [-1, 1]:
				var shell := PortBossDesigns.box(root, Vector3(0.30, 0.69, 0.12), Vector3(side * 0.17, 0.90, 0.17), 6, true)
				shell.rotation.z = side * 0.13
			var seam := PortBossDesigns.box(root, Vector3(0.046, 0.41, 0.043), Vector3(0, 0.88, 0.23), 2, true)
			seam.rotation.z = 0.30
	return root

static func add_wing(joint: Node3D, side: int, ink: int, marker: String) -> void:
	var wing := PortBossDesigns.box(joint, Vector3(0.59, 0.31, 0.08), Vector3(side * 0.30, 0.09, 0), ink, true)
	wing.rotation.z = side * 0.28
	var tip := PortBossDesigns.box(joint, Vector3(0.29, 0.19, 0.10), Vector3(side * 0.47, -0.10, 0), ink)
	tip.rotation.z = -side * 0.50
	PortBossDesigns.joint(joint, marker, Vector3(side * 0.32, 0.10, 0))

static func spider_model(root: Node3D) -> Node3D:
	PortBossDesigns.box(root, Vector3(0.64, 0.39, 0.84), Vector3(0, 0.56, -0.19), 2, true)
	PortBossDesigns.box(root, Vector3(0.31, 0.065, 0.26), Vector3(0, 0.77, -0.17), 8, true)
	PortBossDesigns.face(root, 0.58, 0.34, 2)
	PortBossDesigns.joint(root, "hit_torso", Vector3(0, 0.54, -0.17))
	var legs := PortBossDesigns.joint(root, "spider_legs", Vector3.ZERO)
	for side in [-1, 1]:
		for index in 4:
			var leg := PortBossDesigns.joint(legs, "Leg", Vector3(side * 0.27, 0.42, -0.44 + index * 0.23))
			var yaw: float = float(side) * (index - 1.5) * -0.29
			leg.rotation.y = yaw
			leg.set_meta("rest_yaw", yaw)
			var knee := PortBossDesigns.box(leg, Vector3(0.42, 0.09, 0.095), Vector3(side * 0.18, 0.125, 0), 2, true)
			knee.rotation.z = side * 0.55
			var shin := PortBossDesigns.box(leg, Vector3(0.55, 0.08, 0.085), Vector3(side * 0.52, -0.049, 0), 2, true)
			shin.rotation.z = -side * 0.89
	return root
