Class {
	#name : #TPointCloud,
	#superclass : #TPrimitive,
	#instVars : [
		'vertices',
		'normals',
		'colors',
		'pointSize',
		'box'
	],
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TPointCloud >> clear [

	vertices := nil.
	normals := nil.
	colors := nil.
]

{ #category : #accessing }
TPointCloud >> colors: anObject [
	"Set the value of colors"

	colors := anObject
]

{ #category : #initialize }
TPointCloud >> initBounds [

	vertices ifNil: [
		boundSphere := TBoundSphere new.
		boundSphere localPosition: Vector3 new.
		boundSphere radius: 1.0.
		boundSphere frame: self.
		]
	ifNotNil: [
		Transcript show: 'Calculating bounding box point by point....';cr.
		box := TBox new.
		vertices do: [:v|
			box growVertex: v
			].
		vertices do: [:v|
			v -= box center.
			].
		box := TBox new.
		vertices do: [:v|
			box growVertex: v
			].

		boundSphere := TBoundSphere new.
		boundSphere localPosition: box center.
		boundSphere radius: (box radius * 0.5).
		boundSphere frame: self.
		boundSphere box: box.
		
		].

]

{ #category : #initialize }
TPointCloud >> initialize [

	super initialize.

	self clear.

	pointSize := 2.
]

{ #category : #initialize }
TPointCloud >> normalizeDown: aFloatArray [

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
TPointCloud >> normalizeUp: aFloatArray [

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
TPointCloud >> normals: x [

	normals := x.
]

{ #category : #accessing }
TPointCloud >> pointSize: x [
	pointSize := x.
"	self resetCaching."
]

{ #category : #initialize }
TPointCloud >> provideColors [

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
TPointCloud >> renderPrimitive: ogl [

	vertices ifNil: [^super renderPrimitive: ogl].

	ogl glPointSize: pointSize. 

	ogl glEnableClientState: GLVertexArray.

	normals ifNil: [
		ogl glDisable: GLLighting.
		]
	ifNotNil: [
		ogl glEnableClientState: GLNormalArray.
		ogl glNormalPointer:         GLFloat with: 0 with: normals.
		].

	ogl glVertexPointer: 3 with: GLFloat with: 0 with: vertices.
	colors ifNotNil: [
		ogl glEnableClientState: GLColorArray.
		ogl glEnable: GLColorMaterial.
		ogl glColorPointer:  3 with: GLFloat with: 0 with: colors.
		].

	ogl glDrawArrays: GLPoints with: 0 with: vertices size.

	"clean up"
	ogl glDisableClientState: GLColorArray.
	ogl glDisableClientState: GLNormalArray.
	ogl glDisableClientState: GLVertexArray.
	ogl glColor3fv: #(1 1 1)asFloatArray.
	ogl glEnable: GLLighting.
	ogl glDisable: GLColorMaterial.


]

{ #category : #initialize }
TPointCloud >> sphericalShell: numPoints [

	self sphericalShell: numPoints outerRadius: 1.0 innerRadius:  0.9.
]

{ #category : #initialize }
TPointCloud >> sphericalShell: numPoints outerRadius: or innerRadius: ir [
	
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
TPointCloud >> vertices: anObject [
	"Set the value of vertices"

	vertices := anObject.

	self boundsChanged.
]
