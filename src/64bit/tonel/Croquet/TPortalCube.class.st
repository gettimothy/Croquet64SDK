Class {
	#name : #TPortalCube,
	#superclass : #TPortal,
	#instVars : [
		'cube',
		'viewPoint'
	],
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TPortalCube >> boundSphere [

	^ cube boundSphere.
]

{ #category : #accessing }
TPortalCube >> boundingBox [

	^ cube boundingBox.

]

{ #category : #accessing }
TPortalCube >> extent [

	^ cube extent.
]

{ #category : #accessing }
TPortalCube >> extent: ext [

	cube extent: ext.
]

{ #category : #initialize }
TPortalCube >> hasAlpha [

	^ cube hasAlpha.
]

{ #category : #initialize }
TPortalCube >> hasOpaque [

	^ cube hasOpaque.
]

{ #category : #initialize }
TPortalCube >> initialize [

	cube := TCube new.
	cube extent:2@2@2.
	super initialize.
	cube material color: #(0.4 0.5 0.7 0.25)asVectorColor.
	cube material specularColor: #(0.9 0.9 0.9 1.0)asVectorColor.
	cube checkAlpha.
	viewPoint := TGroupNoClip new.
	self addChild: viewPoint.
]

{ #category : #accessing }
TPortalCube >> lookAtCamera: cam [

	| delta |
	delta := cam globalTransform translation - self globalTransform translation.
	self cameraDistance: delta squaredLength.
	^ true.

]

{ #category : #initialize }
TPortalCube >> pick: ptr [

	^ false
]

{ #category : #initialize }
TPortalCube >> portalPick:eventPointer [

	^ Float infinity.
]

{ #category : #render }
TPortalCube >> render: ogl depth: depth [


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
TPortalCube >> renderAlpha: ogl [
	
	| saveFW |
	saveFW := ogl forceWire.
	ogl forceWire: false.
	cube renderPrimitive: ogl alpha: true.
	ogl forceWire: saveFW.
]

{ #category : #render }
TPortalCube >> renderPrimitive: ogl alpha: alphaPass [

	| saveFW |
	saveFW := ogl forceWire.
	ogl forceWire: false.
	cube renderPrimitive: ogl alpha: alphaPass.
	ogl forceWire: saveFW.

]

{ #category : #render }
TPortalCube >> resolveViewpoint: ogl [

" This is used when we render via a portal and this TFrame is used as the target viewpoint. See TPostCard for more info"
	^ viewPoint.
]
