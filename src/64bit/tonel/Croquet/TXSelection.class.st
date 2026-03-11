"
TXSelection acts a selection data holder for TXRay. See description of TSelection.

Same as TSelection except we ensure that we never have access to an object that is inside of an Island. TXSelection (eXternal Selection) either has a copy or a has a reference ID to the original object.
"
Class {
	#name : #TXSelection,
	#superclass : #Object,
	#instVars : [
		'target',
		'frameID',
		'frame',
		'framePosition',
		'portal',
		'portalPoint',
		'parent',
		'distance',
		'distanceSquared',
		'index',
		'normal',
		'point',
		'globalPoint',
		'triangle',
		'cameraTransform',
		'rayTransform',
		'events',
		'scale'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TXSelection >> cameraTransform [

	^ cameraTransform copy
]

{ #category : #accessing }
TXSelection >> cameraTransform: ct [

	cameraTransform := ct copy.
]

{ #category : #accessing }
TXSelection >> distance [

	^ distance copy
]

{ #category : #accessing }
TXSelection >> distance: dist [

	distance := dist copy.
	distanceSquared := distance*distance.
]

{ #category : #accessing }
TXSelection >> distanceSquared [

	^ distanceSquared copy
]

{ #category : #accessing }
TXSelection >> distanceSquared: distSq [

	distanceSquared := distSq copy.
	distance := distanceSquared sqrt.
]

{ #category : #accessing }
TXSelection >> eventMask [

	^ (events ifNil:[0]) copy
]

{ #category : #accessing }
TXSelection >> eventMask: ev [

	events := ev copy.
]

{ #category : #accessing }
TXSelection >> frame [

	^frame
]

{ #category : #accessing }
TXSelection >> frame: aFrame [

	frame := aFrame
]

{ #category : #accessing }
TXSelection >> frameID [

	^frameID copy
]

{ #category : #accessing }
TXSelection >> frameID: aFrameID [

	frameID := aFrameID copy
]

{ #category : #accessing }
TXSelection >> framePosition [

	^framePosition copy
]

{ #category : #accessing }
TXSelection >> framePosition: aPoint [

	framePosition := aPoint copy
]

{ #category : #accessing }
TXSelection >> globalPoint [

	^ globalPoint.
]

{ #category : #accessing }
TXSelection >> globalPoint: aVector [

	globalPoint := aVector
]

{ #category : #accessing }
TXSelection >> index [

	^index copy
]

{ #category : #accessing }
TXSelection >> index: aNumber [

	index := aNumber copy
]

{ #category : #accessing }
TXSelection >> normal [

	^normal copy
]

{ #category : #accessing }
TXSelection >> normal: aVector [

	normal := aVector copy
]

{ #category : #accessing }
TXSelection >> parent [

	^parent copy
]

{ #category : #accessing }
TXSelection >> parent: aFrame [

	parent := aFrame copy
]

{ #category : #accessing }
TXSelection >> point [

	^point copy
]

{ #category : #accessing }
TXSelection >> point: aVector [

	point := aVector copy
]

{ #category : #accessing }
TXSelection >> portal [

	^ portal copy
]

{ #category : #accessing }
TXSelection >> portal: prtl [

	portal := prtl copy
]

{ #category : #accessing }
TXSelection >> portalPoint [

	^ portalPoint copy
]

{ #category : #accessing }
TXSelection >> portalPoint: prtlPnt [

	portalPoint := prtlPnt copy
]

{ #category : #printing }
TXSelection >> printOn: aStream [
	| ivNames |
	aStream nextPutAll: self class name; nextPut: $(.
	ivNames := self class allInstVarNames.
	1 to: ivNames size do:[:i|
		aStream crtab; nextPutAll: (ivNames at: i); nextPutAll:': '.
		aStream print: (self instVarAt: i).
	].
	aStream cr; nextPut: $).

]

{ #category : #accessing }
TXSelection >> rayTransform [

	^rayTransform copy.
]

{ #category : #accessing }
TXSelection >> rayTransform: rt [

	rayTransform := rt copy.
]

{ #category : #accessing }
TXSelection >> scale [

	^ scale.
]

{ #category : #accessing }
TXSelection >> scale: scl [

	scale := scl.
]

{ #category : #accessing }
TXSelection >> target [

	^ target copy
]

{ #category : #accessing }
TXSelection >> target: aTarget [

	target := aTarget copy
]

{ #category : #accessing }
TXSelection >> triangle [

	^triangle copy
]

{ #category : #accessing }
TXSelection >> triangle: anArray [

	triangle := anArray copy
]
