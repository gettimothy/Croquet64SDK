"
TCylinder generates an OGL generalized cylinder (cone). The base of the cylinder is at 0@0@0, the top is at 0@height@0.

baseRadius - the radius of the bottom part of the cylinder.
topRadius - the radius of the top part of the cylinder.
height - the height from the base to the top of the cylinder.
slices - the number of slices around the center of the cylinder.
stacks - the number of stacks from bottom to top.
capped - flag indicating whether the cylinder is capped top and bottom.

DAS
"
Class {
	#name : #TCylinder,
	#superclass : #TUpdatingMesh,
	#instVars : [
		'baseRadius',
		'topRadius',
		'height',
		'slices',
		'stacks',
		'capTop',
		'capBase',
		'capFaceGroups',
		'capNormals'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TCylinder >> baseRadius [

	^ baseRadius.
]

{ #category : #accessing }
TCylinder >> baseRadius: br [

	baseRadius := br.
	self boundsChanged.


]

{ #category : #accessing }
TCylinder >> capped: bool [
	
	capTop := bool.
	capBase := bool.

	changed := true.
]

{ #category : #accessing }
TCylinder >> extent [

	^ (self radius*2.0)@height@(self radius*2.0).
]

{ #category : #accessing }
TCylinder >> extent: ext [

	| sc rad |
	rad := (topRadius max: baseRadius) * 2.0.
	rad := (ext x- rad)abs > (ext z-rad)abs ifTrue:[ext x/2.0] ifFalse:[ext z/2.0].
	
	sc := rad / (topRadius max: baseRadius).
	topRadius := topRadius * sc.
	baseRadius := baseRadius * sc.
	height := ext y.
	self boundsChanged.

]

{ #category : #accessing }
TCylinder >> frameBox [

	| r |
	r := baseRadius> topRadius ifTrue:[baseRadius] ifFalse:[topRadius].
	^ TBox min:(r negated@0.0@r negated) max:(r@height@r).
]

{ #category : #accessing }
TCylinder >> height [

	^ height.
]

{ #category : #accessing }
TCylinder >> height: ht [

	height := ht.
	self boundsChanged.

]

{ #category : #initialize }
TCylinder >> initBounds [

	| location radius h2 |
	h2 := height/2.0.
	h2 := h2*h2.
	baseRadius < topRadius ifTrue:[radius := topRadius*topRadius.] 
							ifFalse:[radius := baseRadius * baseRadius.].
	radius := (radius+h2) sqrt.
	location := Vector3 x:0.0 y: height/2.0 z:0.0.
	boundSphere := TBoundSphere localPosition: location radius: radius.
	boundSphere frame: self.


]

{ #category : #initialize }
TCylinder >> initialize [
	super initialize.
	mode := GLTriangleStrip.
	baseRadius := 0.5.
	topRadius := 0.0. "default is a cone"
	height := 1.0.
	slices := 8.
	stacks := 4.
	capTop := true.
	capBase := true.
	self materialList: {TMaterial new}.
]

{ #category : #render }
TCylinder >> pick: pointer [

	(pointer pickCylinderFrom: Vector3 new radius: baseRadius 
		to: (Vector3 x:0.0 y: height z: 0.0) radius: topRadius) ifTrue:[^ true] ifFalse:[
			capBase ifTrue:[
				baseRadius > 0.0 ifTrue:[
					(pointer pickCircle: 0@0@0 normal:0@-1@0 radius: baseRadius)ifTrue:[^true].].
				].
			capTop ifTrue:[
				topRadius > 0.0 ifTrue:[
					(pointer pickCircle: 0@height@0 normal:0@1@0 radius: topRadius)ifTrue:[^true]].
				].
			^ false.].
]

{ #category : #accessing }
TCylinder >> radius [

	^ baseRadius max: topRadius.

]

{ #category : #accessing }
TCylinder >> radius: rad [

	self topRadius: rad.
	self baseRadius: rad.
]

{ #category : #render }
TCylinder >> renderPrimitive: ogl alpha: alphaPass [
	| savedFaceGroups savedNormals |

	super renderPrimitive: ogl alpha: alphaPass.
	
	capFaceGroups ifNil: [^ self].
	"Hackery to render caps"
	[
		savedFaceGroups := faceGroups.
		savedNormals := normalBuffer.
		self faceGroups: capFaceGroups.
		normalBuffer := capNormals.
		mode := GLTriangleFan.
		super renderPrimitive: ogl alpha: alphaPass
	]	 
	ensure: 
	[
		normalBuffer := savedNormals.
		self faceGroups: savedFaceGroups.
		mode := GLTriangleStrip.
	]
]

{ #category : #accessing }
TCylinder >> scale: scl [

	self translation: (self translation * scl).
	baseRadius := baseRadius * scl.
	topRadius := topRadius * scl.
	height := height * scl.
	self boundsChanged.
]

{ #category : #accessing }
TCylinder >> slices [

	^ slices.
]

{ #category : #accessing }
TCylinder >> slices: sl [

	slices := sl.
	changed := true
]

{ #category : #accessing }
TCylinder >> stacks [
	^ stacks.
]

{ #category : #accessing }
TCylinder >> stacks: st [
	
	stacks := st.
	changed := true
]

{ #category : #accessing }
TCylinder >> topGlobalPosition [

"the global position of the top of the cylinder"
	^ self globalTransform localPointToGlobal:0@height@0.
]

{ #category : #accessing }
TCylinder >> topRadius [

	^ topRadius.
]

{ #category : #accessing }
TCylinder >> topRadius: tr [

	topRadius := tr.
	self boundsChanged.
]

{ #category : #initialize }
TCylinder >> updateMesh [
	| halfPi slicePercentage sin cos stackPercentage radius ind stream |

	"For tex-coords to interpolate properly, the first/last vertices of each ring must be duplicates (with differing tex-coords)."
	vertexBuffer := Vector3Array ofSize: (slices+1)*stacks.
	normalBuffer := Vector3Array ofSize: (slices+1)*stacks.
	texCoordBuffer := Vector2Array ofSize: (slices+1)*stacks.

	"Compute geometry."
	halfPi := Float pi *2.0.
	1 to: slices+1 do: 
		[:sliceInd |
		slicePercentage := ((sliceInd-1) / slices) asFloat.
		sin := (slicePercentage*halfPi) sin.
		cos := (slicePercentage*halfPi) cos.
		1 to: stacks do: 
			[:stackInd |
			stackPercentage := ((stackInd-1)/(stacks-1)) asFloat.
			radius := baseRadius interpolateTo: topRadius at: stackPercentage.
			ind := (sliceInd-1)*stacks + stackInd.
			vertexBuffer at: ind put: (sin*radius)@(stackPercentage*height)@(cos*radius).
			normalBuffer at: ind put: sin@0@cos.
			texCoordBuffer at: ind put: (Vector2 u: slicePercentage v: stackPercentage)]].

	"Compute face groups"
	faceGroups := OrderedCollection new.
	0 to: stacks-2 do: 
		[:stackInd |
		faceGroups add: 1.  "material index"
		stream := WriteStream on: IntegerArray new.
		"stream nextPut: stackInd+1.
		stream nextPut: stackInd."
		0 to: slices do: 
			[:sliceInd |
			stream nextPut: (sliceInd*stacks)+stackInd+1.
			stream nextPut: (sliceInd*stacks)+stackInd].
		faceGroups add: stream contents].

	self faceGroups: faceGroups.  "init faceBuffers"

	"Compute cap face groups, if necessary."
	capFaceGroups := nil.
	capBase ifTrue: 
	[
		capFaceGroups := OrderedCollection new.
		capFaceGroups add: 1.
		stream := WriteStream on: IntegerArray new.
		slices to: 0 by: -1 do: [:sliceInd | stream nextPut: (sliceInd*stacks)].
		capFaceGroups add: stream contents.
	].
	capTop ifTrue:
	[
		capFaceGroups ifNil:[capFaceGroups := OrderedCollection new.].
		capFaceGroups add: 1.
		stream := WriteStream on: IntegerArray new.
		0 to: slices do: [:sliceInd | stream nextPut: (sliceInd*stacks)+stacks-1].
		capFaceGroups add: stream contents.
	].

	capNormals := nil.
	(capTop | capBase) ifTrue: [
		capNormals := normalBuffer copy.
		0 to: slices do: [ :index|
			capNormals at: (index*stacks+1) put: 0@-1@0.  "base"
			capNormals at: ((index*stacks)+stacks) put: 0@1@0.  "top"
		].
	].
	changed := false. 
]
