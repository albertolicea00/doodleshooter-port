class_name PortBossDesigns
extends RefCounted

const ROTATION = ["boss", "eraser", "inkblot", "ruler", "compass", "stapler", "highlighter", "paper_plane", "binder"]
const STATS = {
	"ruler": {"name": "The Ruler", "hp": 3300, "score": 3800, "speed": 3.6, "range": 14, "dmg": 28, "cool": [2.2, 3.0]},
	"compass": {"name": "The Compass", "hp": 3500, "score": 4100, "speed": 4.4, "range": 8, "dmg": 32, "cool": [2.0, 2.8]},
	"stapler": {"name": "The Stapler", "hp": 3800, "score": 4400, "speed": 3.2, "range": 26, "dmg": 18, "cool": [2.4, 3.2]},
	"highlighter": {"name": "The Highlighter", "hp": 3700, "score": 4700, "speed": 4.1, "range": 20, "dmg": 20, "cool": [2.0, 2.7]},
	"paper_plane": {"name": "The Paper Plane", "hp": 3600, "score": 5000, "speed": 8.0, "range": 30, "dmg": 36, "cool": [2.0, 2.8], "flying": true},
	"binder": {"name": "The Binder", "hp": 4400, "score": 5400, "speed": 3.5, "range": 26, "dmg": 21, "cool": [1.8, 2.6]},
}
const HIT_SPHERES = {
	"ruler": [["body", 0.29], ["head", 0.24], ["tool", 0.2]],
	"compass": [["body", 0.34], ["head", 0.23]],
	"stapler": [["body", 0.48], ["head", 0.25]],
	"highlighter": [["body", 0.3], ["head", 0.24]],
	"paper_plane": [["body", 0.4], ["head", 0.24], ["wing_left", 0.27], ["wing_right", 0.27]],
	"binder": [["body", 0.51], ["head", 0.27]],
}

static func wave_roster(wave: int, difficulty: int) -> Array[String]:
	var index := int((wave - 5) / 5) % ROTATION.size()
	var roster: Array[String] = [ROTATION[index]]
	if (difficulty == 2 and wave >= 25) or (difficulty == 3 and wave >= 20):
		roster.append(ROTATION[posmod(index - 2, ROTATION.size())])
	if difficulty == 3 and wave >= 40:
		roster.append(ROTATION[posmod(index - 4, ROTATION.size())])
	return roster

