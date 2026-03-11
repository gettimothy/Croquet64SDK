"
(c) 2006 Qwaq Inc. WARNING: TMorphicWorld is intrinsically broken since Morphic does not provide proper synchronization mechanisms. The sole purpose of this class is to support a few demos from way back that haven't been converted to proper (replicated) Tweak variants.

Merged in KAT demo functionality -- JRD
"
Class {
	#name : #TMorphicWorld,
	#superclass : #TEmbeddableApp,
	#instVars : [
		'world',
		'hands',
		'updating',
		'morph'
	],
	#pools : [
		'EventSensorConstants'
	],
	#category : #'Croquet-Embed-Morphic'
}

{ #category : #'class initialization' }
TMorphicWorld class >> initialize [
	"THelloWorldApp initialize"
	TEmbeddedApp registerApp: self.
]

{ #category : #update }
TMorphicWorld >> canvasForm [

	"Adapter for the TWorldCanvas protocol."
	^ self displayForm
]

{ #category : #initialize }
TMorphicWorld >> destroy [

	morph ifNotNil:[morph delete. morph := nil].
	world ifNotNil: [
		"Transcript cr; show: 'Embedded morphic application closed.'."
		world delete.
		world := nil.
		hands := nil.
	].
	super destroy.
]

{ #category : #initialize }
TMorphicWorld >> initialize [
	super initialize.
	updating := false. "Asynchronous loading could cause this to be referenced before otherwise set."
]

{ #category : #initialize }
TMorphicWorld >> makeFlash: uri [
	| player |
	player := (FlashMorphReader on: (FileStream readOnlyFileNamed: 
			(FileDirectory pathFromURI: uri))) processFile.
	player useTimeSync: false.
	player color: Color transparent.
	player startPlaying.
	player lock.
	self makeWorld: player.
]

{ #category : #initialize }
TMorphicWorld >> makeHTMLEditor: uri [

	"Demo support: open a Scamper instance,
	 revealing only its content window,
	 to serve as an editor for an HTML-coded text file.

	Usage is:   
		TEmbeddedApp name: #TMorphicWorld
						extent: xPixels@yPixels
						data: { #makeHTMLEditor: . 'local/path/to/file.html' }.

	"

	| class scamper absUrl window page |
	class := Smalltalk at: #Scamper ifAbsent: [
		^ nil.
	].

	scamper := class new.
	window := scamper morphicWindow.
	self makeWorld: window.
	page := window findA:WebPageMorph.
	world addMorphFront: page.
	page bounds: world bounds.
	window visible: false.

	absUrl := uri.
	(uri beginsWith: 'http://') ifFalse: [
		absUrl := (FileDirectory default url, uri).
	].
	scamper jumpToUrl: absUrl asUrl.

	^ scamper
	
]

{ #category : #initialize }
TMorphicWorld >> makeMorph: morphClass [
	| morph |
	morphClass ifNotNil:[
		morph := morphClass new.
		(morph respondsTo: #embeddedApp:) ifTrue:[morph embeddedApp: app].
	].
	^self makeWorld: morph
]

{ #category : #initialize }
TMorphicWorld >> makeMovie: uri [
	| morph |
	morph := TMpegDisplayMorph new.
	morph openFileNamed: (FileDirectory default pathFromURI: uri).
	self makeWorld: morph.
]

{ #category : #initialize }
TMorphicWorld >> makeMovieFromURI: uri [
	| morph |
	morph := TMpegDisplayMorph new.
	morph openFileNamed: uri.
	self makeWorld: morph.
]

{ #category : #initialize }
TMorphicWorld >> makeProjectLink: projName [
	| project |
	project := Project named: projName.
	world := project world.
	world borderWidth: 0.
	world color: Color white.
	world beWorldForProject: nil.
	world viewBox: world bounds.
	world canvas: (TWorldCanvas on: self).
	world hands do:[:h| world removeHand: h].
	world addHand: THandMorph new.

	"This is VERY useful for debugging events"
	false ifTrue:[world makeNewDrawing: nil at: world bounds center].
	hands := WeakKeyDictionary new.
	updating := false.

]

{ #category : #initialize }
TMorphicWorld >> makeRFB: passwordString address: addressString port: port [
	| client sysWindow |
	client := XrfbClient stickyNew: 16.
	client address: addressString port: port password: passwordString.
 	sysWindow := client systemWindow.
	self makeWorld: sysWindow.
	sysWindow bounds: (Rectangle origin: 0@0 "-20@-20" corner: extent "+ (20@40)").  "Yuck"

]

{ #category : #initialize }
TMorphicWorld >> makeWorld: aMorph [
	morph := aMorph.
	world := PasteUpMorph newBounds: (0@0 extent: extent).
	world borderWidth: 0.
	world color: Color white.
	world beWorldForProject: nil.
	world viewBox: world bounds.
	world canvas: (TWorldCanvas on: self).
	world hands do:[:h| world removeHand: h].
	world addHand: THandMorph new.
	aMorph ifNotNil:[world addMorphCentered: aMorph].

	"This is VERY useful for debugging events"
	false ifTrue:[world makeNewDrawing: nil at: world bounds center].
	hands := WeakKeyDictionary new.
	updating := false.

]

{ #category : #initialize }
TMorphicWorld >> makeXrfb: uri id: id [
	| morph |
	morph := XrfbClient url: uri objectID:  id.
 	self makeWorld: morph.

	"This kludge does two things:
	1. Makes the dimensions of the rfb window (in morphic space) within the client match
	the dimensions provided by the server (800x600).
	2. Shows us only that rfb window, without the morphic title bar or the client scrolls 
	(which would never be used because the rfb window is 1:1 with what the server is 
	providing).
	"
	morph bounds: (Rectangle origin: -20@-20 corner: extent + (20@40)). 
]

{ #category : #initialize }
TMorphicWorld >> newFrom: appData [
	"Do whatever is necessary to instantiate the receiver from the provided appData"
	self perform: (appData at: 1) asSymbol withArguments: appData allButFirst.
	app future startStepping. "make sure we're going"
]

{ #category : #events }
TMorphicWorld >> onAppExtentChanged: newExtent [
	"The following code should be pushed up to TMorphicWorld."
	self flag: #jcg.
	world extent: newExtent.
	world canvas: nil.
	morph extent: newExtent.

	"'super' call is temporarily replaced by the following code:"
	self flag: #jcg.
	"super onAppExtentChanged: newExtent."

	"The following code should be pushed up to TEmbeddableApp."
	self flag: #jcg.
	extent := newExtent.
	display trueExtent = newExtent asLargerPowerOfTwo ifFalse: [
		display setupForm: ((Form extent: extent depth: 32) fillColor: Color transparent).
	].
	self invalidate.

]

{ #category : #events }
TMorphicWorld >> onContainerClosed: sss [

	morph containerHasClosed
]

{ #category : #events }
TMorphicWorld >> onContainerOpened: sss [

	morph containerHasOpened
]

{ #category : #events }
TMorphicWorld >> onKeyboardEvent: evtBuf [
	"Handle a mouse event"
	| evtType pressCode |
	evtType := evtBuf at: 1.
	pressCode := EventKeyChar.
	evtType == #keyDown ifTrue:[pressCode := EventKeyDown].
	evtType == #keyUp ifTrue:[pressCode := EventKeyUp].
	self processEvent: {
		EventTypeKeyboard. 	"type"
		(evtBuf at: 2).		"time stamp"
		(evtBuf at: 5).		"character value"
		pressCode.			"press code"
		(evtBuf at: 3) bitShift: -3. "modifiers; no buttons"
		0.					"reserved"
		0.					"reserved"
		0.					"windowIndex"
	} userID: (evtBuf at: 4).

]

{ #category : #events }
TMorphicWorld >> onMouseEvent: evtBuf [
	"Transform into Morphic event buffer"
	self processEvent: {
		EventTypeMouse. 	"type"
		(evtBuf at: 2).		"time stamp"
		(evtBuf at: 5) x.		"mouse x"
		(evtBuf at: 5) y.	"mouse y"
		(evtBuf at: 3) bitAnd: 7. 	"mouse buttons"
		(evtBuf at: 3) bitShift: -3.	"keyboard modifiers"
		0. 					"reserved"
		0.					"windowIndex"
	} userID: (evtBuf at: 4).

]

{ #category : #events }
TMorphicWorld >> onStep: nowTime [
	"Handle steps (if the app wants periodic update requests)"
	self update. "tickers and such"
]

{ #category : #events }
TMorphicWorld >> processEvent: evtBuf userID: id [
	| hand priorHand |
	true ifTrue:[
		hand := world firstHand.
	] ifFalse:[
		hand := hands at: id ifAbsentPut:[
			hand := THandMorph new.
			world addHand: hand.
			hand].
	].
	priorHand := ActiveHand.
	ActiveHand := hand.
	hand processEventBuffer: evtBuf.
	ActiveHand  := priorHand.
	self update.
]

{ #category : #update }
TMorphicWorld >> redraw [
	"Redraw this morphic world"
	world fullDrawOn: world canvas.
	world canvas finish.
]

{ #category : #update }
TMorphicWorld >> sendDamage: dmgRect [

	"Forward damage from the TWorldCanvas to the display."
	display invalidate: dmgRect.
]

{ #category : #update }
TMorphicWorld >> update [
	world ifNil:[^self].
	updating ifTrue:[^self]. "avoid recursion"
	updating := true.
	[
		world runLocalStepMethods.
		(world canvas isKindOf: TWorldCanvas) ifFalse:[world canvas: (TWorldCanvas on: self)].
		world privateOuterDisplayWorld.
	] ensure:[updating := false].
	self forceDisplayUpdate.

]
