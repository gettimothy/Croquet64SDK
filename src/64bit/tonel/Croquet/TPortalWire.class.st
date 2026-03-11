Class {
	#name : #TPortalWire,
	#superclass : #TPortal,
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TPortalWire >> pick: ptr [

	^ false
]

{ #category : #initialize }
TPortalWire >> portalPick:eventPointer [

	^ Float infinity.
]

{ #category : #render }
TPortalWire >> render: ogl depth: depth [


	| rval mx lTrans |
	lTrans := localTransform.
	ogl forceWire: ogl forceWire not.
	mx := ogl maxPortalDepth.
	ogl maxPortalDepth: 1.
	rval := super render: ogl depth: depth .
	ogl forceWire: ogl forceWire not.
	ogl maxPortalDepth: mx.
	localTransform := lTrans.
	^ rval.
]

{ #category : #render }
TPortalWire >> renderAlpha: ogl [
	
	| saveFW |
	saveFW := ogl forceWire.
	ogl forceWire: false.
	super renderPrimitive: ogl alpha: true.
	ogl forceWire: saveFW.
]

{ #category : #render }
TPortalWire >> renderPrimitive: ogl alpha: alphaPass [

	| saveFW |
	saveFW := ogl forceWire.
	ogl forceWire: false.
	super renderPrimitive: ogl alpha: alphaPass.
	ogl forceWire: saveFW.

]
