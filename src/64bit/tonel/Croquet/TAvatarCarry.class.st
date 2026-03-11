"
This class simply turns off the transparency flag for the object that the avatar is carrying.
"
Class {
	#name : #TAvatarCarry,
	#superclass : #TGroup,
	#instVars : [
		'originalTransparency',
		'eventPointer'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TAvatarCarry >> eventPointer: ep [

	eventPointer := ep.
]

{ #category : #render }
TAvatarCarry >> renderFrame: ogl [

	| trans rval |
	ogl eventPointer: eventPointer.
	trans := ogl transparency.
	ogl transparency: 1.0.
	rval := super renderFrame: ogl.
	ogl transparency: trans.
	^ rval.
]
