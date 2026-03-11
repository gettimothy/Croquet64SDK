"
""TCube generates and renders a simple cube. It is one of the simplest objects that we have.""
	-- DAS

TCube2 is a mesh-based replacement for TCube... using meshes instead of display lists will greatly simplify rendering with shaders.

Eventually we might want to have one set of geometry shared by all cubes (use the transform matrix to differentiate TCubes), but it's not worth the time right now.

'uvScale' is a hack until we start using the texture matrix.
"
Class {
	#name : #TCube,
	#superclass : #TUpdatingMesh,
	#instVars : [
		'extent',
		'location'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'instance creation' }
TCube class >> initializeWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml [ 
	self shouldNotImplement.
	^ self new.
]

{ #category : #'instance creation' }
TCube class >> new [
	^ self newWithMaterial: TMaterial new
]

{ #category : #'instance creation' }
TCube class >> newWithMaterial: aTMaterial [

	| faces normals n texCoords |
	faces :=
		{
			1.	#(0 1 2 3) asIntegerArray.
			1.	#(4 5 6 7) asIntegerArray.
			1.	#(8 9 10 11) asIntegerArray.
			1.	#(12 13 14 15) asIntegerArray.
			1.	#(16 17 18 19) asIntegerArray.
			1.	#(20 21 22 23) asIntegerArray.
		}.

	normals := Vector3Array new: 24.
	n := 0@0@1.
	1 to: 4 do: [:i | normals at: i put: n].
	n := 0@0@-1.
	5 to: 8 do: [:i | normals at: i put: n].
	n := 1@0@0.
	9 to: 12 do: [:i | normals at: i put: n].
	n := -1@0@0.
	13 to: 16 do: [:i | normals at: i put: n].
	n := 0@1@0.
	17 to: 20 do: [:i | normals at: i put: n].
	n := 0@-1@0.
	21 to: 24 do: [:i | normals at: i put: n].

	texCoords := Vector2Array new: 24.
	1 to: 21 by: 4 do: [:i | texCoords at: i put: (Vector2 x: 1.0 y: 0.0)].
	2 to: 22 by: 4 do: [:i | texCoords at: i put: (Vector2 x: 0.0 y: 0.0)].
	3 to: 23 by: 4 do: [:i | texCoords at: i put: (Vector2 x: 0.0 y: 1.0)].
	4 to: 24 by: 4 do: [:i | texCoords at: i put: (Vector2 x: 1.0 y: 1.0)].

	^ self
		quadMeshWithVertices: (Vector3Array new: 24)
		alias: nil
		norms: normals
		textureUV: texCoords
		faceGroups: faces
		material: aTMaterial
			
]

{ #category : #accessing }
TCube >> boxTop: top bottom: bottom [

	self extent: (top - bottom).
	self location: (bottom + top)/2.0.
	self boundsChanged.


]

{ #category : #accessing }
TCube >> colorize: col [

	| mat |
	mat := TMaterial new.
	mat ambientColor: col.
	mat diffuseColor: col.
	mat textureMode: GLModulate.

	self material: mat.

]

{ #category : #accessing }
TCube >> extent [

	^ extent.

]

{ #category : #accessing }
TCube >> extent: vect3 [

	extent := vect3.
	self boundsChanged.

]

{ #category : #accessing }
TCube >> extentX: ex [

	extent x: ex.
	self boundsChanged.

]

{ #category : #accessing }
TCube >> extentX: x y: y z: z [

	extent x:x y:y z:z.
	self boundsChanged.

]

{ #category : #accessing }
TCube >> extentY: ey [

	extent y: ey.
	self boundsChanged.


]

{ #category : #accessing }
TCube >> extentZ: ez [

	extent z: ez.
	self boundsChanged.

]

{ #category : #accessing }
TCube >> frameBox [
	"Answer the local bounding box of this frame"
	self flag: #jcg.  "Shouldn't this take 'location' into account?"

	^TBox origin: extent/-2.0 corner: extent/2.0.
]

{ #category : #initialize }
TCube >> initBounds [

	boundSphere := TBoundSphere localPosition: location radius: (extent length)/2.
	boundSphere frame: self.


]

{ #category : #initialize }
TCube >> initialize [
	super initialize.
	extent := Vector3 x: 1.0 y: 1.0 z: 1.0.
	location := Vector3 x: 0.0 y:0.0 z:0.0.
	self initBounds.
	self materialList: {TMaterial new}.

]

{ #category : #accessing }
TCube >> location [

	^ location.
]

{ #category : #accessing }
TCube >> location: loc [

	location := loc.
	self boundsChanged.


]

{ #category : #accessing }
TCube >> locationX: x y: y z: z [

	location x: x y: y z: z.
	self boundsChanged.

]

{ #category : #render }
TCube >> pick: pointer [

	| base |
	base := 1.
	1 to: 6 do: [:i |	
		(pointer 
			pickQuad: (normalBuffer at: base)
			q1: (vertexBuffer at: base)
			q2: (vertexBuffer at: base+1)
			q3: (vertexBuffer at: base+2)
			q4: (vertexBuffer at: base+3)) ifTrue: [
		^ true].
		base := base+4.].
	^ false

 	"*** The above is a slighty CSE-optimized version of this original: 
	1 to: 6 do: [:i |
		(pointer 
			pickQuad: (normalBuffer at: 4*(i-1)+1)
			q1: (vertexBuffer at: 4*(i-1)+1)
			q2: (vertexBuffer at: 4*(i-1)+2)
			q3: (vertexBuffer at: 4*(i-1)+3)
			q4: (vertexBuffer at: 4*(i-1)+4)) ifTrue: [^ true]].
	^ false
	*** "
]

{ #category : #accessing }
TCube >> scale: scl [
	extent := extent * scl.
	self translation: scl * self translation.
	self boundsChanged.

]

{ #category : #initialize }
TCube >> updateMesh [

	| dx dy dz x y z tempVertices groups |

	mode := GLQuads.
	vertexBuffer := Vector3Array ofSize: 24.
	normalBuffer := Vector3Array ofSize: 24.
	texCoordBuffer := Vector2Array ofSize: 24.
	
	dx := extent x/2.0.
	dy := extent y/2.0.
	dz := extent z/2.0.
	x := location x.
	y := location y.
	z := location z.

	tempVertices := Vector3Array new: 8.
	tempVertices at: 1 put: (Vector3 x: x+(dx negated) y: y+(dy negated) z: z+dz).
	tempVertices at: 2 put: (Vector3 x: x+dx y: y+(dy negated) z: z+dz).
	tempVertices at: 3 put: (Vector3 x: x+dx y: y+ dy z: z+dz).
	tempVertices at: 4 put: (Vector3 x: x+(dx negated) y: y+dy z: z+dz).

	dz := dz negated.

	tempVertices at: 5 put: (Vector3 x: x+(dx negated) y: y+(dy negated) z: z+dz).
	tempVertices at: 6 put: (Vector3 x: x+dx y: y+(dy negated) z: z+dz).
	tempVertices at: 7 put: (Vector3 x: x+dx y: y+ dy z: z+dz).
	tempVertices at: 8 put: (Vector3 x: x+(dx negated) y: y+dy z: z+dz).

	groups := #((1 2 3 4) (8 7 6 5) (2 6 7 3) (1 4 8 5) (4 3 7 8) (1 5 6 2)).
	groups withIndexDo: [:gr :i | 
		1 to: 4 do: [:j | vertexBuffer at: (i-1)*4+j put: (tempVertices at: (gr at: j))]].

	#((0 0 1) (0 0 -1) (1 0 0) (-1 0 0) (0 1 0) (0 -1 0)) withIndexDo:[ :norm :i |
		1 to: 4 do: [:j | normalBuffer at:(i-1)*4+j put: (Vector3 from: norm).].].

	1 to: 6 do:[ :i |
		#((0 0) (0 1.0) (1.0 1.0) (1.0 0)) withIndexDo:[ :norm :j | 
			texCoordBuffer at: (i-1)*4+j put: (Vector2 from: norm).
		].
	].
	self faceGroups:{1. #(0 1 2 3  4 5 6 7  8 9 10 11  12 13 14 15  16 17 18 19  20 21 22 23) asIntegerArray}.
	changed := false
	


]
