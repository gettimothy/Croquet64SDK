"
Croquet Harness is the minimal interface to the underlying support infrastructure. It is used to manage changes in screen real estate, and track events to vector to Croquet. 

userID - a unique TObjectID which identifies a particular user.
dispatcher -
controllers - collection of controllers that we have created that are connected to both the local and remote routers.
contactPoint - finds all of the local broadcasting routers via their own contectPoints.
formMgr - the default TFormManager. used to manage TForms.
cacheMgr - default TFileCachManager.
avatar - TAvatarUser
ogl - the OpenGL object, which is the interface to OpenGL.
viewPortal - the main viewing portal into the current space of interest
postcard - a TPostcard that is a reference for the rendered viewpoint.
bounds - the 2D bounds of the viewing space
systemOverlayPortal - overlay portal supporting the system overlay space
systemOverlay - system overlay space
systemIsland - the non-replicated Island containing the system overlay content
readyToRender - semaphore flag indicating that we can now render
renderProcess - a render process fork.
doRender - boolean indicating we can begin rendering
viewPoints - a listing of all the FarRe f viewpoints that are referenced by portals.
eventPointer - a TPointer used during rendering to determine user interactions with 3D objects.
event - a CroquetEvent object used to pass events to event processing objects inside of Croquet
yellowButtonPressed - boolean indicating yellow mouse button is pressed.
redButtonPressed - boolean indicating red mouse button is pressed.
overlays - array of overlay spaces passed to system to be rendered.
islandsByName - Dictionary used to look up Croquet Islands by their name.
islandsByID - Dictionary used to look up Croquet Islands by their ID.
enableIslandCache - enables checkpoint caching of Islands to disk.
snapshots - create image snapshots of current space.
windowData - holds a copy of a generic TWindow.

DAS
"
Class {
	#name : #CroquetHarness,
	#superclass : #Object,
	#instVars : [
		'myEventMap',
		'userID',
		'dispatcher',
		'controllers',
		'contactPoint',
		'formMgr',
		'cacheMgr',
		'avatar',
		'ogl',
		'viewPortal',
		'postcard',
		'bounds',
		'systemOverlayPortal',
		'systemOverlay',
		'systemIsland',
		'readyToRender',
		'renderProcess',
		'doRender',
		'viewpoints',
		'eventPointer',
		'event',
		'yellowButtonPressed',
		'redButtonPressed',
		'overlays',
		'islandsByName',
		'islandsByID',
		'enableIslandCache',
		'snapshots',
		'windowData',
		'task',
		'taskStack',
		'lastCameraTransform',
		'activeSpace',
		'allowControllerAliasing',
		'embeddedApps'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Harness'
}

