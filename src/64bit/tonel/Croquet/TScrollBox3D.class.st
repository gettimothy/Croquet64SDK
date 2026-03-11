"
TScrollBox3D

This is used to manipulate a 3D portal, as well as acting as a base class for the 3D TEditBox.
"
Class {
	#name : #TScrollBox3D,
	#superclass : #TGroup,
	#instVars : [
		'sides',
		'contents',
		'box',
		'matNorm',
		'matOver',
		'matHilite',
		'matDown',
		'selectedFrame',
		'selectedPoint',
		'selectedCorner',
		'scaleContents',
		'basePosition',
		'baseLength',
		'baseScale',
		'lastSelected',
		'shiftPressed',
		'selectedAction',
		'changed',
		'rotateAround',
		'deferScale',
		'newScale',
		'lastSpin',
		'rotPoint',
		'rotateDirection',
		'radius',
		'boxPoint',
		'sideScale'
	],
	#category : #'Croquet-Objects'
}

{ #category : #actions }
TScrollBox3D >> calcRotateDimension [

	| dir  |

	dir := (selectedFrame translation cross: boxPoint) abs .
	radius := boxPoint length.
	dir x > dir y ifTrue:[
		dir x > dir z ifTrue:[ selectedAction := #rotateBoxX:. ] ifFalse:[  selectedAction := #rotateBoxZ:]
	]ifFalse:[
		dir y > dir z ifTrue:[selectedAction := #rotateBoxY:. ] ifFalse:[ selectedAction := #rotateBoxZ:]
	].

]

{ #category : #accessing }
TScrollBox3D >> changed [

	changed := true.
]

{ #category : #events }
TScrollBox3D >> child: frame [
	super changed: frame.
	changed := true.
]

{ #category : #initialize }
TScrollBox3D >> contents [

	^ contents.
]

{ #category : #initialize }
TScrollBox3D >> contents: conts [

	| extent |
	contents := conts.
	box := self getBox: contents.
	self intoBox.
	extent := box extent.
	box min: (extent/-2.0).
	box max: (extent/2.0).
	self addChild: conts.
	scaleContents := 1.0.
	selectedAction := nil.
	changed := true.
	self updateBox.

]

{ #category : #accessing }
TScrollBox3D >> deferScale: bool [

	deferScale := bool.
]

{ #category : #actions }
TScrollBox3D >> delete [

	self outOfBox.

]

{ #category : #actions }
TScrollBox3D >> doCorner: pointer [

	(pointer frame: selectedFrame pickPlane: selectedPoint normal: (Vector3 x:0 y:0 z: 1)) 
	ifTrue:[
		shiftPressed ifTrue:[^ self scaleBox: pointer.]
		ifFalse:[^ self moveBox: pointer.].
		].
	^ false.
]

{ #category : #actions }
TScrollBox3D >> doEdge: pointer [

	shiftPressed ifTrue:[^ false.]
	ifFalse:[^ self rotateBox: pointer.].
]

{ #category : #events }
TScrollBox3D >> eventMask [

	^ (EventPointerDown bitOr: EventPointerOver).
]

{ #category : #accessing }
TScrollBox3D >> extent [

	contents ifNotNil:[ ^ contents extent ].
	^ nil.
]

{ #category : #accessing }
TScrollBox3D >> extent: ext [

	contents ifNotNil:[ 
		contents extent: ext.
		box := self getBox: contents.].
	changed := true.
]

{ #category : #accessing }
TScrollBox3D >> getBox: cont [

	^ contents boundingBox copy.
]

{ #category : #initialize }
TScrollBox3D >> initialize [

	| txtr |
	super initialize.

	sideScale := 10.0.
	txtr := TTexture new
				initializeWithFileName: 'box.png'
				mipmap: true
				shrinkFit: false.

	matHilite := TMaterial new.
	matHilite ambientColor: TButton hiliteColor.
	matHilite diffuseColor: TButton hiliteColor.
"	matHilite cullFace: false."
	matHilite texture: txtr.
	matHilite allowWireFrame: false.

	matOver := TMaterial new.
	matOver ambientColor: TButton overColor.
	matOver diffuseColor: TButton overColor.
"	matOver cullFace: false."
	matOver texture: txtr.
	matOver allowWireFrame: false.

	matDown := TMaterial new.
	matDown ambientColor: TButton downColor.
	matDown diffuseColor: TButton downColor.
"	matDown cullFace: false."
	matDown texture: txtr.
	matDown allowWireFrame: false.

	matNorm := TMaterial new.
	matNorm ambientColor: TButton normColor.
	matNorm diffuseColor: TButton normColor.
"	matNorm cullFace: false."
	matNorm texture: txtr.
	matNorm allowWireFrame: false.
	
	deferScale := false.
	self makeSides.
	changed := true.

]

{ #category : #initialize }
TScrollBox3D >> initializeWithContents: conts [

	| extent |
	contents := conts.
	box := self getBox: contents.
	self intoBox.
	extent := box extent.
	box min: (extent/-2.0).
	box max: (extent/2.0).
	self addChild: conts.
	scaleContents := 1.0.
	selectedAction := nil.
	changed := true.
	self updateBox.

]

{ #category : #initialize }
TScrollBox3D >> intoBox [

	box := self getBox:contents.
	self localTransform: contents localTransform.
	self translation: self translation + (self orientation localPointToGlobal:box center).
	contents localTransform: Matrix4x4 identity.
	contents translation: (box center negated).
	contents insertFrame: self.
]

{ #category : #initialize }
TScrollBox3D >> makeSides [
	| s g |
	sides := OrderedCollection ofSize: 6.
	1 to: 6 do:[: groupIndex |
		g := TGroup new.
		1 to: 8 do:[:index |
		
			s := TRectangle new.
			s materialAndTexture: matNorm.
			s solid: false.
			s normal: nil. " this allows the user to select from both sides"
			index <= 4 ifTrue:[ s objectName: #doCorner:.]
			ifFalse:[s objectName: #doEdge:.].
			g addChild: s.
			].
		sides at: groupIndex put: g.
		self addChild: g.
		].
	(sides at: 1)rotationAroundX:-90.
	(sides at: 2)rotationAroundX: 90.
	(sides at: 3)rotationAroundY:-90.
	(sides at: 4)rotationAroundY: 90.
	(sides at: 5)rotationAroundY:180.

]

{ #category : #accessing }
TScrollBox3D >> material: mat [

	" do nothing - this is my material - you can't set it externally"

]

{ #category : #actions }
TScrollBox3D >> moveBox: pointer [

	| delta |
	delta := pointer selectedPoint - selectedPoint.
"delta is currently defined in terms of the selectedFrame - need to convert to this frame"
	delta := selectedFrame orientation localPointToGlobal: delta.
	selectedFrame translation: selectedFrame translation + delta.
	contents offset: (contents offset - (delta/contents scale)).
	^ true.

]

{ #category : #initialize }
TScrollBox3D >> outOfBox [

	| p |
	contents localTransform: (self localTransform composeWith: contents localTransform).
	p := self parent.
	p ifNotNil:[
		p removeChild: self.
		p addChild: contents.
	] ifNil:[self removeChild: contents.].
]

{ #category : #events }
TScrollBox3D >> pointerDown: event [

	| trans |
	shiftPressed := event shiftPressed.
	selectedFrame := event selection frame parent.
	selectedFrame = self ifTrue:[selectedFrame := nil. ^self].
	(selectedFrame hasAncestorOrMe: contents) ifTrue:[selectedFrame := nil. ^self].

	trans := event selection frame translation.
	selectedPoint := event selection point + trans.
	selectedAction := event selection frame objectName.
	boxPoint := (selectedFrame localTransform localPointToGlobal: selectedPoint).	
	selectedAction = #doEdge: ifTrue:[ rotPoint := nil. self calcRotateDimension.]
	ifFalse:[
		selectedCorner := (trans x/trans x abs)@(trans y/trans y abs)@0.0.
	].

	basePosition := selectedFrame frameChildren collect:[:fc | fc translation.].
	baseLength := selectedPoint length.
	baseScale := contents scale.
	newScale := 1.0.
	selectedFrame frameChildren do:[:fc | fc material: matDown.].

]

{ #category : #events }
TScrollBox3D >> pointerEnter: event [

	selectedFrame := event selection frame parent.
	selectedFrame = self ifTrue:[selectedFrame := nil. ^self].
	(selectedFrame hasAncestorOrMe: contents) ifTrue:[selectedFrame := nil. ^self].

	selectedFrame frameChildren do:[:fc | fc material: matHilite.].

]

{ #category : #events }
TScrollBox3D >> pointerLeave: event [

	selectedFrame ifNil:[^self].
	selectedFrame frameChildren do:[:fc | fc material: matNorm.].
	selectedFrame := nil.
]

{ #category : #events }
TScrollBox3D >> pointerMove: event [

	| pointer |
	selectedFrame ifNotNil:[
		pointer := event makePointer.
		selectedAction ifNotNil:[ 
			self perform: selectedAction with: pointer. 
			self parentChanged: contents.
		].
	].
]

{ #category : #events }
TScrollBox3D >> pointerOver: event [

	selectedFrame = event selection frame ifFalse:[
		self pointerLeave: event.
		self pointerEnter: event.].

]

{ #category : #events }
TScrollBox3D >> pointerUp: event [

	selectedFrame ifNotNil:[
		selectedFrame frameChildren do:[:fc | fc material: matOver.].
		deferScale ifTrue:[newScale ~= 1.0 ifTrue:[
			contents scale: baseScale *newScale.
	 		box := self getBox: contents.
		]].
		self parentChanged: contents.
		changed := true.
		selectedAction := nil.
		self updateBox.
	].
	selectedFrame := nil.
]

{ #category : #render }
TScrollBox3D >> renderFrame: ogl parent: parent root: root [

	changed ifTrue:[self updateBox. changed := false.].
	^ super renderFrame: ogl parent: parent root: root.
]

{ #category : #initialize }
TScrollBox3D >> resetBox [

	contents localTransform: (self localTransform composeWith: contents localTransform).

	box := self getBox:contents.
	self localTransform: contents localTransform.
	self translation: self translation + (self orientation localPointToGlobal:box center).
	contents localTransform: Matrix4x4 identity.
	contents translation: (box center negated).

]

{ #category : #actions }
TScrollBox3D >> rotateBox: pointer [

	| dir |
	dir := (selectedFrame translation cross: boxPoint) abs .
	radius := boxPoint length.
	dir x > dir y ifTrue:[
		dir x > dir z ifTrue:[ self rotateBoxX: pointer. ] ifFalse:[ self rotateBoxZ: pointer]
	]ifFalse:[
		dir y > dir z ifTrue:[ self rotateBoxY: pointer. ] ifFalse:[ self rotateBoxZ: pointer]
	].

]

{ #category : #actions }
TScrollBox3D >> rotateBoxX: pointer [

	| len delta deltaLoc spto spfrom theta trans |
	" Rotate around the x-axis "

	len := 100.
	(pointer frame: self pickRightCylinderFrom: ( Vector3 x: len  y: 0 z: 0)
		to:( Vector3 x: len negated y: 0 z: 0) radius: radius) 
	ifFalse:["we are not on the cylinder anymore...."
		delta := 2*radius.
		(pointer framePointer row2 dot: (pointer framePosition))  > 0 
			ifFalse:[  delta := delta negated.].
		deltaLoc := pointer framePointer row2 * delta.
		(pointer frame: self pickRightCylinderFrom: (Vector3 x: len  y: deltaLoc y z: deltaLoc z)
			to: ( Vector3 x: len negated y: deltaLoc y z: deltaLoc z) radius: radius)
				ifFalse:[lastSpin := nil. ^ false.].
		spto := pointer selectedPoint copy- deltaLoc.
		spto x: 0
			y: spto y negated
			z: spto z negated.
			]
	ifTrue: [spto := pointer selectedPoint copy.].
	rotPoint ifNil:[
		rotPoint := spto. 
		(rotPoint - boxPoint) length >0.01 ifTrue:[rotateDirection := -1.0.] ifFalse:[rotateDirection := 1.0.].
	].
	spfrom := rotPoint copy.
	spfrom x: 0.0.
	spfrom normalize.
	spto x: 0.0.
	spto normalize.
	theta := ((spfrom y * spto z) - (spto y * spfrom z))"/selectedRadiusSquared".
	theta < -1.0 ifTrue:[theta:= -1.0].
	theta > 1.0 ifTrue:[theta := 1.0].
	theta := theta arcSin radiansToDegrees/2.0.
	lastSpin := Matrix4x4 identity rotationAroundX: theta.

	trans := self translation.
	self translationX: 0.0 y:0.0 z:0.0.
	self localTransform: (self localTransform composeWith: lastSpin).
	self translation: trans.
	^ true.

]

{ #category : #actions }
TScrollBox3D >> rotateBoxY: pointer [

	| trans spfrom spto deltaLoc theta len delta |
		" Rotate around the y-axis "

		len := 100.0.
		(pointer frame: self pickRightCylinderFrom: ( Vector3 x: 0.0 y: len z: 0.0)
				to: (Vector3 x: 0.0 y: len negated z: 0.0) radius: radius)
			ifFalse: [ "we are not on the cylinder anymore...."
			delta := 2*radius.
			(pointer framePointer row1 dot: (pointer framePosition)) > 0
				ifFalse:[ delta := delta negated ].
			deltaLoc := pointer framePointer row1 * delta.
			(pointer frame: self pickRightCylinderFrom: (Vector3 x: deltaLoc x y: len z: deltaLoc z )
				to: (Vector3 x: deltaLoc x y: len negated z: deltaLoc z) radius: radius)
				ifFalse:[lastSpin := nil. ^ false.].
			spto := pointer selectedPoint copy- deltaLoc.
			spto x: spto x negated
				y: 0
				z: spto z negated.
			]
	ifTrue: [spto := pointer selectedPoint copy.].
	rotPoint ifNil:[
		rotPoint := spto. 
		(rotPoint - boxPoint) length >0.01 ifTrue:[rotateDirection := -1.0.] ifFalse:[rotateDirection := 1.0.].
	].

	spfrom := rotPoint copy.
	spfrom y: 0.0.
	spfrom normalize.
	spto y: 0.0.
	spto normalize.
	theta := ((spfrom z * spto x) - (spto z * spfrom x))"/selectedRadiusSquared".
	theta < -1.0 ifTrue:[theta:= -1.0].
	theta > 1.0 ifTrue:[theta := 1.0].
	theta := theta arcSin radiansToDegrees/2.0.
	lastSpin := Matrix4x4 identity rotationAroundY: theta.

	trans := self translation.
	self translationX: 0.0 y:0.0 z:0.0.
	self localTransform: (self localTransform composeWith: lastSpin).
	self translation: trans.
	^ true.

]

{ #category : #actions }
TScrollBox3D >> rotateBoxZ: pointer [

	| delta trans spfrom spto deltaLoc theta len |
		" Rotate around the z-axis "

		len := 100.0.
		(pointer frame: self pickRightCylinderFrom: (Vector3 x: 0.0 y: 0.0 z: len)
				to: (Vector3 x: 0.0 y: 0.0 z: len negated) radius: radius)
			ifFalse: [ "we are not on the cylinder anymore...."
			delta := 2*radius.
			(pointer framePointer row2 dot: (pointer framePosition))  > 0 
				ifFalse:[  delta := delta negated. ].
			deltaLoc := pointer framePointer row2 * delta.
			(pointer frame: self pickRightCylinderFrom: (Vector3 x: deltaLoc x y: deltaLoc y z: len)
				to: (Vector3 x: deltaLoc x y: deltaLoc y z: len negated) radius: radius)
				ifFalse:[lastSpin := nil. ^ false.].
			spto := pointer selectedPoint copy- deltaLoc.
			spto x: spto x negated
				y: spto y negated
				z: 0.
			]
	ifTrue: [spto := pointer selectedPoint copy.].

	rotPoint ifNil:[
		rotPoint := spto. 
		(rotPoint - boxPoint) length >0.01 ifTrue:[rotateDirection := -1.0.] ifFalse:[rotateDirection := 1.0.].
	].
	spfrom := rotPoint copy.
	spfrom z: 0.0.
	spfrom normalize.
	spto z: 0.0.
	spto normalize.
	theta := ((spfrom x * spto y) - (spto x * spfrom y))"/selectedRadiusSquared".
	theta < -1.0 ifTrue:[theta:= -1.0].
	theta > 1.0 ifTrue:[theta := 1.0].
	theta := theta arcSin radiansToDegrees/2.0.
	lastSpin := Matrix4x4 identity rotationAroundZ: theta.

	trans := self translation.
	self translationX: 0.0 y:0.0 z:0.0.
	self localTransform: (self localTransform composeWith: lastSpin).
	self translation: trans.
	^ true.

]

{ #category : #actions }
TScrollBox3D >> scaleBox: pointer [

	| mn fc sp mnBase scl |
	sp := pointer selectedPoint abs.	
	selectedPoint := selectedPoint abs.
	mn := sp x min: sp y.
	mnBase := selectedPoint x min: selectedPoint y.
	scl := mn/mnBase.
	newScale := scl * newScale.
	newScale < 0.1 ifTrue:[newScale := 0.1].
	selectedPoint := sp.
	fc := selectedFrame frameChildren.
	1 to: 8 do:[:index | (fc at: index) translation: (basePosition at: index) *newScale.].
	deferScale ifFalse:[contents scale: baseScale *newScale].
	^ true.

]

{ #category : #accessing }
TScrollBox3D >> sideScale: factor [

	"Set the scaling factor applied to the control handles.
      10.0 is the default value; larger values make smaller handles."

	factor <= 0 ifTrue: [
		self error: 'TScrollBox3D control scale must be positive.'.
	] ifFalse: [
		sideScale := factor.
	].
]

{ #category : #initialize }
TScrollBox3D >> target [

	^ contents.
]

{ #category : #initialize }
TScrollBox3D >> updateBox [

	| mn mx corner extent center delta |
	self resetBox.
	box := self getBox: contents.
	mn := box min.
	mx := box max.

	corner := (mx-mn).
	extent := (box extent x + box extent y + box extent z)/2.5/sideScale.
"	extent := box extentMax/scale."

	corner := 1.01*(corner-extent)/2.0.
	corner := corner max: extent@extent@extent.
	mx := mx max: (box center + ((extent@extent@extent)*1.5)).
	mn := mn min: (box center -((extent@extent@extent)*1.5)).
	delta := 1.01*(mx-mn/2.0).
	center := box center+(box center negated).
	(sides at: 1) translation:  center+(0@delta y@0).
	(sides at: 2) translation:  center-(0@delta y@0).
	(sides at: 3) translation:  center-(delta x@0@0).
	(sides at: 4) translation:  center+(delta x@0@0).
	(sides at: 5) translation:  center-(0@0@delta z).
	(sides at: 6) translation:  center+(0@0@delta z).

{ 	corner x@corner z@0. 
	corner x@corner z@0. 
	corner z@corner y@0. 
	corner z@corner y@0.
	corner x@corner y@0.
	corner x@corner y@0. }
	doWithIndex:[ :crnr : index| | group |
		group := sides at: index.
		group frameChildren do:[ :fc | fc extent: extent@extent.].
		(group frameChildren at: 1) translation: (crnr x@crnr y@0).
		(group frameChildren at: 2) translation: (crnr x@crnr y negated@0).
		(group frameChildren at: 3) translation: (crnr x negated@crnr y@0).
		(group frameChildren at: 4) translation: (crnr x negated@crnr y negated@0).

		(group frameChildren at: 5) translation: (crnr x @ 0 @ 0).
		(group frameChildren at: 6) translation: (0 @ crnr y @ 0).
		(group frameChildren at: 7) translation: (crnr x negated@ 0 @ 0).
		(group frameChildren at: 8) translation: (0 @ crnr y negated @ 0).
		].

]
