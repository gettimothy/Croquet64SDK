Class {
	#name : #TDragger,
	#superclass : #TSpinner,
	#instVars : [
		'test2'
	],
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TDragger >> initMaterial [
]

{ #category : #events }
TDragger >> pointerEnter: event [
]

{ #category : #events }
TDragger >> pointerLeave: event [
]

{ #category : #events }
TDragger >> pointerMove: event [

	event shiftPressed ifTrue:[^ self doSpin:event.].
	self doDrag: event.


]

{ #category : #events }
TDragger >> pointerOver: event [
]
