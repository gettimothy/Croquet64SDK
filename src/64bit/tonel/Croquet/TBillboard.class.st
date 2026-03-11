"
An object that constantly faces the camera when rendering.
"
Class {
	#name : #TBillboard,
	#superclass : #TGroup,
	#category : #'Croquet-Objects'
}

{ #category : #render }
TBillboard >> renderFrame: ogl [ 

	self lookAt: ogl camera up: nil.
	^super renderFrame: ogl.

]
