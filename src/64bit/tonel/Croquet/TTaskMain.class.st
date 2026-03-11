"
TTaskMain is the default TTask for managing events. Basically, all it does is forwards the events to the target object.
"
Class {
	#name : #TTaskMain,
	#superclass : #TTask,
	#instVars : [
		'harness'
	],
	#category : #'Croquet-Objects'
}

{ #category : #events }
TTaskMain >> doKeyDown: event [

	| target |
	(event selection eventMask anyMask: TFrame eventKeyboard) ifTrue:[
		target := event selection target.
		target ifNotNil:[
			event selection target: nil.
			target futureDo: #doKeyDown: at:0 args:{event}.
			event selection target: target.
			^ true.
		].
	].
	^ false.
]

{ #category : #events }
TTaskMain >> doKeyStroke: event [

	| target |
	(event selection eventMask anyMask: TFrame eventKeyboard) ifTrue:[
		target := event selection target.
		target ifNotNil:[
			event selection target: nil.
			target futureDo: #doKeyStroke: at:0 args:{event}.
			event selection target: target.
			^ true.
		].
	].
	^ false.
]

{ #category : #events }
TTaskMain >> doKeyUp: event [

	| target |
	(event selection eventMask anyMask: TFrame eventKeyboard) ifTrue:[
		target := event selection target.
		target ifNotNil:[
			event selection target: nil.
			target futureDo: #doKeyUp: at:0 args:{event}.
			event selection target: target.
			^ true.
		].
	].
	^ false.
]

{ #category : #events }
TTaskMain >> doPointerDown: event [

	| target oTarget |

	oTarget := target := event selection target.
	target ifNil:[
		target := harness avatar replica.
		event selection eventMask: (TFrame eventPointerDown bitOr: TFrame eventBlockRecurse).
	].
 
	(event selection eventMask anyMask: TFrame eventPointerDown) ifTrue:[
		event selection target: nil.
		target futureDo: #doPointerDown: at:0 args:{event}.
	].
	event selection target: oTarget.

]

{ #category : #events }
TTaskMain >> doPointerEnter: event [

	| target |
	(event selection eventMask anyMask: TFrame eventPointerOver) ifTrue:[
		target := event selection target.
		target ifNotNil:[
			event selection target: nil.
			target futureDo: #doPointerEnter: at:0 args:{event}.
			event selection target: target.
			^ true.
		].
	].
	^ false.
]

{ #category : #events }
TTaskMain >> doPointerLeave: event [

	| target |
	(event selection eventMask anyMask: TFrame eventPointerOver) ifTrue:[
		target := event selection target.
		target ifNotNil:[
			event selection target: nil.
			target futureDo: #doPointerLeave: at:0 args:{event}.
			event selection target: target.
			^ true.
		].
	].
	^ false.
]

{ #category : #events }
TTaskMain >> doPointerMove: event [

	| target |
	(event selection eventMask anyMask: TFrame eventPointerDown) ifTrue:[
		target := event selection target.
		target ifNotNil:[
			event selection target: nil.
			target futureDo: #doPointerMove: at:0 args:{event}.
			event selection target: target.
			^ true.
		].
	].
	^ false.
]

{ #category : #events }
TTaskMain >> doPointerOver: event [

	| target |
	(event selection eventMask anyMask: TFrame eventPointerOver) ifTrue:[
		target := event selection target.
		target ifNotNil:[
			event selection target: nil.
			target futureDo: #doPointerOver: at:0 args:{event}.
			event selection target: target.
			^ true.
		].
	].
	^ false.
]

{ #category : #events }
TTaskMain >> doPointerUp: event [

	| target oTarget |

	oTarget := target := event selection target.
	target ifNil:[
		target := harness avatar replica.
		event selection eventMask: (TFrame eventPointerDown bitOr: TFrame eventBlockRecurse).
	].

	(event selection eventMask anyMask: TFrame eventPointerDown) ifTrue:[
		event selection target: nil.
		target futureDo: #doPointerUp: at:0 args:{event}.
	].
	event selection target: oTarget.

]

{ #category : #controls }
TTaskMain >> forcePick [
" we only want to select items that are actually selectable"
	^ false.
]

{ #category : #accessing }
TTaskMain >> harness: hrns [

	harness := hrns.
]
