"
TRectangle is a TPrimitive used to render rectangles.

DAS
"
Class {
	#name : #TRectangle,
	#superclass : #TUpdatingMesh,
	#instVars : [
		'extent',
		'location',
		'flip',
		'aspect',
		'aspectFixed',
		'norm',
		'divisions'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TRectangle >> aspect [

	^ aspect.
]

{ #category : #accessing }
TRectangle >> aspect: asp [

	aspect := asp.
]

{ #category : #accessing }
TRectangle >> aspectFixed [
	^ aspectFixed.

]

{ #category : #accessing }
TRectangle >> aspectFixed: bool [
	aspectFixed := bool.

]

{ #category : #accessing }
TRectangle >> divisions: div [

	div isPoint ifTrue:[divisions := div max:(1@1).] ifFalse:[divisions := div@div max:(1@1)].

]

{ #category : #accessing }
TRectangle >> extent [

	^ extent.

]

{ #category : #accessing }
TRectangle >> extent: ext [

	aspectFixed ifTrue:[
	 (extent x/extent y)abs >= 1 ifTrue:[
			extent := (ext x) @ (ext x * aspect).] 
		ifFalse:[
			extent := ext y/aspect @ ext y.].
		]
	ifFalse: [	extent := ext.].
	self boundsChanged.


]

{ #category : #accessing }
TRectangle >> extent: bounds aspect: ratio [

	"Fit me within the given extent bounds, respecting the aspect ratio."

	| bh bw |

	(bounds x = 0) ifTrue: [
		bh := 0.
		bw := 0.
	] ifFalse: [
		(ratio > (bounds y / bounds x)) ifTrue: [
			bh := bounds y.
			bw := bounds y / ratio.
		] ifFalse: [
			bw := bounds x.
			bh := bounds x * ratio.
		].
	].

	self aspect: ratio.
	extent := bw@bh.
	self boundsChanged.


]

{ #category : #accessing }
TRectangle >> extentRect: extRect [

	self extent: (extRect extent).
	self location: (extRect center - (extRect extent/2.0))@0.0.

]

{ #category : #accessing }
TRectangle >> flip: bool [
	flip == bool ifTrue: [^ self].
	(flip := bool)
		ifFalse: [norm := Vector3 x: 0.0 y: 0.0 z: 1.0]
		ifTrue: [norm := Vector3 x: 0.0 y: 0.0 z: -1.0].
	changed := true.
]

{ #category : #accessing }
TRectangle >> frameBox [
	"Answer the local bounding box of this frame"
	^TBox origin: (Vector3 x: extent x/-2.0 y: extent y/-2.0 z:0.0) 
		corner: (Vector3 x: extent x/2.0 y: extent y/2.0 z:0.0) .
]

{ #category : #initialize }
TRectangle >> initBounds [
	boundSphere := TBoundSphere localPosition: location radius: extent asPoint r / 2.
	boundSphere frame: self
]

{ #category : #initialize }
TRectangle >> initialize [
	super initialize.
	location := Vector3 x: 0.0 y:0.0 z:0.0.
	extent := Point x: 1 y: 1. " x-y extent of the rect."
	self flip: false.
	norm := 0@0@1.
	aspectFixed := false.
	aspect := 1.0.
	divisions := 1@1.
	self initBounds.
	self materialList: {TMaterial new}.
]

{ #category : #accessing }
TRectangle >> location [

	^ location.
]

{ #category : #accessing }
TRectangle >> location: loc [

	location := loc.
	self boundsChanged.
]

{ #category : #accessing }
TRectangle >> normal: n [

	norm := n.
]

{ #category : #render }
TRectangle >> pick: pointer [
	| dx dy |

	dx := self extent x/2.
	dy := self extent y/2.

	flip ifFalse:[
	^ pointer pickQuad: norm
		q1: (Vector3 x: location x + dx negated y: location y + dy z: location z)
		q2: (Vector3 x: location x + dx negated y: location y + dy negated z: location z)
		q3: (Vector3 x: location x + dx y: location y + dy negated z: location z)
		q4: (Vector3 x: location x + dx y: location y + dy z: location z).
		]
	ifTrue:[
	^ pointer pickQuad: norm
		q1: (Vector3 x: location x + dx y: location y + dy z: location z)
		q2: (Vector3 x: location x + dx y: location y + dy negated z: location z)
		q3: (Vector3 x: location x + dx negated y: location y + dy negated z: location z)
		q4: (Vector3 x: location x + dx negated y: location y + dy z: location z).]

]

{ #category : #accessing }
TRectangle >> scale: scl [

	self translation: self translation * scl.
	self extent: extent * scl.
]

{ #category : #initialize }
TRectangle >> update11 [

	| dx dy x y z vert texCoord newNorm |
	mode := GLQuads.

	vertexBuffer := Vector3Array ofSize: 4.
	normalBuffer := Vector3Array ofSize: 4.
	texCoordBuffer := Vector2Array ofSize: 4.

	dx := self extent x/2.0.
	dy := self extent y/2.0.
	x := location x.
	y := location y.
	z := location z.

	vert := Vector3 new.
	texCoord := Vector2 new.

	vert x: x-dx y: y+dy z: z.
	texCoord u: 0.0 v: 0.0.
	vertexBuffer at: 1 put: vert.
	texCoordBuffer at: 1 put: texCoord.

	vert x: x-dx y: y-dy z: z.
	texCoord u: 0.0 v: 1.0.
	vertexBuffer at: 2 put: vert.
	texCoordBuffer at: 2 put: texCoord.

	vert x: x+dx y: y-dy z: z.
	texCoord u: 1.0 v: 1.0.
	vertexBuffer at: 3 put: vert.
	texCoordBuffer at: 3 put: texCoord.

	vert x: x+dx y: y+dy z: z.
	texCoord u: 1.0 v: 0.
	vertexBuffer at: 4 put: vert.
	texCoordBuffer at: 4 put: texCoord.

	flip 
		ifFalse:
			[newNorm := 0@0@1.
			self faceGroups: {1. #(0 1 2 3) asIntegerArray}]
		ifTrue:
			[newNorm := 0@0@-1.
			self faceGroups: {1. #(3 2 1 0) asIntegerArray}].
	normalBuffer atAllPut: newNorm.

	"If 'norm' is nil, it is intentional... it means that the rectangle can be picked from both sides. Preserve this property."
	norm ifNotNil: [norm := newNorm].

	changed := false
]

{ #category : #accessing }
TRectangle >> updateMesh [
	| nverts |

	nverts := (divisions x+1)*(divisions y+1).
	vertexBuffer := Vector3Array ofSize: nverts.
	normalBuffer := Vector3Array ofSize: nverts.
	texCoordBuffer := Vector2Array ofSize: nverts.

	divisions = (1@1) ifTrue:[ self update11.] ifFalse:[
		divisions y > divisions x ifTrue:[self updateY]ifFalse:[self updateX].
	].
	changed := false.


]

{ #category : #initialize }
TRectangle >> updateX [

	| dx dy x y z vert texCoord newNorm deltax deltay fg strip |
	mode := GLTriangleStrip.

	dx := self extent x/2.0.
	dy := self extent y/2.0.
	deltax := self extent x/divisions x asFloat.
	deltay := self extent y/divisions y asFloat.

	x := location x.
	y := location y.
	z := location z.

	vert := Vector3 new.
	texCoord := Vector2 new.

	0 to: divisions y do:[ :yIndex |
		0 to: divisions x do:[ :xIndex |
			
			vert x: (xIndex*deltax-dx+x)
				y: (yIndex*deltay-dy+y)
				z: z.
			texCoord u: xIndex/divisions x asFloat v: divisions y - (yIndex/divisions y) asFloat.

			vertexBuffer at: divisions x + 1 * yIndex + xIndex + 1 put: vert.
			texCoordBuffer at: divisions x + 1 * yIndex + xIndex + 1 put: texCoord.
		].
	].

	fg := OrderedCollection new.
	flip 
		ifFalse:[
			newNorm := 0@0@1.
			0 to: divisions y-1 do:[ :yIndex |
				strip := OrderedCollection new.
				0 to: divisions x do:[ :xIndex |
					strip add:divisions x + 1 *(yIndex+1) + xIndex.
					strip add:divisions x + 1 * yIndex + xIndex.
				].
			fg add:1; add: strip asIntegerArray.
			]
		]
		ifTrue:[
			newNorm := 0@0@-1.
			0 to: divisions y-1 do:[ :yIndex |
				strip := OrderedCollection new.
				0 to: divisions x do:[ :xIndex |
					strip add:divisions x + 1 * yIndex + xIndex.
					strip add:divisions x + 1 *(yIndex+1) + xIndex.
				].
			fg add: 1; add: strip asIntegerArray.
			].
		].

	self faceGroups: fg.
	normalBuffer atAllPut: newNorm.

	"If 'norm' is nil, it is intentional... it means that the rectangle can be picked from both sides. Preserve this property."
	norm ifNotNil: [norm := newNorm].

	changed := false
]

{ #category : #initialize }
TRectangle >> updateY [

	| dx dy x y z vert texCoord newNorm deltax deltay fg strip |
	mode := GLTriangleStrip.

	dx := self extent x/2.0.
	dy := self extent y/2.0.
	deltax := self extent x/divisions x asFloat.
	deltay := self extent y/divisions y asFloat.

	x := location x.
	y := location y.
	z := location z.

	vert := Vector3 new.
	texCoord := Vector2 new.

	0 to: divisions x do:[ :xIndex |
		0 to: divisions y do:[ :yIndex |
			
			vert x: (xIndex*deltax-dx+x)
				y: (yIndex*deltay-dy+y)
				z: z.
			texCoord u: xIndex/divisions x asFloat v: divisions y - (yIndex/divisions y) asFloat.

			vertexBuffer at: divisions y + 1 * xIndex + yIndex + 1 put: vert.
			texCoordBuffer at: divisions y + 1 * xIndex + yIndex + 1 put: texCoord.
		].
	].

	fg := OrderedCollection new.
	flip 
		ifFalse:[
			newNorm := 0@0@1.
			0 to: divisions x-1 do:[ :xIndex |
				strip := OrderedCollection new.
				0 to: divisions y do:[ :yIndex |
					strip add:divisions y + 1 * xIndex + yIndex.
					strip add:divisions y + 1 *(xIndex+1) + yIndex.
				].
			fg add: 1; add: strip asIntegerArray.
			]
		]
		ifTrue:[
			newNorm := 0@0@-1.
			0 to: divisions x-1 do:[ :xIndex |
				strip := OrderedCollection new.
				0 to: divisions y do:[ :yIndex |
					strip add:divisions y + 1 *(xIndex+1) + yIndex.
					strip add:divisions y + 1 * xIndex + yIndex.
				].
			fg add: 1; add: strip asIntegerArray.
			].
		].

	self faceGroups: fg.
	normalBuffer atAllPut: newNorm.

	"If 'norm' is nil, it is intentional... it means that the rectangle can be picked from both sides. Preserve this property."
	norm ifNotNil: [norm := newNorm].

	changed := false
]
