"
(c) 2006 Qwaq Inc. TEmbeddableApp is the (abstract) superclass for all embeddable (2D) Croquet applications. Subclasses must provide sufficient initialization (via #newFrom:), process events (via the event methods) and update their display.

Instance variables:
	app		<TFarRef to: TEmbeddedApp>	A reference to the embedded app.
	userID	<TObjectID>	The id of the local user used by events.
	display	<TForm>		The display TForm.
	extent	<Point>		The extent of the app.
"
Class {
	#name : #TEmbeddableApp,
	#superclass : #TObject,
	#instVars : [
		'app',
		'userID',
		'appID',
		'display',
		'extent'
	],
	#category : #'Croquet-Embed'
}

{ #category : #'instance creation' }
TEmbeddableApp class >> instantiateEmbeddedApp: appRef [
	"Instantiate the associated embeddable app"
	| appData appExtent |
	appData := appRef get: #appData.
	appExtent := (appRef get: #appExtent).
	^self new initialize: appRef data: appData extent: appExtent
]

{ #category : #accessing }
TEmbeddableApp >> app [
	"Answer the associated embedded app (a TFarRef)"
	^app
]

{ #category : #accessing }
TEmbeddableApp >> appID [
	^appID
]

{ #category : #accessing }
TEmbeddableApp >> appID: aTObjectID [
	appID := aTObjectID
]

{ #category : #initialize }
TEmbeddableApp >> destroy [
	"Destroy the app"
	"Should we try to deregister here?...if we do, where do we get the harnesss from?  or should it just be a signal?"
	self flag: #jrd.
	self signal: #destroy with: self.
]

{ #category : #accessing }
TEmbeddableApp >> display [
	"Answer the associated display object (a TForm)"
	^display
]

{ #category : #accessing }
TEmbeddableApp >> displayForm [
	"Answer the Squeak form representing our display bits"
	^display textureForm
]

{ #category : #display }
TEmbeddableApp >> forceDisplayUpdate [
	"Make sure pending changes will be committed to the embedded app"
	display updateRect ifNotNil:[TEmbeddedApp updateDisplay: display app: self].
]

{ #category : #initialize }
TEmbeddableApp >> initialize: embeddedApp data: appData extent: appExtent [
	"Initialize the receiver. Subclasses should put most of their initialization into #newFrom:"
	app := embeddedApp.
	extent := appExtent.

	"Create our display"
	display := TForm new 
		initialize: nil sha: (app get: #displaySHA)
		form: ((Form extent: appExtent depth: 32) fillColor: Color transparent)
		mipmap: true shrinkFit: false extension: nil.

	"Initialize events"
	self initializeEvents.

	"Instantiate the app-specific parts"
	self newFrom: appData.

	"And redraw initially"
	self redraw.
]

{ #category : #initialize }
TEmbeddableApp >> initializeEvents [
	"Set up the event handling mechanism"
	self runScript: #onStep: when:{app. #step}.
	self runScript: #onDestroy when:{app. #destroy}.
	self runScript: #onMouseEvent: when:{app. #mouseEvent}.
	self runScript: #onKeyboardEvent: when:{app. #keyboardEvent}.
	self runScript: #onAppExtentChanged: when:{app. #appExtentChanged}.
	self runScript: #onContainerClosed: when:{app. #containerHasClosed}.
	self runScript: #onContainerOpened: when:{app. #containerHasOpened}.

]

{ #category : #display }
TEmbeddableApp >> invalidate [
	"Invalidate the entire display"
	self invalidate: (0@0 extent: extent)
]

{ #category : #display }
TEmbeddableApp >> invalidate: aRectangle [
	"Invalidate a portion of our display such that it will be updated"
	display invalidate: aRectangle.
]

{ #category : #initialize }
TEmbeddableApp >> newFrom: appData [
	"Do whatever is necessary to instantiate the receiver from the provided appData"
]

{ #category : #events }
TEmbeddableApp >> onContainerClosed: sss [

]

{ #category : #events }
TEmbeddableApp >> onContainerOpened: sss [

]

{ #category : #events }
TEmbeddableApp >> onDestroy [
	"Note: This signals an in-space destruction only (which is rare). 
	If the whole world goes away #destroy will be called directly from the harness."
	self log debug: '{Destroying Embeddable App}'.
	self destroy.
	app := nil.
]

{ #category : #events }
TEmbeddableApp >> onKeyboardEvent: evtBuf [
	"Handle keyboard input. EvtBuf is an array consisting of:
		1: Event type (keyDown, keystroke, keyUp etc)
		2: Original time stamp of event
		3: Mouse button and modifier (Alt, Ctrl, Shift) state
		4: User id
		5: Character value
	"
]

{ #category : #events }
TEmbeddableApp >> onMouseEvent: evtBuf [
	"Handle mouse input. EvtBuf is an array consisting of:
		1: Event type (mouseDown, mouseMove, mouseUp etc)
		2: Original time stamp of event
		3: Mouse button and modifier (Alt, Ctrl, Shift) state
		4: User id
		5: Mouse position
	"
]

{ #category : #events }
TEmbeddableApp >> onStep: nowTime [
	"Handle steps (if the app wants periodic update requests)"
]

{ #category : #display }
TEmbeddableApp >> redraw [
	"Redraw the receiver. Use #invalidate: to record dirty portions and finish off with #forceDisplayUpdate to make sure your changes take effect."
	self displayForm fillWhite.
	self class name asString displayOn: self displayForm at: 10@10.
	self invalidate.
	self forceDisplayUpdate.

]

{ #category : #accessing }
TEmbeddableApp >> userID [
	^userID
]

{ #category : #accessing }
TEmbeddableApp >> userID: aTObjectID [
	userID := aTObjectID
]
