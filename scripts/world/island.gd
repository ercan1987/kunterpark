class_name Island
extends RefCounted
## Form der Insel. edge() steht genauso in ground.gdshader und water.gdshader.


static func edge(x: float, z: float) -> float:
	var v := Vector2(x, z + 14.0)
	var a := atan2(v.y, v.x)
	return 82.0 + 5.0 * sin(3.0 * a + 0.5) + 3.0 * sin(5.0 * a + 2.0) - v.length()


static func height(x: float, z: float) -> float:
	var e := edge(x, z)
	var y := lerpf(-5.0, 0.0, smoothstep(-16.0, 7.0, e))
	var q := maxf(absf(x) - 44.0, -z - 44.0)
	if q > 0.0 and z < 40.0:
		var bump := 3.4 + 2.2 * sin(x * 0.11 + 1.0) * cos(z * 0.09) + 1.6 * sin(x * 0.05 - z * 0.07)
		y += smoothstep(1.0, 17.0, q) * smoothstep(5.0, 22.0, e) * smoothstep(40.0, 20.0, z) * maxf(bump, 0.5)
	return y


static func build_island() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 104
	var s := 2.0
	for j in n + 1:
		for i in n + 1:
			var x := (i - n * 0.5) * s
			var z := (j - n * 0.5) * s - 14.0
			var h := height(x, z)
			var nn := Vector3(height(x - 0.5, z) - height(x + 0.5, z), 1.0, height(x, z - 0.5) - height(x, z + 0.5)).normalized()
			st.set_normal(nn)
			st.add_vertex(Vector3(x, h, z))
	for j in n:
		for i in n:
			var a := j * (n + 1) + i
			for k: int in [a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]:
				st.add_index(k)
	return st.commit()
