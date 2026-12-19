extends RefCounted
# Each face uses cyclic axes. Shared edge samples have identical directions.
const REGIONS = [["Glacial lakes","Frost plains","Ice spires"],["Ash basins","Ember flats","Basalt peaks"]]
const METALS = ["Ice","Titanium","Flux crystal"]
var radius: float
var site: int
var resolution: int
var mesh = ArrayMesh.new()
var depths = PackedFloat32Array()
var noise = FastNoiseLite.new()
var crater: Vector3
var rng = RandomNumberGenerator.new()

func _init(i,r,world_seed):
	site = i
	radius = r
	resolution = 96 if i==0 else 128
	noise.seed = world_seed
	rng.seed = world_seed
	noise.frequency = .038
	noise.fractal_octaves = 3
	var bearing = rng.randf()*TAU
	crater = Vector3(13*cos(bearing),radius,13*sin(bearing)).normalized()*radius
	build()

func elevation(p):
	var hills = noise.get_noise_3dv(p)
	var h = hills*4.3+maxf(hills,0)*hills*6
	# Raised rim around a bowl, with a flat safe zone at touchdown.
	var d = p.distance_to(crater)
	h += 1.45*maxf(0,1-absf(d-6)/1.9)-2.4*(1-smoothstep(2.,6.,d))
	return maxf(-1.65,h)*smoothstep(4.,10.,p.distance_to(Vector3.UP*radius))

func build():
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	var normals = PackedVector3Array()
	var colors = PackedColorArray()
	var stride = resolution+1
	for face in 6:
		var axis = face%3
		var sign_axis = 1 if face<3 else -1
		for y in stride:
			for x in stride:
				var v = Vector3.ZERO
				v[axis] = sign_axis
				v[(axis+1)%3] = (2.*x-resolution)/resolution
				v[(axis+2)%3] = (2.*y-resolution)/resolution
				var n = v.normalized()
				var h = elevation(n*radius)
				var pos = n*(radius+h)
				var a = vertices.size()
				vertices.append(pos)
				depths.append(1./absf(pos[axis]))
				colors.append(Color(clampf((h+2)/6.,0,1),0,0))
				normals.append(n)
				if x and y:
					var b = a-1
					var c = a-stride
					var e = c-1
					if sign_axis>0:
						indices.append_array(PackedInt32Array([e,b,a,e,a,c]))
					else:
						indices.append_array(PackedInt32Array([e,a,b,e,c,a]))
					normals[e] = (vertices[c]-vertices[e]).cross(vertices[b]-vertices[e]).normalized()*sign_axis
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)

# Perspective-correct interpolation on the exact rendered triangle.
func distance_at(n:Vector3) -> float:
	var axis = n.abs().max_axis_index()
	var face = axis if n[axis]>0 else axis+3
	var scale = absf(n[axis])
	var u = (n[(axis+1)%3]/scale+1)*.5*resolution
	var v = (n[(axis+2)%3]/scale+1)*.5*resolution
	var x = clampi(floori(u),0,resolution-1)
	var y = clampi(floori(v),0,resolution-1)
	var stride = resolution+1
	var a = (face*stride+y)*stride+x
	u -= x
	v -= y
	var reciprocal = depths[a]*(1-maxf(u,v))+depths[a+stride+1]*minf(u,v)
	reciprocal += depths[a+(1 if u>v else stride)]*absf(u-v)
	return 1./(scale*reciprocal)

func region(n):
	var h = distance_at(n)-radius
	return 0 if h<-.78 else (2 if h>1.22 else 1)

func resource(n):
	var d = n.distance_to(Vector3.UP)*radius
	if d<3: return 0
	if d<4.8: return 1
	var roll = abs(hash(n))%100
	var zone = region(n)
	if zone==0: return 0 if roll<78 else 2
	if zone==2: return 2 if roll<65 else 1
	return 1 if roll<55 else (0 if roll<88 else 2)
