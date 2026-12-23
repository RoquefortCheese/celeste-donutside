extends Node3D

@export var placemat: ShaderMaterial

#const vertorder := [
#	[0, 2, 1],
#	[1, 2, 3],
#	[4, 5, 6],
#	[5, 7, 6],
#	[0, 4, 2],
#	[4, 6, 2],
#	[1, 3, 5],
#	[5, 3, 7],
#	[2, 6, 3],
#	[6, 7, 3],
#	[0, 1, 4],
#	[1, 5, 4],
#]

const vertorder := [
	[1, 2, 0],
	[3, 2, 1],
	[6, 5, 4],
	[6, 7, 5],
	[2, 4, 0],
	[2, 6, 4],
	[5, 3, 1],
	[7, 3, 5],
	[3, 6, 2],
	[3, 7, 6],
	[4, 1, 0],
	[4, 5, 1],
]


const sidelen := 64
const height := 64
const step := 0.5

var testnoise := FastNoiseLite.new()

enum NoiseType {HEIGHT, CAVES}
@export var noises: Dictionary[NoiseType, FastNoiseLite]

func terranoise(point: Vector3) -> bool:
	# return testnoise.get_noise_3dv(point) <= 0 ###
	
	var normpoint := point / Util.posheight(Vector2.ONE * sidelen, height)
	var factor := normpoint.y - (0.5 + noises[NoiseType.HEIGHT].get_noise_2dv(Util.flatten(point)) * 0.25)
	factor += noises[NoiseType.CAVES].get_noise_3dv(point) * 1.
	return factor <= 0

func generate() -> void:
	makesomenoise()
	placeground()
	print("done")

func makesomenoise() -> void:
	for noise: FastNoiseLite in noises.values():
		noise.seed = randi()
		noise.offset = Util.randv3(1024)

func placeground() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cubesdone := 0
	for x in sidelen:
		for z in sidelen:
			var y := 0.
			while y < height:
				var bottoms: Dictionary[Vector2, float]
				var tops: Dictionary[Vector2, float]
				var successful: bool
				while true:
					for dx in 2:
						for dz in 2:
							var corner := Vector2(x + dx, z + dz)
							var point := Util.posheight(corner, y)
							var ground := terranoise(point)
							if ground and corner not in bottoms:
								bottoms[corner] = y
							if not ground and corner in bottoms and corner not in tops:
								tops[corner] = y
					if tops.size() and bottoms.size() != 4:
						successful = false
						break
					if tops.size() == 4:
						successful = true
						break
					if y == height:
						successful = false
						break
					y += step
				if successful:
					for side in [bottoms, tops]:
						for dx in 2:
							for dz in 2:
								var corner := Vector2(x + dx, z + dz)
								st.add_vertex(Util.posheight(corner, side[corner]))
					for triangle in vertorder:
						for vertex in triangle:
							st.add_index(cubesdone * 8 + vertex)
					cubesdone += 1
	st.generate_normals()
	$Terrain.mesh = st.commit()
	
	for i in 1:
		var mesh := BoxMesh.new()
		mesh.material = placemat
		var inst := MeshInstance3D.new()
		inst.mesh = mesh
		inst.position = Util.randv3(50)
		inst.rotation = Util.randv3(TAU)
		add_child(inst)
