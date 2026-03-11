"
TPortal3D are a kind of 3D portal. They render a miniature version of a space (or a subset of it). The content of this portal can be manipulated normally.


toSpace - the space we are rendering inside of the TPortal3D
inPortal - used to avoid recursion for now. At some point, we can use this as a recursion counter instead.
scale - scale at which we render the contents of the portal. This can be anything, even a number larger than 1.0. It is initially 0.05.
scaleInverse - the 1.0/scale inverse saved for performance.
transform - the offset position and orientation of the space that we render from. That is, this offset value represents where in the space we render at the center point of the TPortal3D
clipBox - the five sided box that contains the TPortal3D and clips it. I would use six sides, but I need one for the 2D portals. 
boundSphere - the usual suspect
bounsChanged
cube - a subtle cube mapped over the TPortal3D to indicate its presence. 

DAS
"
Class {
	#name : #TPortal3D,
	#superclass : #TFrame,
	#instVars : [
		'postcard',
		'inPortal',
		'scale',
		'transform',
		'clipBox',
		'boundSphere',
		'boundsChanged',
		'cube',
		'blocked'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TPortal3D >> blocked: bool [

	blocked := bool.
]

{ #category : #accessing }
TPortal3D >> boundSphere [

	boundsChanged ifTrue:[
		self initBounds. 
		boundsChanged := false.
		].
	^ boundSphere.
]

{ #category : #accessing }
TPortal3D >> boundingBox [

	^ clipBox.

]

{ #category : #accessing }
TPortal3D >> colorize: col [

"do nothing"
]

{ #category : #render }
TPortal3D >> disableClipPlanes: ogl [

	ogl inPortal2D ifFalse:[
		ogl glDisable: GLClipPlane0.
	].
	ogl glDisable: GLClipPlane1.
	ogl glDisable: GLClipPlane2.
	ogl glDisable: GLClipPlane3.
	ogl glDisable: GLClipPlane4.
	ogl glDisable: GLClipPlane5.

]

{ #category : #render }
TPortal3D >> enableClipPlanes: ogl [
	
"------ enableClipPlanes is used to clip the TSpace inside the 3DPortal to a sub-cube inside the portal. This ensures that objects don't get rendered outside of the portal, which would look bad and be confusing.------"
	| equation |

"------ We need to do it this way, because Squeak does not directly support doubles and gllClipPlane requires an array of same. ------"

	equation := ExternalData fromHandle: (ExternalAddress allocate: 8*4) type:ExternalType double.
	
	equation getHandle doubleAt: 1 put:  1.0.
	equation getHandle doubleAt: 9 put: 0.0.
	equation getHandle doubleAt: 17 put: 0.0.
	equation getHandle doubleAt: 25 put: clipBox max x.
	ogl glClipPlane: GLClipPlane1 with: equation.
	ogl glEnable: GLClipPlane1.

	equation getHandle doubleAt: 1 put: -1.0.
	equation getHandle doubleAt: 9 put: 0.0.
	equation getHandle doubleAt: 17 put: 0.0.
	equation getHandle doubleAt: 25 put: clipBox min x negated.
	ogl glClipPlane: GLClipPlane2 with: equation.
	ogl glEnable: GLClipPlane2.

	equation getHandle doubleAt: 1 put: 0.0.
	equation getHandle doubleAt: 9 put: 0.0.
	equation getHandle doubleAt: 17 put: 1.0.
	equation getHandle doubleAt: 25 put: clipBox max z.
	ogl glClipPlane: GLClipPlane3 with: equation.
	ogl glEnable: GLClipPlane3.

	equation getHandle doubleAt: 1 put: 0.0.
	equation getHandle doubleAt: 9 put: 0.0.
	equation getHandle doubleAt: 17 put: -1.0.
	equation getHandle doubleAt: 25 put: clipBox min z negated.
	ogl glClipPlane: GLClipPlane4 with: equation.
	ogl glEnable: GLClipPlane4.

	equation getHandle doubleAt: 1 put: 0.0.
	equation getHandle doubleAt: 9 put: -1.0.
	equation getHandle doubleAt: 17 put: 0.0.
	equation getHandle doubleAt: 25 put: clipBox min y negated.
	ogl glClipPlane: GLClipPlane5 with: equation.
	ogl glEnable: GLClipPlane5.

	"Use clip plane 0 for the bottom, but only if it's available."
	ogl inPortal2D ifFalse:[
		equation getHandle doubleAt: 1 put: 0.0.
		equation getHandle doubleAt: 9 put: 1.0.
		equation getHandle doubleAt: 17 put: 0.0.
		equation getHandle doubleAt: 25 put: clipBox max y.
		ogl glClipPlane: GLClipPlane0 with: equation.
		ogl glEnable: GLClipPlane0.
	].

	equation free.
]

{ #category : #events }
TPortal3D >> eventMask [

	^ EventKeyboard bitOr:(EventPointerDown bitOr: EventPointerOver).
]

{ #category : #accessing }
TPortal3D >> extent [

	| ext |
	ext := clipBox extent.
	^ ext x@ ext y.

]

{ #category : #accessing }
TPortal3D >> extent: ext [

	| clip clipN |
	clip := ext x/2.0.
	clipN := clip negated.
	self translation:( Vector3 x:0 y:0 z:0 ).
	clipBox := TBox min: (Vector3 x:clipN y:clipN z:clipN) max: (Vector3 x:clip y: clip z: clip).
	cube extent: clipBox extent.
	
]

{ #category : #transform }
TPortal3D >> globalTransformUpdate [

 	cube globalTransform: self globalTransform.

]

{ #category : #render }
TPortal3D >> hasAlpha [

	^ true.
]

{ #category : #initialize }
TPortal3D >> initBounds [

	boundSphere := TBoundSphere localPosition: clipBox center radius: (clipBox diagonal)/2.
	boundSphere frame: self.
	cube initBounds.


]

{ #category : #initialize }
TPortal3D >> initialize [

	| txtr mat |
	super initialize.
	inPortal := false.
	cube := TCube new.
"	self addChild: cube."
	cube solid: false.
	txtr := TTexture
				new initializeWithFileName: 'box.png'
				mipmap: true
				shrinkFit: false.

	mat := TMaterial new.
	mat ambientColor: #(0.5 0.7 0.7 0.1).
	mat diffuseColor: #(0.5 0.7 0.7 0.1).
	mat cullFace: false.
	cube material: mat.
	cube texture: txtr.
	scale := 0.1. "0.05."
	self objectName:'Portal3D'.
	boundsChanged := true.
	transform := Matrix4x4 identity.
	self extent:(Vector3 x:4 y:4 z:4).
	blocked := false.
	^self

]

{ #category : #testing }
TPortal3D >> isNotPortal3D [

	^ false.
]

{ #category : #testing }
TPortal3D >> isPortal [

	^ true.
]

{ #category : #testing }
TPortal3D >> isPortal3D [

	^ true.
]

{ #category : #accessing }
TPortal3D >> material: mat [

"do nothing"
]

{ #category : #accessing }
TPortal3D >> offset [ 


	^(transform orientation localPointToGlobal:transform translation)negated.

]

{ #category : #accessing }
TPortal3D >> offset: os [

	| offset |
	offset := transform orientation orthoNormInverse localPointToGlobal:os negated.
	transform translation: offset.

]

{ #category : #accessing }
TPortal3D >> postcardLink [
	
	^ postcard.

]

{ #category : #accessing }
TPortal3D >> postcardLink: pcl [

	postcard := pcl.
]

{ #category : #render }
TPortal3D >> render: ogl [
| rval ac currentCameraTrans currentCameraPos cpt toSpace currentPointerTrans currentScale copySelection currentPointer saveEventPointer ttrans offset |

	rval := 0.

"Can't recurse into TPortal3D objects because of the limitation in number of clipping planes. Maybe if I figure out a different way to do it later..."
	ogl inPortal3D ifTrue:[^ rval].
	postcard ifNil:[^ 0 ].
	toSpace := postcard resolveViewpoint: ogl.
	toSpace ifNil:[^ 0 ].
	inPortal ifTrue:[^ 0 ].
	ogl inPortal3D: true.
	inPortal := true.
	ogl glPushMatrix. 
	self enableClipPlanes: ogl.
	ac := ogl camera.
"	ip := ac inPortal.
	ac inPortal: true."
	cpt := ac clipPlanesTransform.
	currentCameraTrans := ac globalTransform copy.
	currentCameraPos := ac globalPosition copy.
	currentScale := ac frameScale.
	ttrans := transform copy.
	offset := ttrans translation.
	ttrans translation: offset * scale.
	ac  globalTransform: (self globalTransform *  ttrans orientation * ttrans translationMatrix)orthoNormInverse * ac globalTransform.
	ac globalPositionForce: ac globalPosition/scale.
	ac transformClipPlanes.
	currentPointer := ogl eventPointer.
	currentPointer ifNotNil:[
		copySelection := currentPointer selection copy.
		currentPointerTrans := currentPointer globalTransform copy.
		ogl eventPointer globalTransform: (ac globalTransform composeWith: currentPointer localTransform).
		currentPointer frameScale: scale.
	"	ac downPointer setAutomatic: false."
	].
	

	ac frameScale: scale.
	ogl glScalef: scale with: scale with: scale.
	ogl glMultTransposeMatrixf: transform orientation. 
	ogl glTranslatef: offset x with: offset y with: offset z.
	ogl forcePick ifTrue:[saveEventPointer := ogl eventPointer. ogl eventPointer:nil].
	toSpace renderSubspace: ogl. ">>>>>>>>>>>>RENDER CALL IS HERE!!!!!<<<<<<<<<<"
	ogl forcePick ifTrue:[ogl eventPointer:saveEventPointer].
	ac globalTransform: currentCameraTrans.
	ac globalPositionForce: currentCameraPos.
	ac clipPlanesTransform: cpt.
	self disableClipPlanes: ogl.
	ogl glPopMatrix.

	ogl inPortal3D: false.
	ac frameScale: currentScale.
	inPortal := false.
" XXXXXXXXXXXXXXXX
Need a way to figure out if this is a viewPortal or not. If so do NOT do this 

	ogl camera currentPortal ifNotNil:[
		ogl camera currentPortal enableClipPlane: ogl.]. 
 XXXXXXXXXXXXXXXXX"
	currentPointer ifNotNil:[
		currentPointer globalTransform: currentPointerTrans.
		currentPointer frameScale: currentScale.
		copySelection target ~= currentPointer selection target ifTrue:[
			currentPointer pointerDown ifFalse:[
			(clipBox pointInBox: currentPointer selectedGlobalPoint+offset*scale)ifFalse:[
				"selected point ain't in the box"
				currentPointer selection: copySelection.
			].
			].
			"ac downPointer setAutomatic: true."
		].
	].
"	ac inPortal: ip."
	
	^ rval.
]

{ #category : #render }
TPortal3D >> renderAlpha: ogl [

	cube renderAlpha: ogl.
]

{ #category : #accessing }
TPortal3D >> scale [

	^ scale.
]

{ #category : #accessing }
TPortal3D >> scale: scl [

	scale := scl.

]

{ #category : #enterExit }
TPortal3D >> testEnter: ogl avatar: avatar [

	| pc vwPnt trans otrans ctrans ttrans relativeTrans |
"this can only determine if a portal transition needs to occur. You can't actually do the portal transition here, because we are actually inside of the portal's Island. The actual transition is handled by the CroquetHarness if the newPostcard field of this object is not nil."
	blocked ifTrue:[ ^false ].
	pc := postcard.
	pc ifNil:[ ^false ].
	self = pc ifTrue:[ ^false ].
	vwPnt := pc resolveViewpoint: ogl.	
	vwPnt ifNil:[ ^ false. ].
	avatar portalRay doSelect ifFalse:[ ^ false. ].
	cube test: #cubeTest.
	vwPnt send:[ :toPortal |
		toPortal root ifNil:[^ false]. 
		(avatar portalRay pointerPick: cube boundSphere) ifTrue:[
			ttrans := transform copy.
			ttrans translation: ttrans translation * scale.
			otrans:=(self globalTransform * ttrans orientation * ttrans translationMatrix)orthoNormInverse.
			trans := otrans * avatar globalTransform.
			trans translation: trans translation/scale.
			avatar newTransform: trans.
relativeTrans := ogl camera relativeTransform: avatar.
			ctrans := otrans * ogl camera globalTransform.
			ctrans translation: ctrans translation/scale.
			avatar jumpCameraTrans: ctrans.
			ogl camera globalTransform: ctrans.
			ogl camera  globalPositionForce: ogl camera globalPosition.
avatar newTransform: ogl camera globalTransform * relativeTrans.
			toPortal root send:[:sp| avatar newPostcard: sp postcard.].
			^ true.
		].
	].
	^ false.
]

{ #category : #accessing }
TPortal3D >> transform [

	^ transform.
]

{ #category : #accessing }
TPortal3D >> transform: trans [

	transform := trans.
]