static func model(id: String) -> Node3D:
	var root := Node3D.new()
	root.name = "PortBoss"
	match id:
		"ruler":
			box(root, Vector3(0.43, 0.80, 0.25), Vector3(0, 0.86, 0), 3)
			feet(root, 3)
			var blade := joint(root, "ruler_blade", Vector3(0.36, 0.85, 0.08))
			box(blade, Vector3(0.21, 1.55, 0.09), Vector3(0, 0.43, 0), 6, true)
			for i in 10:
				var width := 0.13 if i % 3 == 0 else 0.075
				box(blade, Vector3(width, 0.017, 0.018), Vector3(-0.105 + width * 0.5, -0.24 + i * 0.14, 0.052), 2)
			face(root, 1.37, 0.12, 3)
			joint(root, "hit_body", Vector3(0, 0.96, 0))
			joint(blade, "hit_tool", Vector3(0, 0.62, 0))
		"compass":
			for side in [-1, 1]:
				var leg := joint(root, "compass_leg_l" if side < 0 else "compass_leg_r", Vector3(side * 0.08, 1.24, 0))
				leg.rotation.z = side * 0.35
				box(leg, Vector3(0.13, 1.05, 0.14), Vector3(0, -0.53, 0), 9)
				box(leg, Vector3(0.075, 0.22, 0.095), Vector3(0, -1.12, 0), 2 if side < 0 else 1)
			box(root, Vector3(0.47, 0.27, 0.29), Vector3(0, 1.22, 0), 9)
			box(root, Vector3(0.14, 0.32, 0.14), Vector3(0, 1.63, 0), 2)
			face(root, 1.37, 0.15, 9)
			joint(root, "hit_body", Vector3(0, 0.99, 0))
		"stapler":
			feet(root, 1)
			box(root, Vector3(0.68, 0.25, 1.02), Vector3(0, 0.58, 0), 2)
			box(root, Vector3(0.53, 0.17, 0.86), Vector3(0, 0.83, 0), 2)
			var lid := joint(root, "stapler_lid", Vector3(0, 0.9, -0.4))
			box(lid, Vector3(0.67, 0.30, 0.98), Vector3(0, 0.13, 0.42), 1, true)
			face(lid, 0.23, 0.9, 1)
			joint(root, "hit_body", Vector3(0, 0.76, 0.05))
		"highlighter":
			feet(root, 7)
			box(root, Vector3(0.47, 0.87, 0.32), Vector3(0, 0.91, 0), 7, true)
			box(root, Vector3(0.48, 0.20, 0.33), Vector3(0, 0.53, 0), 2)
			var tip := box(root, Vector3(0.26, 0.34, 0.21), Vector3(0, 1.49, 0), 6)
			tip.rotation.z = -0.25
			for line in 3:
				box(root, Vector3(0.18 - line * 0.025, 0.025, 0.023), Vector3(0, 0.77 + line * 0.08, 0.166), 2)
			face(root, 1.15, 0.175, 7)
			joint(root, "hit_body", Vector3(0, 0.77, 0))
		"paper_plane":
			for side in [-1, 1]:
				wing(root, side)
				joint(root, "hit_wing_left" if side < 0 else "hit_wing_right", Vector3(side * 0.58, 0.72, -0.27))
			box(root, Vector3(0.13, 0.23, 1.38), Vector3(0, 0.70, 0), 0)
			face(root, 0.72, 0.46, 0)
			joint(root, "hit_body", Vector3(0, 0.72, -0.06))
		"binder":
			feet(root, 8)
			box(root, Vector3(0.72, 1.01, 0.36), Vector3(0, 0.92, 0), 2)
			for side in [-1, 1]:
				var cover := joint(root, "cover_l" if side < 0 else "cover_r", Vector3(side * 0.39, 0.95, 0.22))
				box(cover, Vector3(0.38, 1.04, 0.10), Vector3(-side * 0.19, 0, 0), 8)
				for ring in 3:
					box(cover, Vector3(0.10, 0.05, 0.07), Vector3(-side * 0.31, -0.32 + ring * 0.32, 0.07), 9)
			face(root, 1.56, 0.19, 8)
			joint(root, "hit_body", Vector3(0, 0.97, 0))
	return root

static func joint(root: Node3D, label: String, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.position = at
	root.add_child(node)
	return node

static func box(root: Node3D, dimensions: Vector3, at: Vector3, ink: int, solid: bool = false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = at
	node.material_override = ReferenceAssets.material(ink, solid)
	root.add_child(node)
	return node

static func face(root: Node3D, height: float, depth: float, ink: int) -> void:
	box(root, Vector3(0.36, 0.23, 0.14), Vector3(0, height, depth), ink)
	var front := depth + 0.08
	for side in [-1, 1]:
		box(root, Vector3(0.037, 0.065, 0.026), Vector3(side * 0.082, height + 0.027, front), 2)
	box(root, Vector3(0.095, 0.024, 0.024), Vector3(0, height - 0.05, front), 2)
	joint(root, "hit_head", Vector3(0, height, depth))

static func feet(root: Node3D, ink: int) -> void:
	for side in [-1, 1]:
		var leg := joint(root, "legL" if side < 0 else "legR", Vector3(side * 0.135, 0.48, 0))
		box(leg, Vector3(0.071, 0.39, 0.071), Vector3(0, -0.21, 0), 2)
		box(leg, Vector3(0.15, 0.075, 0.21), Vector3(0, -0.44, 0.053), ink)

static func wing(root: Node3D, side: int) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nose := Vector3(0, 0.71, 0.69)
	var tip := Vector3(side * 0.96, 0.89, -0.61)
	var tail := Vector3(0, 0.61, -0.72)
	for triangle in [[nose, tip, tail], [nose, tail, tip]]:
		for vertex in triangle:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	node.material_override = ReferenceAssets.material(0 if side < 0 else 9, false)
	root.add_child(node)
