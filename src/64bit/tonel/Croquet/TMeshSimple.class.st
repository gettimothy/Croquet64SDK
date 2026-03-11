Class {
	#name : #TMeshSimple,
	#superclass : #TPrimitive,
	#instVars : [
		'mode',
		'vertices',
		'faces',
		'normals',
		'colors',
		'texCoords',
		'pointSize',
		'box',
		'boundsDepth'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TMeshSimple >> boundsDepth: bd [

	boundsDepth := bd.
	self boundsChanged.

]

{ #category : #initialize }
TMeshSimple >> clear [

	vertices := nil.
	normals := nil.
	colors := nil.
]

{ #category : #accessing }
TMeshSimple >> colors: anObject [
	"Set the value of colors"

	colors := anObject
]

{ #category : #accessing }
TMeshSimple >> faces: f [

	faces := f.
]

{ #category : #initialize }
TMeshSimple >> initBounds [

	boundsDepth = 0 
		ifTrue:[boundSphere := TBoundSphere mtfBall: vertices. ]
		ifFalse:[
			boundSphere := TBoundSphere  calcTree: vertices 
											faces: faces
											depth: boundsDepth. 
		].
	boundSphere frame: self.
	boundsChanged := false.
]

{ #category : #initialize }
TMeshSimple >> initialize [

	super initialize.

	self clear.

	pointSize := 2.
	mode := GLTriangles.
	boundsDepth := 0.
]

{ #category : #initialize }
TMeshSimple >> normalizeDown: aFloatArray [

	"assumes values >= 0.
     scales the array s.t. the largest value is 1.0"

	| biggest targ |

	targ := 0.0.

	aFloatArray size < 1 ifTrue: [^nil].

	biggest := 1.0.

	aFloatArray do: [:n|
		n < biggest ifTrue: [
			biggest := n.
			].
		].

   biggest = 0.0 ifTrue: [
		1 to: aFloatArray size do: [:n|
			aFloatArray at: n put: 0.0.
			].		
		]
	ifFalse: [
		1 to: aFloatArray size do: [:n|
			aFloatArray at: n put: ((aFloatArray at: n) + (targ-biggest)).
			].
"		aFloatArray *= (1.0 / biggest)."
		].


	
]

{ #category : #initialize }
TMeshSimple >> normalizeUp: aFloatArray [

	"assumes values >= 0.
     scales the array s.t. the largest value is 1.0"

	| biggest targ |

	targ := 1.0.

	aFloatArray size < 1 ifTrue: [^nil].

	biggest := 0.0.

	aFloatArray do: [:n|
		n > biggest ifTrue: [
			biggest := n.
			].
		].

   biggest = 0.0 ifTrue: [
		1 to: aFloatArray size do: [:n|
			aFloatArray at: n put: 0.0.
			].		
		]
	ifFalse: [
		1 to: aFloatArray size do: [:n|
			aFloatArray at: n put: ((aFloatArray at: n) + (targ-biggest)).
			].
"		aFloatArray *= (1.0 / biggest)."
		].


	
]

{ #category : #accessing }
TMeshSimple >> normals: x [

	normals := x.
]

{ #category : #render }
TMeshSimple >> pick: pointer [

" We are here because we already picked the top level boundSphere, so we know that is true. Now what we need to test against the hierarchy, which will return a list of faces if true - otherwise, it will return nil."

	^ boundSphere pickChildren: pointer.
]

{ #category : #accessing }
TMeshSimple >> pointSize: x [
	pointSize := x.
"	self resetCaching."
]

{ #category : #initialize }
TMeshSimple >> provideColors [

	"make an array of colors to match the vertices"

	| c o blorp |
	self colors: (Vector3Array new: vertices size withAll: #(1 0 0)asFloatArray).

	c := Vector4 new.
	
	1 to: vertices size do: [:n|
		blorp := (vertices at: n) z > 0.
		blorp := false not.
		blorp ifTrue: [
		    o := Vector4 x: 0.6 y: 0.6 z: 0.6 w: 0.0.
			c := (vertices at: n) normalized + o.
			self normalizeUp: c.
			]
		ifFalse: [
		    o := Vector4 x: 0.0 y: 0.0 z: 0.0 w: 0.0.
			c := (vertices at: n) normalized + o.
			self normalizeDown: c.
			].
		colors at: n put: c.
		].


	"self resetCaching."
]

{ #category : #render }
TMeshSimple >> renderPrimitive: ogl [

	vertices ifNil: [^super renderPrimitive: ogl].

	normals ifNil: [
		ogl glDisable: GLLighting.
		].
	ogl drawIndexed: mode
		faces: faces
		vertices: vertices
		normals:normals
		colors: colors
		texCoords: texCoords.
	ogl glEnable: GLLighting.

]

{ #category : #initialize }
TMeshSimple >> sphericalShell: numPoints [

	self sphericalShell: numPoints outerRadius: 1.0 innerRadius:  0.9.
]

{ #category : #initialize }
TMeshSimple >> sphericalShell: numPoints outerRadius: or innerRadius: ir [
	
	| good pt vs irsq orsq ptsq rg m1 or2 ns |

	self clear.

	vs := Vector3Array new: numPoints.
	ns := Vector3Array new: numPoints.
	pt := Vector3      new.
	rg := Random new.
	m1 := Vector3 x: 0.5 y: 0.5 z: 0.5.
	
	irsq := ir * ir.
	orsq := or * or.
	or2 := or * 2.0.

	good := 0.
	[good < numPoints] whileTrue: [
		pt x: rg next
		   y: rg next
		   z: rg next.
		pt -= m1.
		pt *= or2.
		ptsq := pt squaredLength.
		((ptsq > irsq) and: [ptsq < orsq]) ifTrue: [	
			good := good + 1.
			vs at: good put: pt.
			ns at: good put: pt normalized.
			].
		].

	self vertices: vs.
	self normals:  ns.

	self provideColors.

	self boundsChanged.
	
]

{ #category : #accessing }
TMeshSimple >> vertices: anObject [
	"Set the value of vertices"

	vertices := anObject.

	self boundsChanged.
]
