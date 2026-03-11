"
TPortal is used to connect and see between TSpace objects. A TPortal has a link to another TPortal which in turn is embedded in another space. If the TPortal is linked back to itself, which is the default, it is treated as a mirror.

toPortal (deprecated - replaced with viewPoint).
viewPoint - the viewPoint frame or portal that this portal is connected to. This can actually be any kind of TFrame, or it could even be a TSnapShot. The default viewPoint is self which is a mirror.
outVector - normal vector for TPortal
lastCameraPosition - last camera position used by testEnter:. If we are in front of the portal, and then behind it, we enter the portal.
blocked - boolean determines if use can enter the portal
locator - address to load contents of portal from
cameraDistance - used to sort the portals back to front.
camera - every portal has its own camera when rendering through. 
overlaySpace - this is a TSpace with a few subtle differences. 
viewPoint - use this when the frame you want to link to is in the same Island.
DAS
"
Class {
	#name : #TPortal,
	#superclass : #TRectangle,
	#instVars : [
		'postcard',
		'outVector',
		'blocked',
		'locator',
		'cameraDistance',
		'ghost',
		'overlays'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TPortal >> addOverlay: ov [

	overlays := overlays, {ov}.


]

{ #category : #accessing }
TPortal >> blocked [

	^ blocked.
]

{ #category : #accessing }
TPortal >> blocked: bl [

	blocked := bl.
]

{ #category : #accessing }
TPortal >> bounds: bnds [
	
" force extent to match the screen. Use extent width as base-line, only change height. "

	self extent: self extent x@ (self extent x * bnds height/bnds width).

]

{ #category : #accessing }
TPortal >> cameraDistance [

" used by TSpace to sort the portals back to front"
	^ cameraDistance.
]

{ #category : #accessing }
TPortal >> cameraDistance: cd [

" used by TSpace to sort the portals back to front"
	cameraDistance := cd.
]

{ #category : #accessing }
TPortal >> clipPlane [

	^ outVector.
]

{ #category : #accessing }
TPortal >> ghost [

	^ ghost.
]

{ #category : #accessing }
TPortal >> ghost: g [

	ghost := g.
]

{ #category : #accessing }
TPortal >> globalMatrixOut [
" This simply reverses the direction of the matrix. An example of use is for TPortals, where the global matrix used for rendering the outside of the portal is the reverse of the exiting render, hence we need to flip the matrix around to get what we want."

	| gt |
	gt := self globalTransform copy.
	gt a11: 0.0 - gt a11.
	gt a21: 0.0 - gt a21.
	gt a31: 0.0 - gt a31.
	gt a13: 0.0 - gt a13.
	gt a23: 0.0 - gt a23.
	gt a33: 0.0 - gt a33.
	^ gt


]

{ #category : #accessing }
TPortal >> hasAlpha [

	^ true.
]

{ #category : #transform }
TPortal >> initClipPlanes: camTrans mirror: mirror [
	| clip dx dy trans v1 v2 v3 v4 |

"calculate the four camera clipping planes based upon the location of the portal relative to the camera. camTrans is the cameras global transform matrix. If any part of the portal is behind the camera, revert to the current clipping planes."

	clip := Vector3Array ofSize: 4.
	
	dx := self extent x/2.
	dy := self extent y/2.
	trans := camTrans orthoNormInverse * self globalTransform.

	v1 := trans localPointToGlobal:(Vector3 x: location x + dx negated y: location y + dy z: location z).
	v1 z > 0.0 ifTrue:[^ nil.].
	v2 := trans localPointToGlobal:(Vector3 x: location x + dx negated y: location y + dy negated z:location z).
	v2 z > 0.0 ifTrue:[^ nil.].
	v3 := trans localPointToGlobal:(Vector3 x: location x + dx y: location y + dy negated z: location z).
	v3 z > 0.0 ifTrue:[ ^ nil.].
	v4 := trans localPointToGlobal:(Vector3 x: location x + dx y: location y + dy z: location z).
	v4 z > 0.0 ifTrue:[ ^ nil.].
	
	mirror ifFalse:[
		clip at: 1 put: ((v2 cross: v1) safelyNormalized).
		clip at: 2 put: ((v3 cross: v2) safelyNormalized).
		clip at: 3 put: ((v4 cross: v3) safelyNormalized).
		clip at: 4 put: ((v1 cross: v4) safelyNormalized).
	] ifTrue: [
		clip at: 1 put: ((v1 cross: v2) safelyNormalized).
		clip at: 2 put: ((v2 cross: v3) safelyNormalized).
		clip at: 3 put: ((v3 cross: v4) safelyNormalized).
		clip at: 4 put: ((v4 cross: v1) safelyNormalized).
	].
	^ clip.
]

{ #category : #initialize }
TPortal >> initialize [
 
	| mat |
	super initialize.
	outVector := Vector3 x: 0.0 y:0.0 z:1.0.
	mat := TMaterial new.
	mat ambientColor:#(0.5 0.5 0.5 0.0).
	mat diffuseColor:#(0.5 0.5 0.5 0.0).
	super material: mat.
	postcard := self.
	self initBounds.
	self objectName:'portal'copy.
	blocked := false. 
	ghost := nil.
	overlays := {}.
"This is just to have something when I test."
"	space := TSpace new.
	postcard := TFrame new.
	space addChild: postcard."
	^self

]

{ #category : #testing }
TPortal >> isNotPortal3D [

	^ true.
]

{ #category : #testing }
TPortal >> isPortal [

	^ true.
]

{ #category : #testing }
TPortal >> isPortal3D [

	^ false.
]

{ #category : #testing }
TPortal >> isSolid [ 

	^ false.
]

{ #category : #testing }
TPortal >> isTaskPortal [

	^ false.
]

{ #category : #accessing }
TPortal >> lookAt [

	| mat |
	mat := self globalTransform.
	^ Vector3 x:  mat a13 y: mat a23 z: mat a33.
]

{ #category : #enterExit }
TPortal >> lookAtCamera: cam [

	| delta |
	delta := cam globalTransform translation - self globalTransform translation.
	(delta dot: self lookAt)>0 ifTrue:[
		self cameraDistance: delta squaredLength.
		^ true.
	].
	^ false.
]

{ #category : #accessing }
TPortal >> material: mat [
]

{ #category : #accessing }
TPortal >> outVector [

	^ outVector.
]

{ #category : #accessing }
TPortal >> outVector: ov [

	outVector := ov.
]

{ #category : #render }
TPortal >> paintPortal: ogl color: clr [

" set the color of the portal background "
	ogl glColor3fv: clr asVector3.
]

{ #category : #render }
TPortal >> portalPick: eventPointer [

		| saveSelected portalDistance portalPoint |
		saveSelected := eventPointer copiedSelection.
		
		(eventPointer pointerPick: self boundSphere) ifTrue:[
				portalDistance := eventPointer selectedDistance.
				eventPointer minDistance: portalDistance.
				portalPoint := eventPointer selectedPoint.
				eventPointer selected: saveSelected. "restore the current selections"
				eventPointer selectedPortal: self point: portalPoint. "if we picked a portal"
			] ifFalse:[ 
				eventPointer pointerDown ifTrue:[
					eventPointer selectedPortal = self ifTrue:[
						(eventPointer frame: self pickPlane: (Vector3 new) normal: outVector)
						 ifTrue:[ 
							portalPoint := eventPointer selectedPoint.
							eventPointer selected: saveSelected.
							eventPointer selectedPortalPoint: portalPoint.
						].
					].
				]. 
				portalDistance := Float infinity.
				eventPointer doSelect: false. "don't select since pointer is outside portal"
				eventPointer selected: saveSelected.
			].
	^ portalDistance.
]

{ #category : #accessing }
TPortal >> postcardLink [
	
	^ postcard.

]

{ #category : #accessing }
TPortal >> postcardLink: pc [

	pc ifNil:[postcard :=  self] ifNotNil:[ postcard := pc. ].

]

{ #category : #render }
TPortal >> rearrange: ogl [

" this allows a portal to rearrange itself. Called when a portal is about to be rendered as an overlay. Default to allow the space to rearrange its contents if necessary."

	| vwPnt |
	vwPnt := postcard resolveViewpoint: ogl.
	vwPnt ifNotNil:[
		vwPnt root rearrange: ogl.
	].
]

{ #category : #accessing }
TPortal >> reentrant [

"Used to indicate that the same portal can view itself in the same space. This is usually the case for normal portals but not for task and filter portals"

	^ true.
]

{ #category : #render }
TPortal >> render: ogl [

	" Don't do anything ."
]

{ #category : #render }
TPortal >> render: ogl depth: depth [
	| trans m2 toSpace gt portalClip clipPlanes renderedObjects ac saveDoSelect saveMinDistance portalDistance vwPnt |

" This method is the recursive portal renderer. If you want the camera entering check out TPortal>>testEnter: ac."

" ------- We keep track of which portal we are currently working in to avoid a tight recursion error,where the portal re-enters itself to render. It is (somewhat) OK to re-enter from another portal. This is equivalent to a mirror in a mirror situation. Here we need to keep a count of the re-entries.------"
	postcard ifNotNil:[vwPnt := postcard resolveViewpoint: ogl.] ifNil:[ vwPnt := self].
	vwPnt ifNil:[ vwPnt := self viewPoint. ]. " make it a mirror for now..."
	vwPnt isFarRef ifTrue: [
		"PC #resolveViewpoint: gives a far ref; we need a near ref for rendering"
		vwPnt wait.
		vwPnt := vwPnt value.	
	].
	toSpace := vwPnt root.
	toSpace ifNil:[^0].

	ogl enterPortal2D.

" ----- Check if the postcard is installed into a TSpace, otherwise we can't render anything"
	toSpace isSpace ifFalse:[ vwPnt := self. toSpace := self root. ]. 
" ------ For rendering the portal ONLY - we turn off depth testing. We just want to write into the stencil buffer here and set the color of the toSpace. Depth testing is turned back on before we recurse into the connected portal.------"
	gt := self globalTransform. 
	depth = 1 ifTrue:[ogl glEnable: GLStencilTest.].
	ogl glPushMatrix. 
	ogl glMultTransposeMatrixf: gt.
	ogl glDisable: GLDepthTest. 

" ------ Prepare to paint the portal with the color of the TSpace ------ "
	self paintPortal: ogl color: toSpace color asVector3.

" ------ Render the stencil here. ------ "
	self renderStencil: ogl depth: depth.

	m2 := vwPnt globalMatrixOut.

" ------- For simplicity - and because I can't think of a good reason not to do this - if a portal points back to itself, it is considered to be a mirror. Note that we flip the directions of the polyon tests as well. This is restored at the end. We are inverting the x-coordinate of the matrix here. ------" 
	self = vwPnt ifTrue:[
		m2 a11: m2 a11 negated.
		m2 a21: m2 a21 negated.
		m2 a31: m2 a31 negated.
		ogl flipFace.].

	ac := ogl camera.
	portalClip :=ac portalClip.
	ac portalClip: m2.

" ------ This math is simply: 

			m1 = trans*m2
			m1 * m2**-1 = trans * m2 * m2**-1
			m1 * m2**-1 = trans. 

 We then replace the transform matrix of the TCamera with the appropriate transform, which places the TCamera into the correct position in the new space.------"
	clipPlanes := ac clipPlanes.
	ac clipPlanes: (self initClipPlanes: ac globalTransform mirror: ogl isMirror).
	self = vwPnt ifTrue:[ ogl mirrorFlip.].
	trans := m2 * gt orthoNormInverse.
	ac globalTransform: (trans * ac globalTransform).
	ogl eventPointer ifNotNil:[
		saveMinDistance := ogl eventPointer minDistance.
		saveDoSelect := ogl eventPointer doSelect.
		portalDistance := self portalPick: ogl eventPointer.
		ogl eventPointer globalTransform: (ac globalTransform * ogl eventPointer localTransform).
		].

" ------ Render TSpace here! -------"
	renderedObjects := 1 + (toSpace renderSpace: ogl port: vwPnt depth: depth+1 ghostFrame: ghost). 
	ac clipPlanes: clipPlanes.
	self = vwPnt ifTrue:[ogl flipFace. ogl mirrorFlip.].
	ogl glPopMatrix.

" ------ Just in case we jumped into a portal, restore the stencil depth ------"
	ogl glStencilFunc: GLLequal with: depth-1 with: -1.
	ogl glStencilOp: GLKeep with: GLKeep with: GLKeep.

"------ Render the front face invisibly to set the z-buffer to ensure nothing bleeds into the portal space from our space. ------"			
	self renderPortal: ogl.

	depth = 1 ifTrue:[ogl glDisable: GLStencilTest.].
	ac portalClip: portalClip.
	ogl eventPointer ifNotNil:[
		ogl eventPointer doSelect: saveDoSelect.
		ogl eventPointer minDistance: saveMinDistance.
		ogl eventPointer maxDistance: (ogl eventPointer maxDistance min: portalDistance).
		].

	ogl leavePortal2D.

	^ renderedObjects.

]

{ #category : #render }
TPortal >> renderAlpha: ogl [

	" Don't do anything ."
]

{ #category : #render }
TPortal >> renderAsOverlay: ogl [

	| rval cp vwPnt |

	postcard ~= self ifTrue:[
		cp := ogl camera currentPortal.
		ogl camera currentPortal: self.
		vwPnt := postcard resolveViewpoint: ogl.
		rval := vwPnt send:[:vp | vp renderOverlay: ogl overlay: overlays.].
		ogl camera currentPortal: cp.
		].
	^ rval.
]

{ #category : #render }
TPortal >> renderPortal: ogl [

	| rval saveForceWire |

"#renderPortal: simply sets up a stencil in the shape of the portal we are about to render through. This is where it happens."
	ogl glPushMatrix.
	saveForceWire := ogl forceWire.
	ogl glPolygonOffset: 2.1 with: 4.0.
	ogl glEnable: GLPolygonOffsetFill.
	ogl glColorMask: 0 with: 0 with: 0 with: 0.
	ogl glMultTransposeMatrixf: self globalTransform.
	ogl forceWire: false.
	rval := self renderPrimitive: ogl alpha: true.
	ogl forceWire: saveForceWire.
	ogl glColorMask:GLTrue with: GLTrue with:GLTrue with:GLTrue.
	ogl glDisable: GLPolygonOffsetFill.
	ogl glPopMatrix.
	^ rval.
]

{ #category : #render }
TPortal >> renderStencil: ogl depth: depth [

	| saveForceWire |
	ogl glDisable: GLLighting.
	ogl glStencilFunc:GLEqual with:depth-1 with: -1.
	ogl glStencilOp:GLKeep with:GLKeep with:GLIncr.

	saveForceWire := ogl forceWire.
	ogl forceWire:false.
	self renderPrimitive: ogl alpha: true.
	ogl forceWire: saveForceWire.

	ogl glStencilFunc: GLEqual with: depth with: -1.
	ogl glStencilOp: GLKeep with: GLKeep with: GLKeep.

	ogl glEnable: GLDepthTest.
	ogl glEnable: GLLighting.
	ogl glPopMatrix.

	ogl glPushMatrix.

]

{ #category : #render }
TPortal >> renderView: ogl with: systemOverlays [

	| rval vwpnt |
	postcard ifNil:[^0].
	postcard ~= self ifTrue:[
		vwpnt := postcard resolveViewpoint: ogl.
		vwpnt ifNil:[^ 0 ].
		ogl camera currentPortal: self.
		rval := vwpnt renderView:ogl overlay:(overlays,systemOverlays).
		ogl camera currentPortal: nil.
	].
	^ rval.
]

{ #category : #accessing }
TPortal >> resolveViewpoint: ogl [

" This is used when we render via a portal and this TFrame is used as the target viewpoint. See TPostCard for more info"
	^ self.
]

{ #category : #accessing }
TPortal >> task [
"default to nil task, so no task is generated for normal portals"
	^ nil.
]

{ #category : #enterExit }
TPortal >> testEnter: ogl avatar: avatar [

	| pc vwPnt m1 m2 trans newSpace |
"this can only determine if a portal transition needs to occur. You can't actually do the portal transition here, because we are actually inside of the portal's Island. The actual transition is handled by the CroquetHarness if the newPostcard field of this object is not nil."

	blocked ifTrue:[^ false ].  "You can only look, not pass through."

 	pc := postcard.
	self = pc ifTrue:[ ^false].
	vwPnt := pc resolveViewpoint: ogl.	
	vwPnt ifNil:[ ^ false. ].
	avatar portalRay doSelect ifFalse:[ ^ false. ].
	vwPnt send:[ :toPortal |
		toPortal root ifNil:[^ false]. "portal is closed"

		(avatar portalRay pointerPick: self boundSphere) ifTrue:[
			m1 := self globalTransform.
			toPortal isPortal ifTrue:[ m2 := toPortal globalMatrixOut.]
			ifFalse:[ m2 := toPortal globalTransform.].
			trans := m2 * m1 orthoNormInverse.
			avatar newTransform: (trans * ogl avatar globalTransform).
			avatar jumpCameraTrans: (trans * ogl camera globalTransform).
			newSpace := toPortal root.
			newSpace send:[:ns |  avatar newPostcard: ns postcard.].
			^ true.
		].
	].
	^ false.
]

{ #category : #accessing }
TPortal >> viewPoint [

	^ self.

]
