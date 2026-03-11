"
A TSpace object acts as the root render frame. It is the ultimate container, and is the entry point to a render tree. TSpace objects are contained in CroquetPlace objects, and can be linked via portals. 

croquetPlace - the CroquetPlace object that this TSpace belongs to.
color - the default color of the space. This is the color you see when there are no objects to render.
lightFrames - an OrderedCollection of all of the TLights in the hierarchy inside of this space.
portalFrames - an OrderedCollection of all ofthe TPortals in the hierarchy inside ofthis space.
rayFrames - an OrderedCollection of all of the TRays in the hierarchy inside of this space.
alphaObjects - a temporay OrderedCollection of the alpha objects to be drawn in each rendered frame.
currentParent - the current parent object of the frame being rendered. This is used for instanced objects.
currentTransform - the current transform of the frame.
cullBackFaces - this is a flag to turn this on and off for everything in the space.
fogOn fogStart fogEnd fogDensity - fog state variables.
ambientSound - current local sound - to be deprecated.
locator - url object.
dropInFrame - drop the TAvatar at this location when we enter the TSpace.
testRays - turn ray testing on and off (e.g. for portal rendering)
savedAlphaObjects - push the alpha objects list onto this stack if we ever recurse into the space WHILE we are rendering it. This actually happens with the TPortal3D.
viewingParticipants - participants currently viewing (rendering) the space, directly or
	through portals they view the space from.
	viewingParticipants should be members of the tea party of every object in the space
	and all of the spaces visible through portals.  When a new viewingParticipant is added
	we walk through all the frames in the space, telling them about the new participant.
	When a new child is added, we first tell it about all of the participants that are viewing
	the space containing it, so it can ensure that participant is in its tea party. 
defaultMaterial - if a TFrame object does not specify a material when it is rendering, it will use this material defined by the TSpace.

