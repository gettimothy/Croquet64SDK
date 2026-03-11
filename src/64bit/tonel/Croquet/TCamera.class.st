"
The TCamera is used to generate an image of the scene from a particular location in a TSpace. It does the majority of setting up OpenGL to render. 

The z value of the camera matrix actually points away from the direction of view. This seems to be a standard approach for OpenGL. 

instance variables:

bounds
bounds is the area that is rendered into. You can set this (#bounds:) to have an explicit hard value. This is a 2D bounds.

viewAngle
This is the view angle of the camera measured top to bottom. The default is 45 degrees, which means that the angle of the top and bottom edges of the rendered image are 45 degrees apart.

* zNear, zFar
The near and far clipping planes in the graphics engine. 

zScreen
This is the z distance from the camera that the virtual screen would be. That is, when you have an x,y location on the real screen, you can add the zScreen value (x,y,zScreen) and normalize which gives you an accurate pointing vector in 3D space.

length (deprecated)
Computed by initClipPlanes and used to render the test camera.

clipPlanes, clipPlanesTransform
clipPlanes are the four frustum clip planes defined in the cameras local orientation.
clipPlanesTransform are the four clipPlanes in the cameras global orientation frame. This is what is used to determine if objects are visible inside of the view frustum.

viewClip (deprecated)
This is used to test the visibility culling of the camera. It makes the clipping planes visible. This is obsolete, but it may be useful again if we ever start playing with the object clipping code again. 

portalClip
This is an additional clip plane defined by a portal. Objects on the near side of the portal need to be clipped away as well. This is a 4x4 transform.

portalPlane
This is a 3D vector calculated from the portalClip.

inPortal
A flag indicating whether we are rendering a portals contents from this camera or not. This is used to supress certain tests (such as finding floors), and to determine that the avatar should or should not be rendered.

currentSpace
The space we are currently inside of and rendering from. 

texture (deprecated)
Simply a texture that gets added to the default rendered camera. Not used anymore unless you really need to see the default camera. 

killFrame
A flag to indicate that the current rendered image is junk and should not be rendered. This suppresses a swapBuffers call.

cornerVector
This is a normalized vector pointing to the top right corner of the screen in 3-space. That is, width/2,height/2,zScreen. The cornerVector value is used as an easy way to find a corner of the screen in 3-space. It is computed from the bounds width, height, and zScreen values as follows:
	cornerVector := ((bounds width/2.0)@(bounds height/2.0)@(zScreen negated)) normalized.

DAS






 
"
Class {
	#name : #TCamera,
	#superclass : #TGroup,
	#instVars : [
		'bounds',
		'viewAngle',
		'zNear',
		'zFar',
		'zScreen',
		'length',
		'clipPlanes',
		'clipPlanesTransform',
		'viewClip',
		'portalClip',
		'portalPlane',
		'currentPortal',
		'currentSpace',
		'texture',
		'killFrame',
		'frameScale',
		'frameScaleSquared',
		'frameScaleInverse',
		'subCornerVector',
		'cornerVector'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TCamera >> aspect [

	^(self bounds width/ self bounds height) asFloat.


]

{ #category : #accessing }
TCamera >> avatar [

	^ nil.
]

{ #category : #accessing }
TCamera >> bounds [

	^ bounds.

]

{ #category : #accessing }
TCamera >> bounds:bnds [

	| radians |

	bounds := bnds.
	radians := (viewAngle/2.0)*(Float pi/180.0).
	zScreen := (bounds height/2.0) / (radians tan).
	cornerVector := ((bounds width/2.0)@(bounds height/2.0)@(zScreen negated)) normalized.
	self reinitialize.
]

{ #category : #accessing }
TCamera >> clipPlanes [

	^ clipPlanes.
]

{ #category : #accessing }
TCamera >> clipPlanes: cp [
	
	cp ifNotNil:[
		clipPlanes := cp.].
]

{ #category : #transform }
TCamera >> clipPlanesTransform [

	^ clipPlanesTransform.
]

{ #category : #transform }
TCamera >> clipPlanesTransform: cpt [

	clipPlanesTransform := cpt.
]

{ #category : #accessing }
TCamera >> cornerVector [
"The corner vector is a normalized vector pointing from the camera position to the top-left corner of the view bounds. This is useful for aligning buttons in the viewPortal."
	^ cornerVector.
]

{ #category : #accessing }
TCamera >> currentPortal [

	^ currentPortal.
]

{ #category : #accessing }
TCamera >> currentPortal: cp [

	currentPortal := cp.
]

{ #category : #accessing }
TCamera >> currentSpace [

	^currentSpace.
]

{ #category : #accessing }
TCamera >> currentSpace: cs [

	currentSpace := cs.
]

{ #category : #accessing }
TCamera >> debugOverlay [

	^ nil.
]

{ #category : #transform }
TCamera >> doScale: scale [

	frameChildren ifNotNil:[
		frameChildren do:[ :fc | fc scale: scale.]].

]

{ #category : #accessing }
TCamera >> exportOn: exporter [
	self error:'Cannot export cameras'
]

{ #category : #accessing }
TCamera >> frameScale [

	^ frameScale.
]

{ #category : #accessing }
TCamera >> frameScale: fs [

	frameScale := fs.
	frameScaleSquared := fs*fs.
	frameScaleInverse := 1.0/fs.
]

{ #category : #accessing }
TCamera >> frameScaleInverse [

	^ frameScaleInverse.
]

{ #category : #accessing }
TCamera >> frameScaleSquared [

	^ frameScaleSquared.
]

{ #category : #initialize }
TCamera >> frustumChanged [
]

{ #category : #transform }
TCamera >> globalPositionForce: gpf [

	globalTransform translation:gpf.
	frameChanged := false.

]

{ #category : #accessing }
TCamera >> hasAlpha [

	^ viewClip.

]

{ #category : #initialize }
TCamera >> initClipPlanes [

	| aspect |
	aspect := self aspect. 
	length := 1.0/(((viewAngle/2.0)*(Float pi/180.0))tan). 

	clipPlanes := Vector3Array ofSize: 4.
	
	clipPlanes at: 1 put: (Vector3 x: 0.0 y: length  z: 1)normalize negated.
	clipPlanes at: 2 put: (Vector3 x: 0.0 y: length negated z: 1)normalize negated.
	clipPlanes at: 3 put: (Vector3 x: length y:0.0 z: aspect)normalize negated.
	clipPlanes at: 4 put: (Vector3 x: length negated y:0.0 z: aspect)normalize negated.
]

{ #category : #initialize }
TCamera >> initFrustum: ogl [

	ogl initFrustum: viewAngle bounds: bounds zNear: zNear zFar: zFar.
	self frustumChanged.

]

{ #category : #initialize }
TCamera >> initialize [

	super initialize.
	viewAngle := 45.0.
	zNear := 0.5.
	zScreen := 0.5. "give it any value - initFrustum gives it a real value"
	zFar := 1500.0.
	localTransform := Matrix4x4 identity.
	viewClip := true.
	currentPortal := nil.
	killFrame := false.
	self visible: false.
	portalClip := nil.
	self frameScale: 1.0.

]

{ #category : #testing }
TCamera >> isCamera [

	^ true.
]

{ #category : #toys }
TCamera >> jump [

	self translation: self translation + (Vector3 x: 0 y: 20 z: 0).
]

{ #category : #accessing }
TCamera >> killFrame [

	^ killFrame.
]

{ #category : #accessing }
TCamera >> killFrame: bool [
"Flag to let the system know not to reveal this frame, either because it is dirty or incomplete. Supresses the swapBuffer call."
	killFrame := bool.
]

{ #category : #transform }
TCamera >> localTransform: lt [
	localTransform := lt.
	self globalTransform: lt.
]

{ #category : #accessing }
TCamera >> pitch [

	^self pitchYawRoll x
]

{ #category : #accessing }
TCamera >> pointer [

	^ nil.
]

{ #category : #accessing }
TCamera >> pointer: pntr [

	^ nil.
]

{ #category : #transform }
TCamera >> pointerXY: pXY [

	| bCenter at up side cpointer |
" x and y are negated on purpose. Why? Because the z value should actually be negated as it is referring to a position in front of the camera (in the negative z direction) but anyone trying to do the math for TPointer will probably want to use a positive direction vector. OK? Get it? Essentially the math is wrong, but it is consistent. "
	bCenter := self bounds center.
	at := (Vector3
				x: bCenter x - pXY x
				y: pXY y - bCenter y
				z: zScreen ) normalized.
	up := Vector3 x: 0.0 y:1.0 z:0.0.
	side := (up cross: at) normalized.
	up := (at cross: side) normalized.

	cpointer := Matrix4x4 identity.
	cpointer at: 1 at: 1 put: side x.
	cpointer at: 1 at: 2 put: side y.
	cpointer at: 1 at: 3 put: side z.
	cpointer at: 2 at: 1 put: up x.
	cpointer at: 2 at: 2 put: up y.
	cpointer at: 2 at: 3 put: up z.
	cpointer at: 3 at: 1 put: at x.
	cpointer at: 3 at: 2 put: at y.
	cpointer at: 3 at: 3 put: at z.
	^ cpointer transposed.

]

{ #category : #accessing }
TCamera >> portalClip [

	^ portalClip.
]

{ #category : #accessing }
TCamera >> portalClip: pc [

"This is an additional clip plane defined by a portal. Objects on the near side of the portal need to be clipped away as well. This is a 4x4 transform."

	portalClip := pc.
	portalClip ifNotNil:[
		portalPlane := (Vector3 x: portalClip a13  y:portalClip a23  z: portalClip a33) negated.].

]

{ #category : #render }
TCamera >> postRender [
]

{ #category : #render }
TCamera >> preRender [
]

{ #category : #transform }
TCamera >> projectPoint: aVector3 [
	"Project the given point into normalized device coordinates (-1, +1)"
	^self projectionMatrix localPointToGlobal:
		(self localTransform orthoNormInverse localPointToGlobal: aVector3)
]

{ #category : #transform }
TCamera >> projectionMatrix [
	"Answer the projection matrix for the receiver"
	| m sine cotangent deltaZ radians aspect |
	aspect := bounds width asFloat / bounds height.
	m := Matrix4x4 identity.
	radians := (viewAngle / 2.0)*(Float pi / 180.0).
	sine := radians sin.
	deltaZ := zFar - zNear.
	cotangent := radians cos / sine.
	m a11: cotangent / aspect.
	m a22: cotangent.
	m a33: ((zFar + zNear) negated) / deltaZ.
	m a34: -2 * zNear * zFar / deltaZ.
	m a43: -1.
	m a44: 0.
	^m
]

{ #category : #initialize }
TCamera >> reinitialize [

	viewClip := true.
	self initClipPlanes.
	currentPortal := nil.
	killFrame := false.
	portalClip := nil.

]

{ #category : #render }
TCamera >> render: ogl [
	| vert origin scale sLength sAspect |

"This is deprecated code for sure, as there is no longer any way for a camera to render itself, but you never know if you will need to be able to visualize the viewport of a camera and this does just that."

	ogl glDisable: GLCullFace.
	origin := Vector3 new.
	vert := Vector3 new.

	scale := 1.

	sLength := scale * length negated.
	sAspect := scale * self aspect.

	ogl glBegin: GLTriangles.

	ogl glNormal3fv: ((clipPlanes at:1) negated).
	ogl glVertex3fv: origin.
	vert x: sAspect y: scale z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect negated y:  scale z: sLength.
	ogl glVertex3fv: vert.

	ogl glNormal3fv: ((clipPlanes at:2) negated).
	ogl glVertex3fv: origin.
	vert x: sAspect negated y:  scale negated z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect y: scale negated z: sLength.
	ogl glVertex3fv: vert.

	ogl glNormal3fv: ((clipPlanes at:3) negated).
	ogl glVertex3fv: origin.
	vert x: sAspect y: scale negated z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect y:  scale z: sLength.
	ogl glVertex3fv: vert.

	ogl glNormal3fv: ((clipPlanes at:4) negated).
	ogl glVertex3fv: origin.
	vert x: sAspect negated y:  scale z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect negated y: scale negated z: sLength.
	ogl glVertex3fv: vert.
	ogl glEnd.

	ogl setCull.
	texture ifNotNil:[
		texture enable: ogl.
		ogl glBegin: GLQuads;
				glNormal3f: 0.0 with: 0.0 with: -1.0;
				glTexCoord2f:0.0 with: 0.0;	
				glVertex3f: sAspect negated with: scale with: sLength;
				glTexCoord2f:1.0 with:0.0;	
				glVertex3f: sAspect with: scale with: sLength;
				glTexCoord2f:1.0 with:1.0;	
				glVertex3f: sAspect with: scale negated with: sLength;
				glTexCoord2f:0.0 with:1.0;	
				glVertex3f: sAspect negated with: scale negated with:sLength;
			 glEnd.
		texture disable: ogl.].




]

{ #category : #render }
TCamera >> renderAlpha: ogl [
	| vert origin scale sLength sAspect |

	ogl glDisable: GLCullFace.
	origin := Vector3 new.
	vert := Vector3 new.
	
	scale := 20.

	sLength := scale * length negated.
	sAspect := scale * self aspect.

	ogl glBegin: GLTriangles.

	ogl glNormal3fv: (clipPlanes at:1) negated.
	ogl glVertex3fv: origin.
	vert x: sAspect y: scale z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect negated y:  scale z: sLength.
	ogl glVertex3fv: vert.

	ogl glNormal3fv: (clipPlanes at:2) negated.
	ogl glVertex3fv: origin.
	vert x: sAspect negated y:  scale negated z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect y: scale negated z: sLength.
	ogl glVertex3fv: vert.

	ogl glNormal3fv: (clipPlanes at:3) negated.
	ogl glVertex3fv: origin.
	vert x: sAspect y: scale negated z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect y:  scale z: sLength.
	ogl glVertex3fv: vert.

	ogl glNormal3fv: (clipPlanes at:4) negated.
	ogl glVertex3fv: origin.
	vert x: sAspect negated y:  scale z: sLength.
	ogl glVertex3fv: vert.
	vert x: sAspect negated y: scale negated z: sLength.
	ogl glVertex3fv: vert.
	ogl glEnd.

	ogl setCull.



]

{ #category : #render }
TCamera >> renderOverlay: ogl space: space overlay: overlays [

	| rval  lastTarget lastDistance |
	ogl glEnable: GLDepthTest.
	ogl glEnable: GLLighting.
	"------ set up the view frustum if necessary ------"
	ogl camera ~= self ifTrue:[
		ogl camera: self.
		self initFrustum: ogl. 
		].

	space renderClearBounds: ogl.
	ogl eventPointer ifNotNil:[
		lastTarget := ogl eventPointer selectedTarget.
		lastDistance := ogl eventPointer selectedDistance.
		ogl eventPointer selectedDistance: Float infinity.
		rval := space renderSpace: ogl.
		ogl eventPointer selectedTarget = lastTarget ifTrue:[
			ogl eventPointer selectedDistance: lastDistance.
			ogl eventPointer isOverlay: false.
		] ifFalse:[ ogl eventPointer isOverlay: true.].
	] ifNil:[
		rval := space renderSpace: ogl.
	].
	self globalTransform: Matrix4x4 identity.
	rval := rval + (self renderOverlay: ogl with: overlays).
	^ rval.
]

{ #category : #render }
TCamera >> renderOverlay: ogl with: overlays [

	| fw rval |
	fw := ogl forceWire.
	ogl forceWire: false.
	rval := 0.
	overlays ifNotNil:[
		overlays do:[:ov |
				"reset the buffers"
			ov ifNotNil:[
				ov send:[ :vwPnt |
					vwPnt rearrange: ogl.
					ogl glDepthMask: GLTrue;
						glDisable: GLBlend;
						glClear: (GLDepthBufferBit bitOr: GLStencilBufferBit).
				"and render each overlay"
					rval := rval + (vwPnt renderAsOverlay: ogl).
				].
			].
		].
	].
	ogl forceWire: fw.
	^ rval.
]

{ #category : #render }
TCamera >> renderView: ogl space: space overlay: overlays [

	| rval |
	self preRender.
	ogl glEnable: GLDepthTest.
	ogl beginFrame.
	ogl glEnable: GLLighting.
	"------ set up the view frustum if necessary ------"
	ogl camera ~= self ifTrue:[
		ogl camera: self.
		self initFrustum: ogl. 
	].
	space renderClearAll: ogl.
	rval := space renderSpace: ogl.
	self globalTransform: Matrix4x4 identity.
	rval := rval + (self renderOverlay: ogl with: overlays).
	ogl endFrame.
	self postRender.
	^ rval.
]

{ #category : #accessing }
TCamera >> roll [
	^self pitchYawRoll z
]

{ #category : #accessing }
TCamera >> roll: r [
	| angles |
	angles := self pitchYawRoll.
	angles z: r.
	self pitchYawRoll: angles.
]

{ #category : #transform }
TCamera >> scale: scale [

	self doScale: scale.

]

{ #category : #accessing }
TCamera >> sideVector [

	^ self globalTransform column1
	
]

{ #category : #accessing }
TCamera >> subBounds:bnds [

	| radians va zs |
	bnds ifNil:[subCornerVector := nil. ^ self].
	va := (bnds height asFloat/bounds height)*viewAngle.
	radians := (va/2.0)*(Float pi/180.0).
	zs := (bnds height/2.0) / (radians tan).
	subCornerVector := ((bnds width/2.0)@(bnds height/2.0)@(zs negated)) normalized.

]

{ #category : #accessing }
TCamera >> subCornerVector [

	^ subCornerVector ifNil:[cornerVector].

]

{ #category : #render }
TCamera >> teleportTo: newTransform in: newSpace [
	"Should be done better. Oh well..."
	self localTransform: newTransform.
	self enter: newSpace.
]

{ #category : #render }
TCamera >> testBounds: bnds [
	| position pposition d cp fsi |

	bnds ifNil: [^ true].
	position := bnds globalPosition - self globalPosition.
"------- test to the near and far clip planes -------"
	d := (self lookAt dot: position) negated.
	fsi := frameScaleInverse.
	d + bnds radius < (zNear*fsi) ifTrue:[^ false].
	d - bnds radius > (zFar*fsi) ifTrue:[^false].
	1 to: 4 do:[:i|
		cp := clipPlanesTransform at: i.
		(0 > ((cp dot: position)+bnds radius)) ifTrue:[ ^ false.]].

	" portalClip is the clipping plane of the portal if we happen to be rendering inside of one. "
	portalClip ifNotNil:[
		pposition := bnds globalPosition - portalClip translation.
		0 > ((portalPlane dot: pposition)+ bnds radius) ifTrue:[ ^ false].
		].
^ true
]

{ #category : #render }
TCamera >> testSphere: pos radius: radius [
	| pposition position plane d  fsi |

	position := pos - self globalPosition.
"------- test to the near and far clip planes -------"
	plane := self lookAt.
	d := ( plane dot: position ) negated.
	fsi := frameScaleInverse.
	d + radius < (zNear*fsi) ifTrue:[^ false].
	d - radius > (zFar*fsi) ifTrue:[^false].
"------- test to the four clip planes -------"
	1 to: 4
		do: [:index | 0 > (((clipPlanesTransform at:index)
								dot: position) + radius)
				ifTrue: [^ false]].
	" portalClip is the clipping plane of the portal if we happen to be rendering inside of one. "
	portalClip ifNotNil:[
		pposition := position - portalClip translation.
		plane := Vector3 x: portalClip a13 negated y:portalClip a23 negated z: portalClip a33 negated.
		0 > ((plane dot: pposition)+ radius) ifTrue:[^ false].
	].
	^ true
]

{ #category : #accessing }
TCamera >> texture [

	^ texture.
]

{ #category : #accessing }
TCamera >> texture: txtr [

	texture := txtr.
]

{ #category : #transform }
TCamera >> transformClipPlanes [
	|  trans |
	clipPlanesTransform := Array new: 4.
	trans := self globalOrientation.
	1 to: 4 do: [:index | 
		clipPlanesTransform at: index put: (trans localPointToGlobal: (clipPlanes at: index))].

	
]

{ #category : #accessing }
TCamera >> upVector [

	^ self globalTransform column2.

	
]

{ #category : #transform }
TCamera >> updateTransform [
]

{ #category : #accessing }
TCamera >> viewAngle [

	^ viewAngle.

]

{ #category : #accessing }
TCamera >> viewAngle: va [

	viewAngle := va.

]

{ #category : #accessing }
TCamera >> viewClip [

	^ viewClip.
]

{ #category : #accessing }
TCamera >> viewClip: bool [

	viewClip := bool.
]

{ #category : #accessing }
TCamera >> yaw [
	^self pitchYawRoll y
]

{ #category : #accessing }
TCamera >> yaw: y [
	| angles |
	angles := self pitchYawRoll.
	angles y: y.
	self pitchYawRoll: angles.
]

{ #category : #accessing }
TCamera >> zFar [

	^ zFar.
]

{ #category : #accessing }
TCamera >> zFar: zf [

	zFar := zf.

]

{ #category : #accessing }
TCamera >> zNear [

	^ zNear.
]

{ #category : #accessing }
TCamera >> zNear: zn [

	zNear := zn.

]

{ #category : #accessing }
TCamera >> zScreen [

	^ zScreen.
]

{ #category : #accessing }
TCamera >> zScreen: zs [

	zScreen := zs.
]
