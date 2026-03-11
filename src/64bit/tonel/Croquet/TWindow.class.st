"
TWindow is the Croquet windowing system. It can handle both 2D and 3D contents. Objects that are primarily 2D can be added via #contents:. 3D objects that require the removal of the back face of the window can be added via #contents3D:.
"
Class {
	#name : #TWindow,
	#superclass : #TGroup,
	#instVars : [
		'windowFrame',
		'windowButtons',
		'rectFront',
		'rectBack',
		'splitRect',
		'frameOn',
		'tinyCube',
		'alpha',
		'dalpha',
		'matNorm',
		'matOver',
		'matDown',
		'matRectNorm',
		'matRectOver',
		'matRectDown',
		'matHilite',
		'matTiny',
		'selectedPoint',
		'cameraNorm',
		'selectedFrame',
		'cameraLookUp',
		'pointerXY',
		'selectedNorm',
		'selectedObject',
		'selectedRadiusSquared',
		'selectedRadius',
		'eventNum',
		'spin',
		'lastSpin',
		'spinTime',
		'lastTime',
		'deltaTime',
		'contents',
		'saveContents',
		'contentsOn',
		'isBrowser',
		'contents3D',
		'stepping'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Window'
}

{ #category : #'as yet unclassified' }
TWindow class >> new [
	"TWindow uses disk resources, including expensive ASE importing.  
	 We cache a prototype (an island import/export stream) in the island,
       and create all but the first instance from that."

	| proto result |

	[ 
		proto := Processor activeIsland at: #TWindowProtoData ifAbsent: [nil].
		proto ifNil: [
			proto := TIslandCopier new export:(result := self basicNew initialize).
			Processor activeIsland at: #TWindowProtoData put: proto.
			^ result.
		].
		^ TIslandCopyImporter new importData:proto.

	] ifError: [ : msg |
		Transcript cr; show: 'TWindow prototype failed: ', msg.
		^ self basicNew initialize.
	].


]

{ #category : #actions }
TWindow >> closeContents [
	contents ifNotNil:[
		contentsOn ifTrue:[
			self removeChild: rectFront.
			rectFront := saveContents.
			contentsOn := false.
			self addChild: rectFront.
			contents3D ifTrue:[self addChild: rectBack].
			self extent: rectFront extent asPoint.
			windowButtons showOpenButton.
			].
		].

]

{ #category : #accessing }
TWindow >> contents [

	^ contents.

]

{ #category : #accessing }
TWindow >> contents3D: cont [
	
	contents3D := true.
	self contents: cont.
	windowFrame doInside: true.
	self removeChild: rectBack.

]

{ #category : #accessing }
TWindow >> contents: cont [
	
	contents ifNotNil:[ " put window into a known state "
		contents = rectFront ifTrue:[
		self removeChild: rectFront.
		rectFront := saveContents.
		self addChild: rectFront.]].
	
	contents := cont.
	contents3D ifFalse:[
		contents translation: (contents translation + (Vector3 x:0 y:0 z:windowFrame radius)).].
	contentsOn := true.
	self removeChild: rectFront.
	saveContents := rectFront.
	rectFront := contents.
	contents material: matRectNorm.
	rectFront extent: windowFrame extent.
	self extent: rectFront extent asPoint.
	rectBack extent: rectFront extent asPoint.
	windowFrame extent: rectFront extent asPoint.
	self addChild: rectFront.
	windowButtons showCloseButton.

]

{ #category : #initialize }
TWindow >> createWindowButtons [
	windowButtons := TWindowButtons new initializeWithWindow: self extent: windowFrame extent.

]

{ #category : #initialize }
TWindow >> createWindowFrame [
	windowFrame := TWindowFrame new.
	matHilite := nil.  "let the window frame create it, for now."
]

{ #category : #actions }
TWindow >> doKillWindow [

	frameParent removeChild: self.
	contents ifNotNil:[ 
		contents isPortal ifTrue:[ 
			contents kill.
			contents := nil.
			].
		].


]

{ #category : #events }
TWindow >> eventMask [

	^ EventPointerOver bitOr: EventPointerDown.
]

{ #category : #accessing }
TWindow >> extent [

	^ windowFrame extent asPoint

]

{ #category : #accessing }
TWindow >> extent: ext [

	| sz |

	rectFront extent: ext.
	sz := rectFront extent asPoint. " The rectFront might have something to say about this..."
	rectBack extent: sz.
	windowFrame extent: sz.
	windowButtons extent: sz.
	saveContents ifNotNil:[saveContents extent: sz].

]

{ #category : #accessing }
TWindow >> frameOn [

	^ windowFrame frameOn.
]

{ #category : #accessing }
TWindow >> frameOn: bool [

	windowFrame frameOn: bool.
]

{ #category : #actions }
TWindow >> gotoWindow: event [

	| front distance trans dy aspect atar |
	atar := event avatar ifNil:[^self].
	(self hasAncestor: atar) ifTrue:[^ self]. "don't go there"
	(self root = atar root) ifFalse:[^self]. "don't go there either"
	dy := self extent y.
	dy := dy/2.0.
	distance := dy/((atar viewAngle degreesToRadians/2.0) tan).
	aspect := self extent x/self extent y.
	aspect > atar viewAspect
 		ifTrue:[ distance := aspect*distance/atar viewAspect.].
	distance := distance + windowFrame radius.
	front := Vector3 x: 0 y: 0 z: distance.
	front := self orientation localPointToGlobal: front.
	front := self translation + front.
	trans := self localTransform copy.
	trans translation: front.
	atar goto: trans count: 6. 
]

{ #category : #accessing }
TWindow >> grabButton: bool [

	windowButtons grabButton: bool.
]

{ #category : #actions }
TWindow >> grabWindow: event [
	| atar |
	atar := event avatar ifNil:[^nil].
	atar startCarrying: self.
]

{ #category : #initialize }
TWindow >> initialize [
	super initialize.
	self createWindowFrame.
	isBrowser := false.
	tinyCube := TCube new.
	tinyCube extentX: 0.1 y: 0.1 z: 0.1.
	tinyCube visible: false.
	self addChild: windowFrame.
	self addChild: tinyCube.
	matNorm := TMaterial new.
	matNorm ambientColor: #(0.5 0.7 0.7 0.5).
	matNorm diffuseColor: #(0.5 0.7 0.7 0.5).
	windowFrame material: matNorm.

	matOver := TMaterial new.
	matOver ambientColor: #(0.2 0.5 1.0 0.8).
	matOver diffuseColor: #(0.2 0.5 1.0 0.8).

	matDown := TMaterial new.
	matDown ambientColor: #(0.2 1.0 0.5 0.8).
	matDown diffuseColor: #(0.2 1.0 0.5 0.8).

	matTiny := TMaterial new.
	matTiny ambientColor: #(1.0 1.0 0.2 1.0).
	matTiny diffuseColor: #(1.0 1.0 0.2 1.0).
	tinyCube material: matTiny.

	alpha := 0.
	dalpha := 1.

	matRectNorm := TMaterial new.
	matRectNorm ambientColor: #(0.8 0.8 0.8 0.5).
	matRectNorm diffuseColor: #(0.8 0.8 0.8 0.5).

	matRectOver := TMaterial new.
	matRectOver ambientColor: #(1.0 1.0 1.0 0.8).
	matRectOver diffuseColor: #(1.0 1.0 1.0 0.8).

	matRectDown := TMaterial new.
	matRectDown ambientColor: #(1.0 1.0 1.0 0.9).
	matRectDown diffuseColor: #(1.0 1.0 1.0 0.9).
	matRectDown emissiveColor: #(1.0 1.0 1.0 1.0).

	rectFront := TRectangle new.
	rectFront extent: windowFrame extent asPoint.
	rectFront location: (Vector3 x:0.0 y:0.0 z: windowFrame radius).
	rectFront material: matRectNorm.

	rectFront objectName:'rectFront'.
	self addChild: rectFront.

	rectBack := TRectangle new.
	rectBack extent: windowFrame extent asPoint.
	rectBack location: (Vector3 x:0.0 y:0.0 z: windowFrame radius negated).
	rectBack flip: true.
	rectBack material: matRectNorm.
	rectBack objectName: 'rectBack'.
	self addChild: rectBack.
	
	windowFrame frameOn: true.
	self createWindowButtons.
	self addChild: windowButtons.
	contentsOn := false.
	contents3D := false.
	stepping := false.
	eventNum := nil.
	^self

]

{ #category : #testing }
TWindow >> isBrowser [

	^ isBrowser ifNil:[false].
]

{ #category : #accessing }
TWindow >> isBrowser: bool [
	
	isBrowser := bool.
]

{ #category : #testing }
TWindow >> isSolid [

	^ false.
]

{ #category : #testing }
TWindow >> isWindow [

	^ true.
]

{ #category : #actions }
TWindow >> killWindow [
	frameParent removeChild: self.
	contents ifNotNil:[contents := nil].
]

{ #category : #accessing }
TWindow >> matRectDown [
	^matRectDown
]

{ #category : #accessing }
TWindow >> matRectDown: aMaterial [
	matRectDown := aMaterial
]

{ #category : #accessing }
TWindow >> matRectNormal [
	^matRectNorm
]

{ #category : #accessing }
TWindow >> matRectNormal: aMaterial [
	matRectNorm := aMaterial
]

{ #category : #accessing }
TWindow >> matRectOver [
	^matRectOver
]

{ #category : #accessing }
TWindow >> matRectOver: aMaterial [
	matRectOver := aMaterial
]

{ #category : #accessing }
TWindow >> materialDown [
	^ matDown
]

{ #category : #accessing }
TWindow >> materialHilite [
	^ matHilite
]

{ #category : #accessing }
TWindow >> materialNorm [

	^ matNorm.
]

{ #category : #accessing }
TWindow >> materialOver [
	^ matOver
]

{ #category : #actions }
TWindow >> moveWindow: event [

	| delta  pointer |
	pointer := event makePointer.
	(pointer frame: self pickPlane: selectedPoint normal: cameraNorm) ifTrue:[
		delta := selectedPoint - pointer selectedPoint.
		self translation: (self translation - (self orientation localPointToGlobal: delta)).
		^ true.].
	^ false.
]

{ #category : #actions }
TWindow >> openContents [

	contents ifNotNil:[
		contentsOn ifFalse:[
			self removeChild: rectFront.
			contents3D ifTrue:[self removeChild: rectBack.].
			contentsOn := true.
			rectFront := contents.
			self addChild: rectFront.
			self extent: windowFrame extent asPoint.
			windowButtons showCloseButton.
			].
		].

]

{ #category : #events }
TWindow >> pointerDown: event [

	selectedFrame := event selection frame.
	selectedPoint := event selection point.
	selectedFrame = windowFrame ifTrue:[ 
		cameraNorm := self inverseGlobalOrientation localPointToGlobal: 
			event selection cameraTransform lookAt negated.
		eventNum := event selection index.
		selectedRadiusSquared := 
			(selectedPoint x * selectedPoint x) + (selectedPoint z * selectedPoint z).
		selectedRadius := selectedRadiusSquared sqrt.
		tinyCube translation: selectedPoint.
		tinyCube visible: true.
		cameraLookUp := event selection cameraTransform lookUp.
	] ifFalse:[ self resetEventNum.].
	windowFrame material: matDown.
	rectFront material: matRectDown.
	rectBack material: matRectDown.	

	selectedNorm := event selection normal.

	self localTransform: self localTransform.
	self spin: nil.
	lastSpin := nil.
	lastTime := self now.
	spinTime := 0.

]

{ #category : #events }
TWindow >> pointerEnter: event [

	selectedFrame := event selection frame.
	windowFrame material: matOver.
	windowButtons enable.
	rectFront material: matRectOver.
	rectBack material: matRectOver.

]

{ #category : #events }
TWindow >> pointerLeave: event [ 

	windowFrame material: matNorm.
	windowButtons disable.
	rectFront material: matRectNorm.
	rectBack material: matRectNorm.
	windowFrame hiliteSection: nil.

]

{ #category : #events }
TWindow >> pointerMove: event [
	"Same as superclass, but with different event numbers."

	eventNum ifNil: [^ self].

"RESIZE THE WINDOW"
	(#(0.125 0.375 0.625 0.875) includes: eventNum) ifTrue:[ ^ self resizeWindow: event. ].

"ROTATE AROUND THE Y-AXIS"
	(#(0.25 0.75) includes: eventNum) ifTrue: [ ^ self rotateWindow: event.].

" MOVE THE WINDOW PERPENDICULAR TO THE CAMERA"
	(eventNum = 0.0 ) ifTrue:[ ^ event shiftPressed ifTrue:[self zoomWindow: event.]
	ifFalse:[self moveWindow: event.]].
" MOVE THE WINDOW PARALLEL TO THE CAMERA "
	(eventNum = 0.5) ifTrue:[ ^ event shiftPressed ifTrue:[self moveWindow: event.]
		ifFalse:[self zoomWindow: event.].].

]

{ #category : #events }
TWindow >> pointerOver: event [

	| frm |
	selectedFrame ~= event selection frame ifTrue:[
		selectedFrame := event selection frame.].
	(frm := event selection frame) ifNotNil:[
		frm objectName = 'windowFrame' ifTrue:[
			windowFrame hiliteSection: event selection index.
			^ true]].
	rectFront = event selection frame ifTrue:[
		windowFrame hiliteSection: nil.].

]

{ #category : #events }
TWindow >> pointerUp: pointer [

	windowFrame material: matNorm.
	windowFrame hiliteSection: nil.
	rectFront material: matRectNorm.
	rectBack material: matRectNorm.
	tinyCube visible: false.
	self now asFloat - lastTime > 20.0 ifTrue:[spinTime := self now asFloat - lastTime].
	(spinTime<300.0 and:[spinTime> 10.0])ifTrue:[
		self spin: lastSpin.
	].
	lastSpin := nil.
	selectedFrame = rectFront ifTrue:[
		contentsOn ifFalse:[ self openContents. ].].

]

{ #category : #accessing }
TWindow >> radius [

	^ windowFrame radius.
]

{ #category : #accessing }
TWindow >> radius: rad [

	^ windowFrame radius:rad.
]

{ #category : #accessing }
TWindow >> rectBack [

	^ rectBack.

]

{ #category : #accessing }
TWindow >> rectBack: rect [
	self removeChild: rectBack.
	rectBack := rect. 		
	rectBack extent: windowFrame extent asPoint.
	rectBack location: (Vector3 x:0.0 y:0.0 z: windowFrame radius negated).
	rectBack flip: true.
	rectBack material: matRectNorm.
	rectBack objectName: 'rectBack'.
	self addChild: rectBack.


]

{ #category : #accessing }
TWindow >> rectFront [

	contentsOn ifFalse:[ 
		^ rectFront. 		
		] ifTrue:[ ^ saveContents.].
	^ rectFront.
]

{ #category : #accessing }
TWindow >> rectFront: rf [

	contentsOn ifFalse:[ 
		rectFront := rf. 		
		rectFront extent: windowFrame extent asPoint.
		self extent: rectFront extent asPoint.
		] ifTrue:[ saveContents := rf.].
	rf translation: (rf translation + (Vector3 x:0 y:0 z:windowFrame radius)).


]

{ #category : #actions }
TWindow >> releaseWindow [

	self releaseToRoot.

]

{ #category : #actions }
TWindow >> releaseWindow: event [

	event avatar carryingRelease: self.

]

{ #category : #private }
TWindow >> resetEventNum [
	eventNum := nil
]

{ #category : #actions }
TWindow >> resizeWindow: event [
	"Same as superclass, but with different event numbers."
	| delta deltaLoc sz pointer |
	pointer := event makePointer.
	(pointer frame: windowFrame pickPlane: selectedPoint normal: windowFrame frontNorm) ifTrue:[
		delta := selectedPoint - pointer selectedPoint.
		deltaLoc := delta/2.0.

		0.875 = eventNum ifTrue:[ delta y: delta y negated. ].
		0.125 = eventNum ifTrue:[ delta x: delta x negated. delta y: delta y negated.].
		0.375 = eventNum ifTrue:[ delta x: delta x negated. ].
		" 0.625 = eventNum ifTrue:[ --- do nothing --- ]."
		sz := windowFrame extent asPoint.
		sz := (sz x + delta x) @ (sz y + delta y) max:1.0@1.0.
		self extent: sz.
		self translation: (self translation - (self orientation localPointToGlobal: deltaLoc)).
		selectedPoint := selectedPoint - (Vector3 x: deltaLoc x y: deltaLoc y z: 0.0).
		tinyCube translation: selectedPoint.
		^ true.].
	^ false.
]

{ #category : #actions }
TWindow >> rotateWindow: event [

	| delta trans spfrom spto deltaLoc theta pointer |
		" Rotate around the y-axis "
	spinTime := self now asFloat - lastTime.
	lastTime := self now asFloat.
	pointer := event makePointer.
		(pointer frame: self pickRightCylinderFrom: (Vector3 x: 0.0 y: 100.0 z: 0.0)
				to: (Vector3 x: 0.0 y: -100.0 z: 0.0) radius: selectedRadius)
			ifFalse: [ "we are not on the cylinder anymore...."
			delta := 2*selectedRadius.
			(pointer framePointer row1 dot: (pointer framePosition))  > 0 
				ifFalse:[  delta := delta negated.].
			deltaLoc := pointer framePointer row1 * delta.
			(pointer frame: self pickRightCylinderFrom: (Vector3 x: deltaLoc x y: 100.0 z: deltaLoc z)
				to: (Vector3 x: deltaLoc x y: -100.0 z: deltaLoc z) radius: selectedRadius)
				ifFalse:[lastSpin := nil. ^ false.].
			spto := pointer selectedPoint copy- deltaLoc.
			spto x: spto x negated
				y: 0
				z: spto z negated.
			]
	ifTrue: [spto := pointer selectedPoint copy.].

	spfrom := selectedPoint copy.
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
	self localTransform: localTransform shallowCopy.
	^ true.

]

{ #category : #accessing }
TWindow >> showCloseButton [
	windowButtons showCloseButton
]

{ #category : #accessing }
TWindow >> showOpenButton [
	windowButtons showOpenButton
]

{ #category : #actions }
TWindow >> snapshotWindow: event [
	| atar |
	contents ifNil:[^nil].
	contents isPortal ifFalse:[^nil].
	atar := event avatar ifNil:[^nil].
	atar signal: #snapshot with: contents postcardLink.
]

{ #category : #stepping }
TWindow >> spin: x [
	spin := x.
	spin ifNotNil:[stepping ifFalse:[self step]].


]

{ #category : #stepping }
TWindow >> step [
	| trans transform |
	spin ifNil:[^stepping := false]. "done stepping"
	trans := self translation.
	self translationX: 0.0 y:0.0 z:0.0.
	transform := self localTransform.
	transform := transform composeWith: spin.
	self localTransform: transform.
	self translation: trans.
	(self future: 50) step.
]

{ #category : #events }
TWindow >> wantsBlueButton [
	^rectFront wantsBlueButton
]

{ #category : #accessing }
TWindow >> windowButtons [
	^windowButtons
]

{ #category : #accessing }
TWindow >> windowButtons: newButtons [
	windowButtons ifNotNil:[self removeChild: windowButtons].
	windowButtons := newButtons.
	windowButtons ifNotNil:[self addChild: windowButtons].

]

{ #category : #accessing }
TWindow >> windowFrame [
	^windowFrame
]

{ #category : #accessing }
TWindow >> windowFrame: aWindowFrame [
	windowFrame := aWindowFrame
]

{ #category : #actions }
TWindow >> zoomWindow: event [

	| delta  cNorm pointer |

" This should limit the distance away from the user you can drag an object. When I have more time..."
	pointer := event makePointer.
	(pointer frame: self pickFrontPlane: selectedPoint normal: 
		(self inverseGlobalOrientation localPointToGlobal: cameraLookUp)) ifTrue:[
			delta := selectedPoint - pointer selectedPoint.
			self translation: (self translation - (self orientation localPointToGlobal: delta)).
			^ true.
		] ifFalse:[
			cameraLookUp := cameraLookUp negated.
			cNorm := (self inverseGlobalOrientation localPointToGlobal: cameraLookUp).
			self translation: (self translation - (selectedPoint * cNorm * -2.0)).
			^ true.
		].
	^ false.
]
