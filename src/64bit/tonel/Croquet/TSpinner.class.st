Class {
	#name : #TSpinner,
	#superclass : #TGroup,
	#instVars : [
		'contents',
		'spin',
		'lastSpin',
		'matNorm',
		'matOver',
		'matDown',
		'selectedPoint',
		'selectedFrame',
		'tinyCube',
		'stepping',
		'cameraNorm',
		'selectedRadiusSquared'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TSpinner >> contents [

	^ contents.
]

{ #category : #accessing }
TSpinner >> contents: cnt [

	contents ifNotNil:[
		self removeChild: contents.].
	contents := cnt.
	matNorm ifNotNil:[ contents material: matNorm. ].
	self addChild: contents.
]

{ #category : #actions }
TSpinner >> doDrag: event [

	| pointer delta |
	pointer := event makePointer.
	(pointer frame: self pickPlane: selectedPoint normal: cameraNorm) ifTrue:[
		delta := selectedPoint - pointer selectedPoint.
		self translation: (self translation - (self orientation localPointToGlobal: delta)).
	]. 

]

{ #category : #actions }
TSpinner >> doSpin: event [

	| pointer |
	pointer := event makePointer.
	pointer frame: self pickSphere: Vector3 new radiusSquared: selectedRadiusSquared.
	pointer selectedPoint ifNotNil:[
		lastSpin := (self rotFromBallPoints: selectedPoint to: pointer selectedPoint) asMatrix4x4.
	].
	lastSpin ifNotNil:[self orientation: (self localTransform composeWith: lastSpin).].


]

{ #category : #events }
TSpinner >> eventMask [

	^ EventPointerOver bitOr: EventPointerDown.
]

{ #category : #initialize }
TSpinner >> initMaterial [

	| |
	matNorm := TMaterial new.
	matNorm ambientColor: #(0.5 0.7 0.7 0.5).
	matNorm diffuseColor: #(0.5 0.7 0.7 0.5).

	matOver := TMaterial new.
	matOver ambientColor: #(0.2 0.5 1.0 0.8).
	matOver diffuseColor: #(0.2 0.5 1.0 0.8).

	matDown := TMaterial new.
	matDown ambientColor: #(0.2 1.0 0.5 1.0).
	matDown diffuseColor: #(0.2 1.0 0.5 1.0).


]

{ #category : #initialize }
TSpinner >> initialize [
	| matTiny |

	super initialize.
	spin := 0.
	stepping := false.
	self initMaterial.

	matTiny := TMaterial new.
	matTiny ambientColor: #(1.0 1.0 0.2 1.0) .
	matTiny diffuseColor: #(1.0 1.0 0.2 1.0).

	tinyCube := TCube new.
	tinyCube extentX: 0.05 y: 0.05 z: 0.05.
	tinyCube visible: false.
	tinyCube material: matTiny.
	self addChild: tinyCube.
	^self

]

{ #category : #accessing }
TSpinner >> matDown [
	
	^ matDown.
]

{ #category : #accessing }
TSpinner >> matDown: md [
	
	matDown:= md.
]

{ #category : #accessing }
TSpinner >> matNil [

	matOver := nil.
	matDown := nil.
	matNorm := nil.
]

{ #category : #accessing }
TSpinner >> matNorm [
	
	^ matNorm.
]

{ #category : #accessing }
TSpinner >> matNorm: mn [
	
	matNorm := mn.
]

{ #category : #accessing }
TSpinner >> matOver [
	
	^ matOver.
]

{ #category : #accessing }
TSpinner >> matOver: mo [
	
	matOver:= mo.
]

{ #category : #events }
TSpinner >> pointerDown: event [

	selectedPoint := event selection point.
	tinyCube translation: selectedPoint.
	tinyCube visible: true.

	matDown ifNotNil:[
		contents material: matDown.
		].
	cameraNorm := self inverseGlobalOrientation localPointToGlobal: 
		event selection cameraTransform lookAt negated.
	selectedRadiusSquared := selectedPoint dot: selectedPoint.
	self spin: nil.

]

{ #category : #events }
TSpinner >> pointerEnter: event [

	matOver ifNotNil:[
		contents material: matOver.].
]

{ #category : #events }
TSpinner >> pointerLeave: event [
	matNorm ifNotNil:[
		contents material: matNorm.].
]

{ #category : #events }
TSpinner >> pointerMove: event [

	event shiftPressed ifTrue:[^ self doDrag:event.].
	self doSpin: event.


]

{ #category : #events }
TSpinner >> pointerOver: event [

]

{ #category : #events }
TSpinner >> pointerUp: event [

	matNorm ifNotNil:[contents material: matNorm.].
	tinyCube visible: false.
	lastSpin ifNotNil:[
		(lastSpin squaredErrorDistanceTo: Matrix4x4 identity)<0.001 ifTrue:[lastSpin := nil].
	].
	self spin: lastSpin.
	lastSpin :=  nil.
]

{ #category : #accessing }
TSpinner >> spin [
	^spin
]

{ #category : #accessing }
TSpinner >> spin: aNumber [
	spin := aNumber.
	stepping ifFalse:[
		stepping := true.
		self step.
	].
]

{ #category : #stepping }
TSpinner >> step [
	| trans transform |
	spin ifNil:["stop stepping"
		stepping := false.
		^self].
	trans := self translation.
	self translationX: 0.0 y:0.0 z:0.0.
	transform := self localTransform.
	transform := transform composeWith: spin.
	100 atRandom = 1 ifTrue:[transform normalize]. "renormalize once in a while"
	self localTransform: transform.
	self translation: trans.
	(self future: 50) step.
]
