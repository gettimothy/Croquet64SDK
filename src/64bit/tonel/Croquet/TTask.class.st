"
A TTask is an interface between the users generation of an event and the actual interpretation and utilization of that event. A TTask has a relatively short lifetime - typically defined between a #mouseDown/#pointerDown and a #mouseUp/#pointerUp, or a keyboard event. The default TTaskMain manages events in the normal way.
"
Class {
	#name : #TTask,
	#superclass : #Object,
	#category : #'Croquet-Objects'
}

{ #category : #events }
TTask >> doKeyDown: event [
]

{ #category : #events }
TTask >> doKeyScan: event [
]

{ #category : #events }
TTask >> doKeyUp: event [
]

{ #category : #events }
TTask >> doPointerDown: event [
]

{ #category : #events }
TTask >> doPointerEnter: event [
]

{ #category : #events }
TTask >> doPointerLeave: event [
]

{ #category : #events }
TTask >> doPointerMove: event [
]

{ #category : #events }
TTask >> doPointerOver: event [
]

{ #category : #events }
TTask >> doPointerUp: event [
]

{ #category : #controls }
TTask >> forcePick [
" we only want to select items that are actually selectable"
	^ false.
]

{ #category : #controls }
TTask >> noPickWhileDown [

	"perform a pick even when the pointer is down. This allows us to span across objects if we need to drag or draw something."
	^ true.
]