DAS
"
Class {
	#name : #TSpace,
	#superclass : #TFrame,
	#instVars : [
		'color',
		'lightFrames',
		'portalFrames',
		'rayFrames',
		'tframes',
		'updateFrames',
		'alphaObjects',
		'cullBackFaces',
		'fogOn',
		'fogStart',
		'fogEnd',
		'fogDensity',
		'ambientSound',
		'testRays',
		'savedAlphaObjects',
		'defaultAvatar',
		'scriptContext',
		'defaultMaterial',
		'defaultLaserColors'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TSpace >> addAlpha: ao [
	alphaObjects class == Array ifTrue:[^self].
alphaObjects add: ao.

]

{ #category : #accessing }
TSpace >> addAlphaObject: anObject transform: aTransform distance: aDistance parent: aParent transparency: trans [
	alphaObjects class == Array ifTrue:[^self].
	alphaObjects add: (TRenderAlpha object: anObject transform: aTransform distance: aDistance parent: aParent transparency: trans).
]

{ #category : #accessing }
TSpace >> addFrame: frame [

	tframes at: frame objectID put: frame.
]

{ #category : #frameManagement }
TSpace >> addLightFrame: ltfrm [

	lightFrames add: ltfrm.
]

{ #category : #frameManagement }
TSpace >> addPortalFrame: prtlFrm [

	portalFrames add: prtlFrm.
]

{ #category : #frameManagement }
TSpace >> addRayFrame: rayfrm [

	rayFrames add: rayfrm.
]

{ #category : #rootService }
TSpace >> addUpdate: frame [

	updateFrames ifNotNil:[
		updateFrames do:[ :uf | uf update. ].
		updateFrames := nil.
	].
]

{ #category : #accessing }
TSpace >> alphaObjects [

	^ alphaObjects.
]

{ #category : #accessing }
TSpace >> alphaObjects: ao [

	alphaObjects := ao.
]

{ #category : #'ambient sound' }
TSpace >> ambientSound [
	^ambientSound
]

{ #category : #'ambient sound' }
TSpace >> ambientSound: aSound [
	ambientSound := aSound.

]

{ #category : #'ambient sound' }
TSpace >> ambientSoundFadeFrom: startVolume to: endVolume duration: msec [
	| steps stepSize |
	steps := (msec / 20.0) asInteger.
	steps <= 0 ifTrue: [^self].
	stepSize := (endVolume - startVolume) / steps.
	stepSize = 0.0 ifTrue: [^self].

	self ambientSoundFadeVolume: startVolume stepSize: stepSize forSteps: steps finalVolume: endVolume.

]

{ #category : #'ambient sound' }
TSpace >> ambientSoundFadeVolume: startVolume stepSize: stepSize forSteps: steps finalVolume: endVolume [
	steps = 0 ifTrue: [ ambientSound volume: endVolume. ^self ].

	ambientSound volume: startVolume.

	self future: 20.0 deferRelative: 20.0
		perform: #ambientSoundFadeVolume:stepSize:forSteps:finalVolume:
		withArguments: { startVolume + stepSize . stepSize . steps - 1 . endVolume }.

]

{ #category : #'ambient sound' }
TSpace >> ambientSoundPauseComplete [
	ambientSound pause.
	ambientSound volume: 0.0.

]

{ #category : #'ambient sound' }
TSpace >> ambientSoundPlaying [
	ambientSound ifNotNil:[^ambientSound isPlaying.].
	^ false.

]

{ #category : #accessing }
TSpace >> avatars [
	"Answer an array of avatars in this space. Only searches top-level right now."
	^Array streamContents:[:s|
		self frameChildren do:[:fc| fc isAvatar ifTrue:[s nextPut: fc]]
	].
]

{ #category : #accessing }
TSpace >> checkMotion: aVector forAvatar: anAvatar [

	"A filtering opportunity for subclasses to enforce motion constraints on avatars
	 (such as confining the avatars to a particular region, or particular paths.)

	 The input is a vector motion to apply to the avatar;
       the return value is the resulting translation for the avatar.
	 All avatar replica driving operations should be filtered through this method.
	 The base implementation simply allows the motion, unaltered.

	 Note that 'goTo' operations (such as are used for landmarks) are not filtered;
	 this allows the creation of viewpoints outside the drivable bounds of a space.
	 As soon as an avatar at such an outside location is moved, 
	 it will be warped back into a space if the space confines the avatar."

	^ anAvatar localTransform translation + aVector
]

{ #category : #accessing }
TSpace >> color [

	^ color.
]

{ #category : #accessing }
TSpace >> color: clr [

	color := clr asVectorColor.
]

{ #category : #accessing }
TSpace >> cullBackFaces [

	^ cullBackFaces.
]

{ #category : #accessing }
TSpace >> cullBackFaces: bool [

	cullBackFaces := bool.
]

{ #category : #accessing }
TSpace >> defaultAvatar [
	^defaultAvatar
]

{ #category : #accessing }
TSpace >> defaultAvatar: atarData [
	defaultAvatar := atarData
]

{ #category : #accessing }
TSpace >> defaultMaterial [

	^ defaultMaterial.
]

{ #category : #accessing }
TSpace >> defaultMaterial: dm [

	defaultMaterial := dm.
]

{ #category : #frameManagement }
TSpace >> doStart: frame [

	frame do:[:f | (f future: f stepTime)start.].

]

{ #category : #frameManagement }
TSpace >> doStop: frame [

	frame do:[:f | f stop.].
]

{ #category : #properties }
TSpace >> eventsGenerated [
	^super eventsGenerated, #(
		objectEnter objectLeave
	)
]

{ #category : #accessing }
TSpace >> findFrame: key [

	^ tframes at: key.
]

{ #category : #'fog properties' }
TSpace >> fogColor [
	^color
]

{ #category : #'fog properties' }
TSpace >> fogColor: newColor [
	self color: newColor.
]

{ #category : #'fog properties' }
TSpace >> fogDensity [

	^ fogDensity.
]

{ #category : #'fog properties' }
TSpace >> fogDensity: fd [

	fogDensity := fd.
]

{ #category : #'fog properties' }
TSpace >> fogEnd [

	^ fogEnd.
]

{ #category : #'fog properties' }
TSpace >> fogEnd: fe [

	fogEnd := fe.
]

{ #category : #'fog properties' }
TSpace >> fogOn [

	^ fogOn.
]

{ #category : #'fog properties' }
TSpace >> fogOn: bool [

	fogOn := bool.
]

{ #category : #'fog properties' }
TSpace >> fogStart [

	^ fogStart.
]

{ #category : #'fog properties' }
TSpace >> fogStart: fs [

	fogStart:= fs.
]

{ #category : #render }
TSpace >> forceAlpha [

	^ false.
]

{ #category : #accessing }
TSpace >> frameChanged [

" do nothing - frameChanged must always be false "
]

{ #category : #render }
TSpace >> hasAlphaObjectsToRender [
	^(alphaObjects size ~= 0 or: [self forceAlpha])
]

{ #category : #accessing }
TSpace >> homeTransform: avatar [
	"Return the transform used to return an avatar to a safe place."
	^ Matrix4x4 identity.
]

{ #category : #accessing }
TSpace >> inPortal [

" returns a portal s.t. the space itself is the viewPoint. This is useful for fixed camera position portals."
	| portal |
	portal := TPortal new.
	portal postcardLink: self postcard.
	^ portal.

]

{ #category : #accessing }
TSpace >> initialAvatarTranslation: avatar [
	"Return the initial position for the given avatar.
	 Avatars added to the space with addToNewSpace: will be placed here."
	^ nil
]

{ #category : #accessing }
TSpace >> initialAvatarYaw: avatar [
	"Return the initial yaw for the given avatar.
	 Avatars added to the space with addToNewSpace: will be rotated to this yaw."
	^ nil
]

{ #category : #initialize }
TSpace >> initialize [
	super initialize.
	self color: 0.7@0.9@1.0@1.0.	
	lightFrames := OrderedCollection new: 0.
	portalFrames := OrderedCollection new: 0.
	rayFrames := OrderedCollection new: 0.
	savedAlphaObjects := OrderedCollection new: 0. "alpha save stack"
	alphaObjects := OrderedCollection new: 0.
	cullBackFaces := true.
	fogOn := false.
	fogStart := 1.0.
	fogEnd := 100.0.
	fogDensity := 0.05.
	testRays := true.
	frameChanged := false.
	alphaObjects := OrderedCollection new: 0. 
	tframes := Dictionary new.
	self register.
	defaultMaterial := TMaterial new.
	(self future:100)primitiveStep.
	defaultLaserColors := ReadStream on: (#(
		(0.95 0.1 0.1)
		(0.85 0.85 0.1)
		(0.1 0.9 0.2)
		(0.1 0.9 0.9)
		(0.2 0.1 1.0)
		(0.9 0.04 0.9)
		(0.6 0.25 0.05)
		(0.95 0.5 0.05)
	) collect:[:each| each asVectorColor]) shuffled.

]

{ #category : #testing }
TSpace >> isSpace [

	^ true.
]

{ #category : #accessing }
TSpace >> nextLaserColor [
	"Answer the next default laser color"
	defaultLaserColors atEnd ifTrue:[defaultLaserColors position: 0].
	^defaultLaserColors next
]

{ #category : #'ambient sound' }
TSpace >> pauseAmbientSound [
	"this is really a fade and pause"
	ambientSound ifNil:[^self].
	self ambientSoundFadeFrom: ambientSound volume to: 0.0 duration: 1000.0.
	(self future: 1000.0) ambientSoundPauseComplete.
]

{ #category : #'ambient sound' }
TSpace >> playAmbientSound: aBool [
	aBool 
		ifTrue:[self startAmbientSound] 
		ifFalse:[self stopAmbientSound].

]

{ #category : #render }
TSpace >> popAlphaObjects [
	"restore alpha objects saved while recursively rendering (in TPortal3D)"
	alphaObjects := savedAlphaObjects removeLast.
	
]

{ #category : #step }
TSpace >> primitiveStep [

	| bs |
	testRays ifTrue:[ 
		self doForPick:[:frame | 
			bs := frame boundSphere.
			frame isFrameChanged ifTrue:[
			bs ifNotNil:[
				bs transform: frame globalTransform.
				].
			].
			rayFrames do:[ :rf | rf automatic ifTrue:[rf pick: bs.].].
		].
	].	
	(self future:100)primitiveStep.
]

{ #category : #render }
TSpace >> pushAlphaObjects [
	"temporarily save alpha objects while recursively rendering (in TPortal3D)"
	savedAlphaObjects add: alphaObjects.
	alphaObjects := OrderedCollection new: 0.
	
]

{ #category : #accessing }
TSpace >> rayFrames [

	^ rayFrames.
]

{ #category : #render }
TSpace >> rearrange: ogl [

" this allows a space to rearrange itself. Called when a portal bounds is resized."
]

{ #category : #accessing }
TSpace >> removeFrame: frame [

	tframes removeKey: frame objectID.
]

{ #category : #frameManagement }
TSpace >> removeLightFrame: ltfrm [

	lightFrames remove: ltfrm ifAbsent:[].
"	lightFrames doWithIndex:[ :lf :i| lf = ltfrm ifTrue: [lightFrames remove: i]]."
]

{ #category : #frameManagement }
TSpace >> removePortalFrame: prtlFrm [

	portalFrames remove: prtlFrm.
	"portalFrames doWithIndex:[ :pf :i| pf = prtlFrm ifTrue: [portalFrames remove: i]]."
]

{ #category : #frameManagement }
TSpace >> removeRayFrame: rayfrm [

	rayFrames remove: rayfrm ifAbsent:[].

]

{ #category : #render }
TSpace >> render: ogl [


	" don't render me "
]

{ #category : #render }
TSpace >> renderAlpha: ogl [

	" don't render me "
]

{ #category : #render }
TSpace >> renderClear: ogl [

	ogl glClearColor: (color at: 1) with: (color at: 2) with: (color at: 3) with: (color at: 4).
	ogl glClear: (GLColorBufferBit bitOr: (GLDepthBufferBit bitOr: GLStencilBufferBit)).

]

{ #category : #render }
TSpace >> renderClearAll: ogl [

	ogl glClearColor: (color at: 1) with: (color at: 2) with: (color at: 3) with: (color at: 4).
	ogl glClear: (GLColorBufferBit bitOr: (GLDepthBufferBit bitOr: GLStencilBufferBit)).

]

{ #category : #render }
TSpace >> renderClearBounds: ogl [

"This method is used when we have a smaller overlay portal/space in on top of a full portal/space rendering. This is used for picture-in-picture displays - that is, showing a full environment on top of another one"

	| ac h v |
	ac := ogl camera.
" add the background poly, as we can't clear "
	h := ac bounds width/2.0.
	v := ac bounds height/2.0.
	ogl glDepthMask: GLFalse; " set depth buffer to not write. "
		glDisable: GLLighting;
		glColor3f: (color at: 1) with: (color at: 2) with: (color at: 3);
		glBegin: GLPolygon;
		glVertex3f:  h negated with: v with: ac zScreen negated;
		glVertex3f: h with: v with: ac zScreen negated;
		glVertex3f: h with:v negated  with: ac zScreen negated;
		glVertex3f: h negated with: v negated  with: ac zScreen negated;
		glEnd;
		glDepthMask: GLTrue; 
		glEnable: GLLighting.

]

{ #category : #render }
TSpace >> renderSpace: ogl [


"----- test if enter the portal here -----"
	ogl avatar ifNotNil:[
	ogl avatar prepareRayTest ifTrue:[
	portalFrames do: [ :pf | 
		 "------ is the portal visible? ------"
		pf visible ifTrue:[
		" ------ portal near avatar?-----"
			(pf testEnter:ogl avatar:ogl avatar) ifTrue:[ ogl noSwap. ^ 0.].
	].].].].
	^self renderSpace: ogl port: nil depth: 1 ghostFrame: nil.

]

{ #category : #render }
TSpace >> renderSpace: ogl port: portal depth: depth ghostFrame: ghost [

	| currentCamTrans currentPointerTrans currentCameraInv cpt renderPortals renderedObjects ac cp saveEvent |
	ac := ogl camera.

	"ogl glEnable: GLLineSmooth.
	ogl glHint: GLLineSmoothHint with: GLNicest.
	ogl glEnable: GLPolygonSmooth.
	ogl glHint: GLPolygonSmoothHint with: GLNicest.
	ogl glEnable: GLBlend.
	ogl glBlendFunc: GLSrcAlpha with: GLOneMinusSrcAlpha."

"------ The TSpace render method makes two passes. The first pass is used to render the non-alpha objects and to find the alpha objects. The alpha objects and their transforms are put into the SortedCollection alphaObjects. This array is sorted by distance using the bounding spheres of the objects and the second render pass using the renderAlpha method is made in using this sorted order from furthest to closest. Ghost frames are interleaved TFrames that render along side the space. Ghost frames can not contain portals or lights - as these are just ignored. ------"
"------ reset the rayframes if this is the first time through...."
	renderedObjects := 0.
"test ifNotNil:[
ogl eventPointer ifNotNil:[test translation: ogl eventPointer globalPosition + (ogl eventPointer outVector * -50).].]."
	ac transformClipPlanes.
	cpt := ac clipPlanesTransform.
	currentCamTrans := ac globalTransform copy.
	ogl eventPointer ifNotNil:[currentPointerTrans := ogl eventPointer globalTransform copy.].
	currentCameraInv := currentCamTrans orthoNormInverse.
	ogl glLoadTransposeMatrixf: currentCameraInv.
"------ The portals will have to be sorted here.... ------"
"------ Render the portals from back to front. ------"
	(ogl maxPortalDepth > depth and: [ogl suppressPortals not]) ifTrue:[
		renderPortals := OrderedCollection new.
	portalFrames do: [ :pf | 
		(pf isNotPortal3D and:[pf ~= ac currentPortal or:[pf reentrant]])ifTrue:[
		 " ------ is the portal even visible? ------"
		pf visible ifTrue:[
 		" ------ portal facing camera?-----"
		(pf lookAtCamera: ac) ifTrue:[
		"------- is the portal inside the view frustum? ------"
		pf boundSphere transform: pf globalTransform.
		(ac testBounds: pf boundSphere) ifTrue:[
			renderPortals add: pf.
			]. "(ac testBounds: pf boundSphere) ifTrue:"
		]. "(delta dot: pf lookAt)>0 ifTrue:"
		]. "pf visible"
		]. "pf~=ac currentPortal or:[pf reentrant]"
		]. "portalFrames do:"
ogl forcePick ifTrue:[saveEvent:=ogl eventPointer. ogl eventPointer:nil. ].
		(renderPortals asArray sort:[:a1 :a2| a1 cameraDistance < a2 cameraDistance]) do: [:pf | 
			cp := ac currentPortal.
			ac currentPortal: pf.
			renderedObjects := renderedObjects + (pf render: ogl depth: depth). 
			ac currentPortal: cp.
			" ------ restore the camera for the next go round ------ "
			ac globalTransform: currentCamTrans.
			ac clipPlanesTransform: cpt.].
		]. "ogl maxPortalDepth > depth ifTrue:"
 "------ restore camera position and set up clip planes in this pose.------"
	ogl forcePick ifTrue:[ogl eventPointer: saveEvent.].
	ogl eventPointer ifNotNil:[ogl eventPointer globalTransform: currentPointerTrans.].
	ogl glLoadTransposeMatrixf: currentCameraInv.

"------ Once we have rendered all of the subportals, if this is a portal, set its clip plane so that we don't render objects in front of the portal.------"
	portal ifNotNil: [ portal enableClipPlane: ogl. ].
	" create a new array "	

	" turn on the lights and setup the fog "
	self setupLights: ogl.
	fogOn ifTrue:[ self setupFog: ogl. ].
	" cull back faces if necessary."
	self setCull: ogl.
"------ Render non-alpha geometry. While we are at it, find the alpha geometry for the next pass. All TFrames know how to do this, including TSpace. TSpace is a root frame (there is no THE root frame in TEA) so we need only call the TSpace >> renderFrame message to render everything inside of this. ------"
	renderedObjects := renderedObjects + (self renderFrame: ogl ).
	ogl glPushMatrix.
	ghost ifNotNil:[
		renderedObjects := renderedObjects + (ghost renderFrame: ogl ).
	].
	ogl glPopMatrix.
"------ If there are any alpha objects, set render mode to alpha blending and make a second pass. Use alphaLength because alphaObjects size may be bigger than the actual objects rendered. ------"
	(alphaObjects size ~= 0 or:[self forceAlpha])ifTrue:[
		self renderSpaceAlpha: ogl transform: currentCamTrans.
		].

	0 to: 7 do:[ :index | 	ogl glDisable: GLLight0 + index.].
	ogl glDisable: GLCullFace.
	portal ifNotNil: [portal disableClipPlane:ogl.].
	ogl fogOn:false.
"clear this at the end because it contains bad things that can't be replicated"
	alphaObjects := OrderedCollection new: 0. 
	^ renderedObjects. "Return the number of objects we have rendered."
]

{ #category : #render }
TSpace >> renderSpaceAlpha: ogl transform: currentCamTrans [
	
	| saveTrans |

	ogl glPushMatrix.
	ogl glMultTransposeMatrixf: currentCamTrans.
	self setupAlpha: ogl.
"------ Sort the alphaObjects by distance - furthest first ------"
	saveTrans := ogl transparency.
	(alphaObjects asArray sort:[:a1 :a2|  a1 distance > a2 distance]) do: [:aObject | 
		ogl glPushMatrix.
		aObject transform ifNotNil:[
			ogl glMultMatrixf: aObject transform.].
		ogl transparency: aObject transparency.
		aObject tObject doRenderAlpha: ogl.
		ogl glPopMatrix.
		].
	ogl transparency: saveTrans.
"------ Set render mode back to original state. ------"
	ogl glPopMatrix.
	self restoreFromAlpha: ogl.

]

{ #category : #render }
TSpace >> renderSubspace: ogl [
"Completely render a space as if it is a single TFrame. This is used by the TPortal3D."
	| rval globalTrans |

	self pushAlphaObjects. "if we are in the middle of rendering this same world"
	rval := 0.
	rval := self renderFrame: ogl.

	self hasAlphaObjectsToRender ifTrue:[
		globalTrans := Matrix4x4 new.
		ogl glGetFloatv: GLModelviewMatrix with: globalTrans.
		globalTrans := globalTrans transposed.
		ogl glLoadMatrixf: globalTrans  transposed.
		self renderSpaceAlpha: ogl transform: (globalTrans inverseTransformation). 
		].
	self popAlphaObjects.
	^ rval.
]

{ #category : #render }
TSpace >> restoreFromAlpha: ogl [

	 ogl glDepthMask: GLTrue.
	ogl glDisable: GLBlend.

]

{ #category : #'ambient sound' }
TSpace >> resumeAmbientSound [
	| volume |
	ambientSound ifNil:[^self].
	volume := 0.8.
	ambientSound reset.
	ambientSound volume: 0.
	ambientSound resumePlaying.
	self ambientSoundFadeFrom: 0.0 to: volume duration: 1000.0.

]

{ #category : #accessing }
TSpace >> root [

	"I am my own root"

	^ self.
]

{ #category : #rootService }
TSpace >> rootService [

	updateFrames ifNotNil:[
		updateFrames do:[ :uf | uf update. ].
		updateFrames := nil.
	].
]

{ #category : #accessing }
TSpace >> scriptContext [
	"Answer the receiver's script context"
	^scriptContext
]

{ #category : #accessing }
TSpace >> scriptContext: aScriptContext [
	"Answer the receiver's script context"
	scriptContext := aScriptContext
]

{ #category : #render }
TSpace >> setCull: ogl [

	cullBackFaces ifTrue: [ogl glEnable: GLCullFace; glFrontFace: ogl frontFace.]
	ifFalse: [ogl glDisable: GLCullFace.].

]

{ #category : #render }
TSpace >> setupAlpha: ogl [

	ogl glEnable: GLBlend.
	ogl glDepthMask: GLFalse. " set depth buffer to read only. "
	ogl glBlendFunc: GLSrcAlpha with: GLOneMinusSrcAlpha.

]

{ #category : #render }
TSpace >> setupFog: ogl [
	
	ogl
		fogOn:true;
		glFogi: GLFogMode with: GLExp;
		glFogfv: GLFogColor with:  (self fogColor asFloatArray);
		glFogf: GLFogDensity with: fogDensity;
		glHint: GLFogHint with: GLDontCare;
		glFogf: GLFogStart with: fogStart;
		glFogf: GLFogEnd with: fogEnd.

]

{ #category : #render }
TSpace >> setupLights: ogl [

" Enable the closest six lights at full strength, set the next two as a ratio if distance squared, and ignore the rest. The ratios would work as follows:
		distanceRatio := 0.5 * furthest distance/closest distance.
This guarantees the following:
		distanceRatio is always less than 1.0.
		if the two values are very close to each other, then the ratio is about 0.5 : 0.5.
		if one is much closer than the other, then the ratio approaches 0.0 : 1.0."

	| sortedFrames distanceRatio |
	lightFrames size <= 8 ifTrue:[
		lightFrames doWithIndex: [ :lf :i | lf enable: ogl index: i ].
		lightFrames size + 1 to: 8 do: [ :i |
			ogl glDisable: (GLLight0 + i - 1).
		].

 	] ifFalse:[
		lightFrames do:[ :lf | 
			lf distance: (ogl camera globalPosition - lf globalPosition ) squaredLength.].
		sortedFrames := lightFrames sort:[ :a1 :a2 | a1 distance > a2 distance].
		1 to: 6 do:[ :index | (sortedFrames at: index) enable: ogl index: index.].
		distanceRatio := 0.5* ((sortedFrames at: 8) distance)/((sortedFrames at: 7) distance).
		(sortedFrames at: 7) enable: ogl index: 7 scaled: 1-distanceRatio.
		(sortedFrames at: 8) enable: ogl index: 8 scaled: distanceRatio.
	].

]

{ #category : #'ambient sound' }
TSpace >> startAmbientSound [
	ambientSound ifNotNil:[
		ambientSound isLoaded ifFalse:[^self].
		ambientSound resumePlaying].
]

{ #category : #'ambient sound' }
TSpace >> stopAmbientSound [
	ambientSound ifNotNil:[
		ambientSound isLoaded ifFalse:[^self].
		ambientSound pause].
]

{ #category : #'ambient sound' }
TSpace >> switchToAmbientSoundFrom: prevSpace [
	(self future: 1000.0) resumeAmbientSound.
	prevSpace pauseAmbientSound.
]

{ #category : #render }
TSpace >> testRayFrames: bs [

	rayFrames do:[ :rf | rf automatic ifTrue:[rf pick: bs.].].
]

{ #category : #render }
TSpace >> testRayFramesQuadTree: qt [
	testRays ifTrue:[ rayFrames do:[ :rf | (rf automatic and:[rf downRay]) ifTrue: [
		rf currentFrame: qt.
		qt quadPickFloor: rf location: rf globalPosition ].].].
]

{ #category : #accessing }
TSpace >> testRays [

	 ^ testRays.
]

{ #category : #accessing }
TSpace >> testRays: bool [
 " This is to turn off testing if we re-enter the same space. I should only test once. "
	testRays := bool.
]