{ #category : #'class initialization' }
CroquetHarness class >> cleanup [

3 timesRepeat:[
	Processor activeIsland flushGlobals.
	Transcript show:(TIsland allInstances do:[:i | i flushGlobals.]);cr. 
	Transcript show:(TFarRef allInstances do:[:fr | fr destroy]);cr.
	Transcript show:(CroquetHarness allInstances do:[:ch | ch destroy]);cr.
	Transcript show:(TAvatarUser allInstances do:[:au | au destroy]);cr.
	Transcript show:(TSimpleController allInstances do:[:sc | sc destroy]);cr.
	Transcript show:(ScriptMessageSend allInstances do:[:sms | sms terminateScript]);cr.
	Transcript show:(Smalltalk garbageCollect);cr.
]

]

{ #category : #'as yet unclassified' }
CroquetHarness class >> defaultBroadcaster [
	^'http://localhost:8080/broadcast'
]

{ #category : #'as yet unclassified' }
CroquetHarness class >> dispatcherAddress [
	^'127.0.0.1'
]

{ #category : #'class initialization' }
CroquetHarness class >> initialize [
	"CroquetHarness initialize"
	IslandArgumentCopier initialize.
	Smalltalk addToShutDownList: self.
]

{ #category : #'class initialization' }
CroquetHarness class >> shutDown: quitting [
	TFormManager default destroy.
	TFormManager default: nil.
]

{ #category : #render }
CroquetHarness >> aboutToRender [

	"This is an extension hook for subclasses.
      Called in each render cycle, after avatar/camera position update 
	 and just before the render: treewalk of the visible frame tree.
	 It is called during the locked-down phase of render,
	 so methods should be quick and may not change the replicated state.
	 (Originally used to update the avatar's OpenAL listener position
	 in the audio harness to match the avatar's current spatial position.)"

	self signal: #aboutToRender.
]

{ #category : #islands }
CroquetHarness >> activeIsland [
	"Answer the island we're currently on"
	^self activeSpace island
]

{ #category : #accessing }
CroquetHarness >> activeSpace [
	"Answer the space we're currently in"
	^self findViewpointByPostcard: (viewPortal get: #postcardLink).
]

{ #category : #accessing }
CroquetHarness >> addController: aController [
	aController cacheManager: cacheMgr.
	controllers add: aController.
	"self updateEmbeddedAppsIn: aController island."

]

{ #category : #islands }
CroquetHarness >> addIsland: isl postcard: pc [

	| key |
	(key := pc routerName) ifNotNil:[islandsByName at: key put: isl].
	(key := pc routerID) ifNotNil:[islandsByID at: key put: isl].

]

{ #category : #accessing }
CroquetHarness >> addOverlay: overlay [
	overlays := overlays copyWith: overlay.
]

{ #category : #accessing }
CroquetHarness >> allowControllerAliasing [
	^allowControllerAliasing
]

{ #category : #accessing }
CroquetHarness >> allowControllerAliasing: aBool [
	allowControllerAliasing := aBool
]

{ #category : #accessing }
CroquetHarness >> avatar [
	^avatar
]

{ #category : #accessing }
CroquetHarness >> avatar: aTAvatarUser [
	avatar := aTAvatarUser.
	avatar userID: userID.
]

{ #category : #render }
CroquetHarness >> bounds [
	^bounds
]

{ #category : #render }
CroquetHarness >> bounds: bnds [
	

	| xform |

	ogl ifNil:[
		ogl := OpenGL newIn: bnds. 	
		ogl ifNil: [self error: 'Cannot initialize OpenGL.' ].
		ogl harness: self.
		ogl formManager: TFormManager default.
	] ifNotNil:[ 
		xform := ogl camera ifNotNil: [ogl camera localTransform.].
		ogl := ogl bufferRect: bnds. 
	].

	bounds := bnds  translateBy: bnds origin negated.
	ogl camera: TCamera new.
	ogl avatar: avatar.
	ogl camera bounds: bounds.
	xform ifNotNil:[ ogl camera localTransform: xform.].
	ogl camera initFrustum: ogl.
	eventPointer parent: ogl camera.
	viewPortal ifNotNil:[viewPortal send:[ :vp | vp bounds: bounds.]].
	systemOverlayPortal ifNotNil:[systemOverlayPortal send:[ :so | (so resolveViewpoint:ogl) send:[ :spc | spc bounds: bounds.].].].

]

{ #category : #render }
CroquetHarness >> bounds: bnds subBounds: sbnds [
	
	| sbounds |
	ogl ifNil:[
		ogl := OpenGL newIn: bnds. 	
		ogl harness: self.
		ogl formManager: TFormManager default.
	] ifNotNil:[ ogl := ogl bufferRect: bnds. ].

	bounds := bnds  translateBy: bnds origin negated.
	sbounds := sbnds  translateBy: sbnds origin negated.
	ogl camera: TCamera new.
	ogl avatar: avatar.
	ogl camera bounds: bounds.
	ogl camera subBounds: sbounds.
	ogl camera initFrustum: ogl.
	eventPointer parent: ogl camera.
	viewPortal ifNotNil:[viewPortal send:[ :vp | vp bounds: bounds.]].
	systemOverlayPortal ifNotNil:[systemOverlayPortal send:[ :so | (so resolveViewpoint:ogl) send:[ :spc | spc bounds: bounds.].].].
]

{ #category : #accessing }
CroquetHarness >> cacheDirectory [
	| fd |
	fd := FileDirectory default directoryNamed: 'cache'.
	fd assureExistence.
	^fd
]

{ #category : #accessing }
CroquetHarness >> cacheManager [
	^cacheMgr
]

{ #category : #accessing }
CroquetHarness >> cacheManager: aCacheManager [
	cacheMgr := aCacheManager
]

{ #category : #accessing }
CroquetHarness >> camera [
	^ogl camera
]

{ #category : #accessing }
CroquetHarness >> contactPoint [
	^contactPoint
]

{ #category : #accessing }
CroquetHarness >> contactsByID [
	^contactPoint contactsByID
]

{ #category : #accessing }
CroquetHarness >> contactsByName [
	^contactPoint contactsByName
]

{ #category : #accessing }
CroquetHarness >> controllers [
	^controllers
]

{ #category : #initialize }
CroquetHarness >> createIsland: islandClass named: aString [
	"Create a new island. islandClass must be a class that is used to generate the contents of the TIsland. aString is a name for the router/island that allows another user to identify it. aBlock is executed upon completion and existence of the island. This is used to do additional setup with the island."
	| p router controller id|
	id := islandClass islandID.

	"if a controller for this island has already been registered, just use that"
	allowControllerAliasing ifTrue:[
		controller := controllers detect:[:cc| cc sessionID = id and:[cc island == nil]] ifNone:[nil].
		controller ifNotNil:[^self createIsland: islandClass named: aString using: controller].
	].

	"Create the dispatcher for any local islands we'd like to host the router for"
	dispatcher ifNil:[
		dispatcher := TExampleDispatcher new.
		dispatcher listenOn: 0. "wildcard port"
		dispatcher autoCreate: false.
	].
	"@@@@ FIXME: This is clearly not the way to do it @@@@"
	router := TSimpleRouter new.
	false ifTrue:[router log: Transcript].
	router addUserName: 'foo' password: 'bar'.
	dispatcher addRouter: router id: id.
	
	contactPoint ifNil:[
		contactPoint := TContactPointWS new.
		contactPoint hostName: self class defaultBroadcaster.
		contactPoint start.
		].
	
	contactPoint addBroadcast:(TContact new 
		address: (NetNameResolver addressForName: self class dispatcherAddress) "dispatcher address" 		port: dispatcher port 
		id: id name: aString).

	"Create the controller"
	controller := TSimpleController new.
	controller connectTo: dispatcher address port: dispatcher port sessionID: id.
	self addController: controller.
	p := controller login: 'foo' password: 'bar'.
	p wait. "not good style but easier for the setup"
	p := controller join.			"receive messages"
	p wait. "see above"
	controller backDoor: (dispatcher routers at: id).
	^self createIsland: islandClass named: aString using: controller
]

{ #category : #initialize }
CroquetHarness >> createIsland: islandClass named: aString using: controller [
	"Create a new island. islandClass must be a class that is used to generate the contents of the TIsland. aString is a name for the router/island that allows another user to identify it. controller is the controller to use for the island"
	| island id fileName file data sync p |
	id := islandClass islandID.
	controller heartbeat: 20.
	controller beServer.	"act as server"

	"Decide whether we need to recreate the island"
	self enableIslandCache ifTrue:[
		fileName := islandClass name,'.c3d'.
		file := [self cacheDirectory readOnlyFileNamed: fileName] 
			on: FileDoesNotExistException 
			do:[:ex| ex return: nil].
		file ifNotNil:[
			"Load island from file"
			file binary.
			[data := file contents] ensure:[file close].
			island := [controller restore: data] on: Error do:[:ex|
				(UIManager default 
					chooseFrom: #('Ignore' 'Debug') 
					title: 'Could not load ', fileName,':\' withCRs, ex description) = 2
						ifTrue:[Processor activeProcess debug: ex signalerContext 
									title: ex description  full: true].
				ex return: nil.
			].
			island ifNotNil:[
				"Ask the controller to update the router's time stamp"
				p := controller routerStamp: (island get: #time).
				p wait. "until the new time base is in effect"
			].
		].
	].
	island ifNotNil:[controller island: island].
	island ifNil:[
		"Create a new island"
		island := controller newIsland. "Create a new island handled by the controller"
		"the island must have the same id/name as the router to generate postcards"
		island future id: id name: aString. 
		sync := island future new: islandClass.
		self enableIslandCache ifTrue:[
			sync wait.
			"Make sure we don't interfere with render - render may hold a lock on the island which will not get released since this is the main thread being expected to signal readyToRender. Therefore we signal readyToRender right here to force it to render if a render operation was pending (if not, we fall right through this code)."
			readyToRender signal.
			readyToRender wait.
			data := controller snapshot.
			file := self cacheDirectory forceNewFileNamed: fileName.
			file binary.
			[file nextPutAll: data] ensure:[file close].
		].
	].
	"self updateEmbeddedAppsIn: island."
	islandsByName at: aString put: island.
	islandsByID at: id put: island.

	^island
]

{ #category : #initialize }
CroquetHarness >> destroy [

	"embeddedApps do:[:app| app destroy]."
	ogl ifNotNil:[ogl destroy].
	ogl := nil.
	controllers ifNotNil:[
		controllers do:[:each| each destroy. ].
	].
	controllers := nil.
	contactPoint ifNotNil:[contactPoint destroy].
	dispatcher ifNotNil:[dispatcher destroy].
]

{ #category : #accessing }
CroquetHarness >> dispatcher [
	^dispatcher
]

{ #category : #accessing }
CroquetHarness >> dispatcher: aDispatcher [
	dispatcher := aDispatcher
]

{ #category : #render }
CroquetHarness >> doRender [

	^ doRender.
]

{ #category : #'event handling' }
CroquetHarness >> dropFile: aFile [
	"Handle a file dropped via the OS"
	| form |
	form := Form fromBinaryStream: aFile.
	^self dropForm: form
]

{ #category : #'event handling' }
CroquetHarness >> dropForm: aForm [
	"Drop aForm in front of the camera"
	| space island txtr tform aPosition size mat wnd |
	size := aForm extent * 0.01.
	"Grab both space and island"
	space := self activeSpace.
	island := self activeIsland.
	tform := island future new: TForm.
	tform future initialize: nil form: aForm mipmap: true shrinkFit: true extension: nil.
	txtr := island future new: TTexture.
	txtr future initializeWithTForm: tform.
	txtr future aspect: size y / size x asFloat. 
	txtr future extent: size.

	mat := island future new: TMaterial.
	mat future ambientColor: #(1 1 1 0.99) asFloatArray.
	mat future diffuseColor: #(1 1 1 0.99) asFloatArray.
	mat future emissiveColor: #(1 1 1 0.99) asFloatArray.

	txtr future material: mat.

	aPosition := avatar translation - (avatar lookAt * 10).
	wnd := self makeWindow.
	wnd future contents: txtr.
	wnd future translation: aPosition.
	wnd future rotationAroundY: avatar yaw.
	space future addChild: wnd.

]

{ #category : #'embedded apps' }
CroquetHarness >> embeddedApps [
	^embeddedApps
]

{ #category : #'embedded apps' }
CroquetHarness >> embeddedApps: aCollection [
	embeddedApps := aCollection
]

{ #category : #islands }
CroquetHarness >> enableIslandCache [
	^enableIslandCache
]

{ #category : #islands }
CroquetHarness >> enableIslandCache: aBool [
	enableIslandCache := aBool.
]

{ #category : #accessing }
CroquetHarness >> eventPointer [

	^ eventPointer.
]

{ #category : #islands }
CroquetHarness >> findContactByPostcard: pc [
	| contact |

	contactPoint ifNil:[
		contactPoint := TContactPointWS new.
		contactPoint hostName: self class defaultBroadcaster.
		contactPoint start.
		].
	pc routerAddress ifNil:["indicates that this is a LAN contact"
		"Grab most recent contact"
		pc routerID ifNotNil:["first by ID"
			contact := contactPoint contactsByID at: pc routerID ifAbsent:[nil].
		].
		contact ifNil:["then by name"
			contact := contactPoint contactsByName at: pc routerName ifAbsent:[nil].
		].
		contact ifNil:[^nil]. "still waiting for a contact"

		contact setupContact.
		self addController: contact controller.
		self addIsland: contact controller island postcard: pc.
		^ contact controller island.
	] ifNotNil:[
		"go out and find the contact on the WAN"
	].
	^ nil.
]

{ #category : #accessing }
CroquetHarness >> findController: aBlock [
	"Find a controller matching the given block"
	^controllers detect: aBlock ifNone:[nil].
]

{ #category : #islands }
CroquetHarness >> findIslandByPostcard: pc [
	| island |

	island := islandsByID at: pc routerID ifAbsent:[nil].
	island ifNil:[island := islandsByName at: pc routerName ifAbsent:[nil]].
	^ island.
]

{ #category : #islands }
CroquetHarness >> findViewpointByPostcard: pc [

	| island rval |
	"Find the island"
	island := self findIslandByPostcard: pc.
	island ifNil:["if not here, try to find it on the net"
		postcard := pc copy.
		^nil].
	"Try to resolve by viewpoint ID"
	pc viewpointID ifNotNil:[
		rval := island send:[ :isl | isl lookup: pc viewpointID].
		rval ifNotNil:[^rval asFarRef].
	].
	"Otherwise use viewpoint name"
	rval := island send:[ :isl | isl at: pc viewpointName].
	^ rval ifNotNil:[rval asFarRef].

]

{ #category : #accessing }
CroquetHarness >> formManager [
	^formMgr
]

{ #category : #accessing }
CroquetHarness >> gotoSnapshot: snap [
	| pc sp tfm vp |
	pc := snap postcard.
	pc ifNil:[
		sp := snap space.
		tfm := snap globalTransform.
	] ifNotNil:[
		vp := self findViewpointByPostcard: pc.
		sp := (vp get: #root) ifNil:[^nil].
		tfm := vp get: #globalMatrixOut.
	].
	avatar newTransform: tfm.
	avatar newPostcard: (sp get: #postcard).
]

{ #category : #initialize }
CroquetHarness >> initialize [
	| seed |
	"Not really needed but a good thing to do for sanity checks and testing"
	FileDirectory addCroquetMimeTypes.
	"Make sure the current island's random is properly seeded"
	seed := ByteArray new: 128.
	(TCryptoRandom gatherEntropy: seed) ifFalse:[
		"Raise a warning about the poor quality of entropy"
		self inform: ' 
WARNING: SECURITY PROBLEM DETECTED!
 
This platform (', Smalltalk platformName, ') appears to have no good source
of entropy available. Since this DRAMATICALLY lowers the
quality of encryption we recommend bugging the platform
maintainer to work with the Croquet team to fix this problem.
 '.
	].
	Island default randomStream seedVector: seed.
	formMgr := self initializeFormManager.
	cacheMgr := formMgr cacheManager. "share it"
	enableIslandCache := false.
	controllers := OrderedCollection new.
	islandsByName := Dictionary new.
	islandsByID := Dictionary new.
	doRender := false.
	readyToRender := Semaphore new.
	overlays := #().
	eventPointer := TPointer new.
	redButtonPressed := false.
	yellowButtonPressed := false.
	snapshots := OrderedCollection new.
	userID := (TObjectID for: 'User').
	event := CroquetEvent new.
	event userID: userID.
	allowControllerAliasing := false.
	self initializeAvatar.
	self setupLocal.
	task := TTaskMain new.
	task harness: self.
	embeddedApps := Dictionary new.
]

{ #category : #initialize }
CroquetHarness >> initializeAvatar [
	avatar := TAvatarUser new.
	avatar userID: userID.
	avatar harness: self.
	avatar snapshots: snapshots.
	avatar loadAvatar: 'Content/Avatars/WhiteRabbit.mdl'.

]

{ #category : #initialize }
CroquetHarness >> initializeFormManager [
	"Initialize the form manager. Subclasses may override this method to provide other form managers."
	TFormManager default destroy.
	TFormManager default: nil.
	^TFormManager default.

]

{ #category : #'event handling' }
CroquetHarness >> keyDown: anEvent [

	event timeStamp: anEvent timeStamp.
	event buttons: anEvent buttons.
	event keyValue: anEvent keyValue.
	event avatar: avatar replica.
	event shiftPressed: anEvent shiftPressed.
	event controlKeyPressed: anEvent controlKeyPressed.
	event selection: eventPointer selection.
"if we are pointing to something then send the event to that, otherwise send to avatar"

	eventPointer selectedTarget ifNotNil:[
		(task doKeyDown: event)ifTrue:[ ^ self. ].
	].

	avatar keyDown: event.	
]

{ #category : #'event handling' }
CroquetHarness >> keyStroke: anEvent [

	| controlWasPressed shiftWasPressed |
	"XXXX: FIXME: Use the control and shift key bit from the last event to make 
	scroll wheel events work correctly with those keys."
	shiftWasPressed := event shiftPressed.
	controlWasPressed := event controlKeyPressed.
		event buttons: anEvent buttons.
		event keyValue: anEvent keyValue.
		event avatar: avatar replica.
		event selection: eventPointer selection.
	event controlKeyPressed: controlWasPressed.
	event shiftPressed: shiftWasPressed.
"if we are pointing to something then send the event to that, otherwise send to avatar"

	eventPointer selectedTarget ifNotNil:[
		(task doKeyStroke: event)ifTrue:[^ self.].
	].

	avatar keyStroke: event.	
]

{ #category : #'event handling' }
CroquetHarness >> keyUp: anEvent [

	event timeStamp: anEvent timeStamp.
	event buttons: anEvent buttons.
	event keyValue: anEvent keyValue.
	event avatar: avatar replica.
	event shiftPressed: anEvent shiftPressed.
	event controlKeyPressed: anEvent controlKeyPressed.

"if we are pointing to something then send the event to that, otherwise send to avatar"

	eventPointer selectedTarget ifNotNil:[
		(task doKeyUp: event) ifTrue:[ ^ self. ].
	].

	avatar keyUp: event.

	
]

{ #category : #initialize }
CroquetHarness >> loadFrame: fileName orCreate: aClass [
	"Try to load the dungeon from cache"
	| file island portal reader info label bar |
	info := 'Loading ', fileName.
	label := StringMorph new contents: info.
"	self addMorphFront: label."
"	label position: self position."
	bar := [:aString| label contents: aString. World doOneCycleNow].

	file := [FileStream readOnlyFileNamed: fileName] 
			on: FileDoesNotExistException 
			do:[:ex| ex return: nil].
	file ifNotNil:[
		[
			reader := TIslandReader new.
			reader progressBar: bar.
			reader defaultInfo: info.
			island := [reader readObjectFrom: file] 
				on: Error do:[:ex| ex return: nil].
			island ifNotNil:[
				portal := island portal. 	
			].
		] ensure:[file close].
	].
	portal ifNil:["no cached version - recreate from scratch"
		island := TIsland new.
		island scheduler: (island new: ScriptScheduler).
		island name: aClass name.
		portal := island new: aClass.
		island portal: portal.
		file := FileStream forceNewFileNamed: fileName.
		[	
			self saveIsland: island on: file. 
		] ensure:[
			file close.
		].
	].
	label delete.
	^portal.
]

{ #category : #accessing }
CroquetHarness >> makeSnapshot [
	"Make a snapshot at the current location."
	^self makeSnapshot: self activeSpace angle: avatar yaw translation: avatar translation
]

{ #category : #accessing }
CroquetHarness >> makeSnapshot: space angle: yval translation: t [
	| trans snapshot |
	trans := Matrix4x4 identity.
	trans rotationAroundY: yval.
	trans translation: t.
	snapshot := TSnapshot new space: space transform: trans.
	snapshots add: snapshot.
]

{ #category : #messages }
CroquetHarness >> makeWindow [
	windowData ifNil:[windowData := TIslandCopier new export: TWindow new].
	^TIslandCopier new import: windowData to: self activeSpace island.
]

{ #category : #'event handling' }
CroquetHarness >> mouseDown: evt [

	event timeStamp: evt timeStamp.
	event shiftPressed: evt shiftPressed.
	event controlKeyPressed: evt controlKeyPressed.
" test for moving "
	(evt controlKeyPressed not and:[evt yellowButtonChanged]) ifTrue:[ 
		yellowButtonPressed := true.
		avatar mouseDown: evt.
	].
" test for object selection "
	evt redButtonChanged ifTrue:[
		avatar updateCamera: ogl camera.
		lastCameraTransform:= ogl camera globalTransform copy.
		redButtonPressed := true.
		eventPointer pointerDown: true.
		self pointerXY: evt position.
		event buttons: evt buttons.
		event keyValue: 0.
		event avatar: avatar replica.
		event camera: ogl camera.
		event selection: eventPointer selection.
		task doPointerDown: event.
	].


]

{ #category : #'event handling' }
CroquetHarness >> mouseMove: evt [

	|  newCameraTransform |
	self pointerXY: evt position.
	event timeStamp: evt timeStamp.
	event shiftPressed: evt shiftPressed.
	event controlKeyPressed: evt controlKeyPressed.
	yellowButtonPressed ifTrue:[
		avatar mouseMove: evt.
	].

	redButtonPressed ifTrue:[
		eventPointer pointerDown ifTrue: [
			avatar updateCamera: ogl camera.
			newCameraTransform := ogl camera globalTransform copy.
			eventPointer selectedRayTransform: eventPointer localTransform.
			eventPointer isOverlay ifFalse:[
				eventPointer selectedCameraTransform ifNotNil:[
					eventPointer selectedCameraTransform: lastCameraTransform orthoNormInverse * 					newCameraTransform * eventPointer selectedCameraTransform.
				]
			].
			lastCameraTransform := newCameraTransform.
"			eventPointer selectedCameraTransform: ogl camera globalTransform copy."
			avatar laserControl:  eventPointer redButton: redButtonPressed.

			event buttons: evt buttons.
			event shiftPressed: evt shiftPressed.
			event keyValue: 0.
			event camera: ogl camera.
			event avatar: avatar replica.
			event selection: eventPointer selection.

			task doPointerMove: event.
		].
	].
]

{ #category : #'event handling' }
CroquetHarness >> mouseUp: evt [

	event timeStamp: evt timeStamp.
	event shiftPressed: evt shiftPressed.
	event controlKeyPressed: evt controlKeyPressed.
	evt yellowButtonChanged ifTrue:[
		yellowButtonPressed := false.
		avatar mouseUp: evt.
	].
	evt redButtonChanged ifTrue:[
		eventPointer pointerDown ifTrue:[
			eventPointer pointerDown: false.
			(eventPointer selectedEventMask anyMask:TFrame eventPointerDown) ifTrue:[
				avatar laserControl:  eventPointer redButton: false.
				event buttons: evt buttons.
				event shiftPressed: evt shiftPressed.
				event keyValue: 0.
				event avatar: avatar replica.
				event selection: eventPointer selection.
				event camera: ogl camera.
				task doPointerUp: event.
"after a #doPointerUp: we sent a #doPointerLeave: and force a pointer reset. This allows others to grab the object"
				task doPointerLeave: event.
				eventPointer resetTotal.
			].
		].
		redButtonPressed := false.
	].

]

{ #category : #private }
CroquetHarness >> myEventMap [
	^myEventMap
]

{ #category : #private }
CroquetHarness >> myEventMap: aMap [
	myEventMap := aMap
]

{ #category : #accessing }
CroquetHarness >> ogl [
	^ogl
]

{ #category : #'event handling' }
CroquetHarness >> pointerXY: pxy [

	ogl ifNil:[^self].
	eventPointer localTransform: (ogl camera pointerXY: pxy).
	avatar speedControl: (bounds center - pxy) / (bounds extent * 0.5) 
			pointer:  eventPointer redButton: redButtonPressed.

]

{ #category : #accessing }
CroquetHarness >> popTask [

	task := taskStack removeLast.

]

{ #category : #accessing }
CroquetHarness >> pushTask: newTask [

	taskStack ifNil:[taskStack := OrderedCollection new.].
	taskStack add: task.
	task := newTask.
]

{ #category : #accessing }
CroquetHarness >> removeController: aController [
	controllers remove: aController ifAbsent:[].
]

{ #category : #render }
CroquetHarness >> render [
	doRender ifFalse:[^nil].
	ogl ifNil:[^nil].
	ogl forcePick: (ogl forcePick or:[task forcePick]).
	renderProcess ifNotNil:[^readyToRender signal]. "avoid recursive calls"
	readyToRender initSignals.
	renderProcess := self fork: #renderProcess at: Processor activePriority+1. 
	readyToRender signal.
	readyToRender waitTimeoutMSecs: 1000. "at most one sec"
	ogl forcePick: false.

]

{ #category : #render }
CroquetHarness >> renderProcess [
	doRender ifFalse:[
		readyToRender signal.
		^renderProcess := nil.
	].
	[self renderWorld] ensure:[
		readyToRender signal.
		renderProcess := nil.
	].
]

{ #category : #render }
CroquetHarness >> renderSnapshot: snapshot [
	"Update the snapshot"
	| delta sp pc tfm vp |
	pc := snapshot postcard.
	pc ifNil:[
		sp := snapshot space.
		sp isResolved ifFalse:[^nil]. "don't even try"
		tfm := snapshot globalTransform.
	] ifNotNil:[
		vp := self findViewpointByPostcard: pc.
		vp isResolved ifFalse:[^nil].
		sp := (vp get: #root) ifNil:[^nil].
		tfm := vp get: #globalMatrixOut.
	].
	ogl camera: TCamera new.
	ogl camera bounds: snapshot bounds.
	ogl camera initFrustum: ogl.
	ogl camera localTransform: tfm.
	sp renderView: ogl overlay: #().
	ogl camera killFrame: true.
	delta := bounds height - snapshot bounds height.
	snapshot form: (ogl screenShot: (ogl camera bounds translateBy: 0 @ delta)).
]

{ #category : #render }
CroquetHarness >> renderWorld [
	| mutexSet oldCam randomList |

	avatar newPostcard  ifNil:[
		"@@@@ FIXME: This is screwed up - we should really know which space we're in @@@@"
		avatar currentSpace == self activeSpace
			ifFalse:[
				avatar addToNewSpace: self activeSpace.
				avatar updateCamera: ogl camera.
			].
	] ifNotNil:[
		avatar addToNewSpace: (avatar newPostcard resolveViewpoint:ogl).
"@@@@ FIXME: This is screwed up, too - the following should use a proper future send not an immediate #send:. @@@@"
		viewPortal send:[ :vp | vp postcardLink: avatar newPostcard.].
		avatar newPostcard:nil.
		avatar updateCamera: ogl camera.
	"	ogl camera localTransform: avatar globalTransform."
	].

	"We use activeSpace (the instance variable) only as memory
	 to detect space transitions. If activeSpace has changed, signal the event."

	(activeSpace ~= self activeSpace) ifTrue: [
		activeSpace := self activeSpace.
		self signal: #activeSpaceChanged with: activeSpace.
	].

	mutexSet := TMutexSet withAll: (controllers collect:[:cc| cc mutex]).
	mutexSet critical:[
		readyToRender wait.
		"Temporarily, force any attempt to creat OIDs to fail"
		randomList := (controllers select:[:cc| cc island notNil]) 
			collect:[:cc| cc island -> (cc island get: #randomStream)].
		randomList do:[:a| a key send:[:x| x randomStream: nil]].
		ogl ifNotNil:[
			formMgr updateList: ogl.
			avatar updateCamera: ogl camera.
			avatar driveStep.
			self aboutToRender.
			ogl makeCurrent.
			ogl glLoadIdentity.
			event avatar: avatar replica.
			event camera: ogl camera.
			eventPointer resetSelected: event.
			ogl eventPointer: eventPointer.
			(redButtonPressed and:[task noPickWhileDown])ifTrue:[
				eventPointer selection target ifNotNil:[
					eventPointer selectedRayTransform: eventPointer localTransform.
					eventPointer selection target send:[ :tgt | tgt pickSelf: ogl .].
				].
				ogl eventPointer: nil.
			].
			viewPortal send:[ :vp | vp renderView: ogl with:{systemOverlayPortal}.].
			overlays do:[:each| each renderOverlay: ogl].
			ogl swapBuffers.
			"render snapshots"
			oldCam := ogl camera.
			snapshots do:[:snap| 
				snap update ifTrue:[self renderSnapshot: snap]].
			ogl camera: oldCam.
			ogl camera initFrustum: ogl.
		].
		randomList do:[:a| a key send:[:x| x randomStream: a value]].
	 ].
	ogl eventPointer: eventPointer.

]

{ #category : #islands }
CroquetHarness >> saveIsland: island on: file [
	| writer |
	writer := TIslandWriter new.

	"Prepare the project for saving"
	island portal signal: #shutDownIsland with: false.
	island scheduler run.
	"Checkpoint project"
	Cursor wait showWhile:[
		[writer snapshot: island] ensure:[
			"Start the project again"
			island project signal: #startUpProject with: false.
		].
	].
	writer failed ifTrue:[^self inform: 'Checkpoint failed'].
	Cursor write showWhile:[writer saveObjectOn: file].
	island croquet: self.

]

{ #category : #initialize }
CroquetHarness >> setupLocal [
	| localController sop |

	localController := TLocalController new.
	localController join. 	"request messages"
	localController heartbeat: 20.
	self addController: localController.
	systemIsland := localController newIsland.

	"make a portal inside the local island"
	viewPortal := systemIsland future new: TPortal.
	systemIsland future at: #portal put: viewPortal.

	"make system overlay inside the local island"
	systemOverlay := systemIsland future new: TSystemSpace.
	systemOverlayPortal := systemIsland future new: TPortal.
	sop := systemOverlay future postcard.

	sop whenResolved:[
		
		systemOverlayPortal future postcardLink: sop value.
		self addIsland: systemIsland postcard: sop value.
	].
"	island future at: #systemOverlay put: systemOverlay."
	postcard := TPostcard new routerAddress: nil "don't know what it is"
				id: nil "don't know what it is"
				name: 'Master' 
				viewpointName: #masterSpace.
	viewPortal future postcardLink: postcard.
]

{ #category : #initialize }
CroquetHarness >> setupMaster [
	| space sync island portal spc pc rportal rpc portal3D rspace rspc rIsland |

	island := self createIsland: SimpleWorld named: 'Master'.

	space := island future at: #masterSpace.
	portal := island future at:#portal1.
	portal3D := island future at:#portal3D.
	spc := space future postcard.
	pc := portal future postcard.
	
	spc whenResolved:[
		self addIsland: island postcard: spc value.
		


	rIsland := self createIsland: RecurseWorld named: 'Recurse'.
	rspace := rIsland future at: #recurseSpace.
	rspc := rspace future postcard.
	
	rportal := rIsland future at: #portal1.
	
	rpc := rportal future postcard.

	pc whenResolved:[
		rpc whenResolved:[
			self addIsland: rIsland postcard: rpc value.
			portal future postcardLink: rpc value.
			rportal future postcardLink: pc value.
		].
	].

	rspc whenResolved:[
		portal3D future postcardLink: rspc value.
	].



	sync := viewPortal future postcardLink: spc value.
		sync whenResolved:[doRender := true]. "ready to render"

	]

]

{ #category : #accessing }
CroquetHarness >> snapshots [
	^snapshots
]

{ #category : #accessing }
CroquetHarness >> snapshots: aCollection [
	snapshots := aCollection.
]

{ #category : #render }
CroquetHarness >> startRender [
	"Start rendering"
	doRender := true.
]

{ #category : #messages }
CroquetHarness >> step [
	| island |

	postcard ifNotNil:[

		island := self findIslandByPostcard: postcard.
		island ifNil:[island := self findContactByPostcard: postcard.].
		island ifNotNil:[
			postcard := nil.
			doRender ifFalse:[self startRender].
		].
	].

	"Yield the processor to the O.S. at least once per frame;
	 this allows background processes (e.g. Gecko) to get at least a few cycles."
	ProcessorScheduler relinquishProcessorForMicroseconds:1000.

	renderProcess ifNil:[
		controllers do:[:each| each critical:[each processMessages]].
	].

	(Smalltalk platformName = 'Win32') ifTrue: [
		ProcessorScheduler relinquishProcessorForMicroseconds: 1000.
	].
	formMgr step.
	avatar updateUser.

]

{ #category : #render }
CroquetHarness >> stopRender [
	"Stop rendering"
	doRender := false.
]

{ #category : #accessing }
CroquetHarness >> systemIsland [

	^ systemIsland.
]

{ #category : #accessing }
CroquetHarness >> systemOverlay [

	^ systemOverlay.
]

{ #category : #accessing }
CroquetHarness >> updateCamera [

	avatar updateCamera: ogl camera.

]

{ #category : #'embedded apps' }
CroquetHarness >> updateEmbeddedApp: appRef [
	| appName appClass appID app |
	appID := appRef get: #appID.
	(self embeddedApps includesKey: appID) ifTrue:[^self]. "app already exists"
	appName := appRef get: #appName.
	appClass := TEmbeddedApp appNamed: appName.
	Transcript cr; show: 'Instantiating new ', appName asString, ' (', appClass name, ')'.
	appClass ifNotNil:[
		app := appClass instantiateEmbeddedApp: appRef.
	].
	app ifNil:[
		Transcript cr; show: 'WARNING: No app created for ', appName asString.
	] ifNotNil:[
		app userID: userID.
		self embeddedApps at: appID put: app
	].

]

{ #category : #'embedded apps' }
CroquetHarness >> updateEmbeddedAppsIn: anIsland [
	"Update the embedded apps in the given island"
	| apps |
	anIsland ifNil:[^nil].
	"Transcript cr; show: 'Embedded app update request for ', anIsland."
	apps := anIsland future at: #embeddedApps.
	apps whenResolved:[
		"Transcript cr; show: 'Embedded apps: ', apps value."
		apps value ifNotNil:[apps value do:[:appRef| self updateEmbeddedApp: appRef]].
	].
	self runScript: #updateEmbeddedAppsIn: when:{anIsland. #updateEmbeddedApps}.
]

{ #category : #accessing }
CroquetHarness >> viewPortal [
	^viewPortal
]
