"
TDragCube is just a simple cube that the user can drag around on the screen parallel to the selected side.
"
Class {
	#name : #TDragCube,
	#superclass : #TCube,
	#instVars : [
		'norm',
		'selectedPoint',
		'baseColor'
	],
	#category : #'Croquet-Demo'
}

{ #category : #events }
TDragCube >> eventMask [

	^ EventPointerOver bitOr: EventPointerDown.
]

{ #category : #events }
TDragCube >> pointerDown: event [

	selectedPoint := event selection point.
	norm := event selection normal.
	self hilite: TButton downColor.
]

{ #category : #events }
TDragCube >> pointerEnter: event [

	self hilite: TButton overColor.
]

{ #category : #events }
TDragCube >> pointerLeave: event [

	self unhilite.
]

{ #category : #events }
TDragCube >> pointerMove: event [

	| delta  pointer |
	pointer := event makePointer.
	(pointer frame: self pickPlane: selectedPoint normal: norm) ifTrue:[
		delta := selectedPoint - pointer selectedPoint.
		self translation: self translation - delta.
	].

]

{ #category : #events }
TDragCube >> pointerUp: event [

	self unhilite.
]

{ #category : #accessing }
TDragCube >> setColor: bc [

	| mat |

	mat := TMaterial new.
	mat color: bc.
	self material: mat.
	baseColor := bc.

]
