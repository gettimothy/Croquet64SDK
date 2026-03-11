"
TSierpinski generates a Sierpinski pyramid. 
"
Class {
	#name : #TSierpinski,
	#superclass : #TPrimitive,
	#instVars : [
		'depth',
		'scale',
		'vertices',
		'normals',
		'surface1',
		'surface2',
		'surface3',
		'surface4',
		'vIndex',
		'sIndex',
		'changed'
	],
	#category : #'Croquet-Demo'
}

{ #category : #accessing }
TSierpinski >> depth [

	^ depth.
]

{ #category : #accessing }
TSierpinski >> depth: dp [

	depth := dp.
	depth <=0 ifTrue:[depth := 1].
	changed := true.

]

{ #category : #events }
TSierpinski >> eventMask [
	^EventKeyboard
]

{ #category : #initialize }
TSierpinski >> initialize [
	super initialize.	
	depth := 4.
	scale := 1.0.
	changed := true.
	self update.
	^self
]

{ #category : #events }
TSierpinski >> keyDown: event [
	| c |
	c := event keyValue asCharacter.
	c := c asInteger - $0 asInteger.
	(c >=0 and: [c<=9]) ifTrue:[self value: c.].

]

{ #category : #events }
TSierpinski >> keyStroke: event [
	| c |
	c := event keyValue asCharacter.
	c := c asInteger - $0 asInteger.
	(c >=0 and: [c<=9]) ifTrue:[self value: c.].

]

{ #category : #render }
TSierpinski >> pick: pointer [

	"This makes pick: less dependent on the rendering activity. 
	 It's a patch until the TPrimitive changed/update/render legacy is repaired."
	changed
		ifTrue: [self update].

	(pointer pickTriangle: (normals at: 1) 
		tri: (vertices at: 3) 
		tri: (vertices at: 2)
		tri: (vertices at: 1)) ifTrue:[ ^ true. ].

	(pointer pickTriangle: (normals at: 2) 
		tri: (vertices at: 4) 
		tri: (vertices at: 3)
		tri: (vertices at: 1)) ifTrue:[ ^ true. ].

	(pointer pickTriangle: (normals at: 3) 
		tri: (vertices at: 2) 
		tri: (vertices at: 4)
		tri: (vertices at: 1)) ifTrue:[ ^ true ].

	(pointer pickTriangle: (normals at: 4) 
		tri: (vertices at: 2) 
		tri: (vertices at: 3)
		tri: (vertices at: 4)) ifTrue:[ ^ true. ].

	^ false.
]

{ #category : #render }
TSierpinski >> renderPrimitive: ogl [

	| mode |
	changed
		ifTrue: [self update].
	mode := (ogl forceWire ifTrue:[GLLineStrip] ifFalse:[GLTriangles]).
	ogl glEnableClientState: GLVertexArray.
	ogl
		glVertexPointer: 3
		with: GLFloat
		with: 0
		with: vertices.
"	norm := (vertices
				at: (surface1 at: 1))
				cross: (vertices
						at: (surface1 at: 2)) normalized."
	ogl glNormal3fv: (normals at: 1);
		glDrawElements: mode
		with: sIndex - 1
		with: GLUnsignedInt
		with: surface1 - 1.
"	norm := (vertices
				at: (surface2 at: 1))
				cross: (vertices
						at: (surface2 at: 2)) normalized."
	ogl glNormal3fv: (normals at: 2);
		glDrawElements: mode
		with: sIndex - 1
		with: GLUnsignedInt
		with: surface2 - 1.
"	norm := (vertices
				at: (surface3 at: 1))
				cross: (vertices
						at: (surface3 at: 2)) normalized."
	ogl glNormal3fv: (normals at: 3);
		glDrawElements: mode
		with: sIndex - 1
		with: GLUnsignedInt
		with: surface3 - 1.
"	norm := (vertices
				at: (surface4 at: 1))
				cross: (vertices
						at: (surface4 at: 2)) normalized."
	ogl glNormal3fv: (normals at: 4);
		glDrawElements: mode
		with: sIndex - 1
		with: GLUnsignedInt
		with: surface4 - 1.
	ogl glDisableClientState: GLVertexArray.


]

{ #category : #accessing }
TSierpinski >> scale [

	^ scale.
]

{ #category : #accessing }
TSierpinski >> scale: sc [

	scale := sc.
	changed :=  true.
	self boundsChanged.

]

{ #category : #initialize }
TSierpinski >> split: ind depth: dp [
	 | c indexArray b1 b2 b3 b4 b5 b6|
	
	0 = (dp - 1) ifTrue: [
		surface1 at: sIndex put: (ind at: 1). 
		surface1 at: sIndex+1 put: (ind at: 2). 
		surface1 at: sIndex+2 put: (ind at: 3).

		surface2 at: sIndex put: (ind at: 1).
		surface2 at: sIndex+1 put: (ind at: 3). 
		surface2 at: sIndex+2 put: (ind at: 4).

		surface3 at: sIndex put: (ind at: 1). 
		surface3 at: sIndex+1 put: (ind at: 4). 
		surface3 at: sIndex+2 put: (ind at: 2).

		surface4 at: sIndex put: (ind at: 4). 
		surface4 at: sIndex+1 put: (ind at: 3). 
		surface4 at: sIndex+2 put: (ind at: 2). 
		sIndex := sIndex+3.]
 		
	ifFalse: [
		indexArray := IntegerArray ofSize: 4.

		" Make all of the new points "
		c := ((vertices at: (ind at: 1))+(vertices at: (ind at: 2)))/2.0.
		b1 := vIndex. vertices at: vIndex put: c. vIndex := vIndex + 1.
		c := ((vertices at: (ind at: 1))+(vertices at: (ind at: 3)))/2.0.
		b2 := vIndex. vertices at: vIndex put: c. vIndex := vIndex + 1.
		c := ((vertices at: (ind at: 1))+(vertices at: (ind at: 4)))/2.0.
		b3 := vIndex. vertices at: vIndex put: c. vIndex := vIndex + 1.
		c := ((vertices at: (ind at: 2))+(vertices at: (ind at: 3)))/2.0.
		b4 := vIndex. vertices at: vIndex put: c. vIndex := vIndex + 1.
		c := ((vertices at: (ind at: 3))+(vertices at: (ind at: 4)))/2.0.
		b5 := vIndex. vertices at: vIndex put: c. vIndex := vIndex + 1.
		c := ((vertices at: (ind at: 4))+(vertices at: (ind at: 2)))/2.0.
		b6 := vIndex. vertices at: vIndex put: c. vIndex := vIndex + 1.

		indexArray at: 1 put: (ind at: 1).
		indexArray at: 2 put: b1.
		indexArray at: 3 put: b2.
		indexArray at: 4 put: b3.
		self split: indexArray depth: dp-1.

		indexArray at: 1 put: b1.
		indexArray at: 2 put: (ind at: 2).
		indexArray at: 3 put: b4.
		indexArray at: 4 put: b6.
		self split: indexArray depth: dp-1.

		indexArray at: 1 put: b2.
		indexArray at: 2 put: b4.
		indexArray at: 3 put: (ind at: 3).
		indexArray at: 4 put: b5.
		self split: indexArray depth: dp-1.

		indexArray at: 1 put: b3.
		indexArray at: 2 put: b6.
		indexArray at: 3 put: b5.
		indexArray at: 4 put: (ind at: 4).
		self split: indexArray depth: dp-1.
		]


]

{ #category : #initialize }
TSierpinski >> update [
	| sigma h v c d n1 n2 |
	" This method gets called when anything is changed."

	surface1 := IntegerArray ofSize: 3*(4 raisedTo: (depth-1)).
	surface2 := IntegerArray ofSize: 3*(4 raisedTo: (depth-1)).
	surface3 := IntegerArray ofSize: 3*(4 raisedTo: (depth-1)).
	surface4 := IntegerArray ofSize: 3*(4 raisedTo: (depth-1)).

	sigma := 0.
	1 to: depth do:[ :i | sigma := sigma + (4 raisedTo: i)].
	vertices := Vector3Array new: 4+(6*sigma).
	
	h := (1- (0.5*0.5))sqrt.
	c := (0.5*0.5)/h.
	v := (1- ((h-c)*(h-c)))sqrt.
	d := (c*v)/h.

	vertices at: 1 put: scale * (Vector3 x: -0.5 y: d negated z: c negated).
	vertices at: 2 put: scale * (Vector3 x: 0.5 y: d negated z: c negated).
	vertices at: 3 put: scale * (Vector3 x: 0.0 y: d negated z: h-c).
	vertices at: 4 put: scale * (Vector3 x: 0.0 y: v-d z: 0.0).

	vIndex := 5.
	sIndex := 1.
	self split: #(1 2 3 4) depth: depth.

	normals := Vector3Array new: 4.

	n1 := (vertices at: (surface1 at:2)) - (vertices at: (surface1 at: 1)).
	n2 := (vertices at: (surface1 at:3)) - (vertices at: (surface1 at: 1)).
	normals at: 1 put: ((n1 cross: n2) normalized).
	n1 := (vertices at: (surface2 at:2)) - (vertices at: (surface2 at: 1)).
	n2 := (vertices at: (surface2 at:3)) - (vertices at: (surface2 at: 1)).
	normals at: 2 put:  ((n1 cross: n2) normalized).
	n1 := (vertices at: (surface3 at:2)) - (vertices at: (surface3 at: 1)).
	n2 := (vertices at: (surface3 at:3)) - (vertices at: (surface3 at: 1)).
	normals at: 3 put:  ((n1 cross: n2) normalized).
	n1 := (vertices at: (surface4 at:2)) - (vertices at: (surface4 at: 1)).
	n2 := (vertices at: (surface4 at:3)) - (vertices at: (surface4 at: 1)).
	normals at: 4 put:  ((n1 cross: n2) normalized).
	boundSphere := TBoundSphere localPosition: (Vector3 x:0.0 y:0.0 z:0.0) radius: scale*(v-d).
	boundSphere frame: self.
	self boundsChanged.
	changed := false.
]

{ #category : #accessing }
TSierpinski >> value: val [
	val isInteger ifTrue:[
		(val >=1 and: [val <= 7]) ifTrue: [
		self depth: val.].].

]
