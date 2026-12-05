class_name NoviceVillageFlowerPatch
extends RefCounted

func flower_mesh(meshes: Dictionary) -> ArrayMesh:
	if meshes.has(&"map_flower_patch"):
		return meshes[&"map_flower_patch"] as ArrayMesh
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for flower: int in range(3):
		var base := Vector3(float(flower - 1) * 0.22, 0.0, 0.0)
		var top := base + Vector3(0.0, 0.48 + float(flower % 2) * 0.1, 0.0)
		var side := Vector3(0.025, 0.0, 0.0)
		for vertex: Vector3 in [base - side, base + side, top, base - side, top, base + side]:
			surface.set_color(Color.WHITE)
			surface.add_vertex(vertex)
		for petal: int in range(5):
			var a := TAU * float(petal) / 5.0
			var b := TAU * float(petal + 1) / 5.0
			for vertex: Vector3 in [top, top + Vector3(cos(a) * 0.13, 0.0, sin(a) * 0.13), top + Vector3(cos(b) * 0.13, 0.0, sin(b) * 0.13)]:
				surface.set_color(Color.WHITE)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var mesh := surface.commit() as ArrayMesh
	meshes[&"map_flower_patch"] = mesh
	return mesh

func flower_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 0.9
	return material
