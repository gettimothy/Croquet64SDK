"
TPointer is simply a TRay where the  instance methods are redefined to convert to TFarRefs or TObjectIDs. It is used as the main user pointer when selecting an object in a scene. TPointer is not intended to be a part of an Island.

DAS
"
Class {
	#name : #TPointer,
	#superclass : #TRay,
	#instVars : [
		'focusSelected',
		'pointerDown',
		'isOverlay'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TPointer >> currentSelection [ 

	focusSelected ifNil:[^selection].
	^focusSelected = selection frame ifTrue:[selection] ifFalse:[lastSelection].
]

{ #category : #picking }
TPointer >> focusSelected [

	^focusSelected.

]

{ #category : #picking }
TPointer >> focusSelected: frame [

	focusSelected := frame.

]

{ #category : #initialize }
TPointer >> initialize [
	super initialize.
	pointerDown := false.
	isOverlay := false.
]

{ #category : #accessing }
TPointer >> isOverlay [

	^ isOverlay.
]

{ #category : #accessing }
TPointer >> isOverlay: bool [

	isOverlay := bool.
]

{ #category : #initialize }
TPointer >> newSelection [
	"Answer a new selection holder"
	^TXSelection new
]

{ #category : #accessing }
TPointer >> pick: bnds [

	focusSelected ifNil:[ ^ super pick: bnds].
	bnds ifNil:[^ false ].
	bnds frame objectOwner = focusSelected ifTrue:[
		^super pick: bnds.].
	^ false.

]

{ #category : #accessing }
TPointer >> pointerDown [

	^pointerDown.
]

{ #category : #accessing }
TPointer >> pointerDown: pd [

	pointerDown := pd.
]

{ #category : #picking }
TPointer >> pointerPick: bnds [
	| position frame gpAt dp d |

	bnds ifNil:[^ false.].

	focusSelected ifNil:[^ super pointerPick: bnds].

	focusSelected = bnds frame objectOwner asFarRef ifTrue:[
		position := bnds globalPosition - self globalPosition.
		self selectedRayTransform: self localTransform.
		self selectedDistance > ((position length - bnds radius) * frameScale) 		ifTrue:[
				gpAt := self globalTransform column3.
				dp := position - ((gpAt dot: position)*gpAt).
				d := dp dot: dp.
				d < bnds radiusSquared ifFalse:[ ^ false ].
				self sphereDistSquared: d.
				frame := bnds frame.
				self currentFrame: frame.
				(frame pick: self) ifTrue:[
					self selectedPoint ifNil:[self selectedPoint: Vector3 new.].
					self selectedGlobalPoint: 
						(frame globalTransform localPointToGlobal:self selectedPoint).
					self selectedFrame: frame.
					self selectedParent: frame parent.
					self selectedFramePosition:  self framePosition.
					self selectedTarget: frame objectOwner.
					self selectedEventMask: frame objectOwner getAllEventsHandled.
					self selectedScale: frameScale.
	"				self selectedCameraTransform: self parent globalTransform."
					^ true.
				].
			].
		].
	^ false.
]

{ #category : #picking }
TPointer >> resetSelected: event [
	| lastSel sel eventHandled lastEventHandled lastTarget target |

	sel := selection frameID.
	target := selection target.
	selection target: nil.
	eventHandled := selection eventMask.
	lastSel := lastSelection frameID.
	lastTarget := lastSelection target.
	lastSelection target: nil.
	lastEventHandled := lastSelection eventMask.
	pointerDown ifFalse:[
"This is a bit trick when we take tasks into account. I need to add a task model to this without interfering with the logic. To be continued..."
	lastSel ~= sel ifTrue:[
" ------ pointer has left the lastSel "
		lastSel ifNotNil:[
			(lastEventHandled anyMask:EventPointerOver) ifTrue:[
				event selection: selection.
				lastTarget future doPointerLeave: event.
			].
		].
" ------ pointer has entered the sel "
		sel ifNotNil:[
			(eventHandled anyMask:EventPointerOver) ifTrue:[
				event selection: selection.
				target future doPointerEnter: event.
			].
		].
	] ifFalse: [
" ------ pointer is still inside the same target "
		sel ifNotNil:[
			(eventHandled anyMask:EventPointerOver) ifTrue: [
				event selection: selection.
				target future doPointerOver: event.
			].
		].
	].
	].
	selection target: target.
	lastSelection target: lastTarget.
pointerDown ifFalse:[
	lastSelection := selection.
	selection := self newSelection.
].
	selection distance: Float infinity.
	self maxDistance: Float infinity.

]

{ #category : #picking }
TPointer >> resetSelected: event task: task [
	| lastSel sel lastTarget target |

	sel := selection frameID.
	target := selection target.
	selection target: nil.
	lastSel := lastSelection frameID.
	lastTarget := lastSelection target.
	lastSelection target: nil.
	pointerDown ifFalse:[
	lastSel ~= sel ifTrue:[
" ------ pointer has left the lastSel "
		lastSel ifNotNil:[
			event selection: selection.
			task doPointerLeave: event.
		].
" ------ pointer has entered the sel "
		sel ifNotNil:[
			event selection: selection.
			task doPointerEnter: event.
		].
	] ifFalse: [
" ------ pointer is still inside the same target "
		sel ifNotNil:[
			event selection: selection.
			task doPointerOver: event.
		].
	].
	].
	selection target: target.
	lastSelection target: lastTarget.
pointerDown ifFalse:[
	lastSelection := selection.
	selection := self newSelection.
].
	selection distance: Float infinity.
	self maxDistance: Float infinity.

]

{ #category : #accessing }
TPointer >> selectedFrame: sf [

	selection frameID: sf objectID.
]

{ #category : #accessing }
TPointer >> selectedFrameID [

	selection frameID
]

{ #category : #accessing }
TPointer >> selectedParent: sp [

	selection parent: sp objectID.
]

{ #category : #accessing }
TPointer >> selectedPortal: sp point: pos [

	sp ifNil:[selection portal: nil. selection portalPoint:nil. ^ self].
	selection portal ifNil:[selection portal: sp objectID. selection portalPoint: pos.].
]

{ #category : #accessing }
TPointer >> selectedTarget: st [

	selection target: st asFarRef.
]
