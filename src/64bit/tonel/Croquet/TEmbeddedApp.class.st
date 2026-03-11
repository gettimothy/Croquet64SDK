"
(c) 2006 Qwaq Inc. TEmbeddedApp acts as a target for embedding any kind of ""external"" applications in Croquet. It communicates the events to the embedded app and displays the output of the app. Depending on whether the app supports its own synchronization protocol, the resulting display may be synchronized or not. Some apps do some will not. If they don't (like TSimpleSlideShow) it is a good idea to disallow other users to communicate with the app, e.g., filter the events such that only the local user can interact with the app. 

Embedded apps can utilize Croquet messaging in a limited form. Since they have a reference to the (replicated) app, sending (replicated) future messages to that app can be used to communicate between the individual instances. Notably, the app can #signal: events that other replicas can listen and respond to (either via other #signals: or via out-of-bounds messages). See TSlideShowApp for an example of how to synchronize the previously unsynchronized simple slide show.

Usage: To create an embedded app you typically provide the name, the extent, and the (app specific) initialization data. Some apps do not require initialization data (THelloWorldApp) some do (TSlideShowApp). When you have created the app you can use it (for example) as the content pane for a window:

	app := TEmbeddedApp name: #TSlideShowApp extent: 400@300 data: 'Content/Textures'.
	win := TWindow new.
	win contents: app.
	space addChild: win.

Instance variables:
	appName	<Symbol>	The name under which this app is registered.
	appData		<Object>		Custom data associated with the app.
	appID 		<TObjectID>	The unique ID for identifying this instance of the app.
	appExtent 	<Point>		The (virtual) extent used for mapping input.

	onscreenRate 	<Integer>	The update rate when the app is visible (being rendered)
	offscreenRate	<Integer>	The update rate when the app is invisible (not being rendered)
	stepRate		<Integer>	Current update rate of the app (internal use only)

"
Class {
	#name : #TEmbeddedApp,
	#superclass : #TTexture,
	#instVars : [
		'appName',
		'appData',
		'appID',
		'appExtent',
		'onscreenRate',
		'offscreenRate',
		'stepRate'
	],
	#classVars : [
		'RegisteredApps'
	],
	#category : #'Croquet-Embed'
}

{ #category : #'app registry' }
TEmbeddedApp class >> appNamed: appName [
	"Find the app with the corresponding name"
	^RegisteredApps at: appName ifAbsent:[nil].
]

{ #category : #'class initialization' }
TEmbeddedApp class >> initialize [
	"TEmbeddedApp initialize"
	RegisteredApps ifNil:[RegisteredApps := Dictionary new].
]

{ #category : #'instance creation' }
TEmbeddedApp class >> name: appName extent: appExtent [
	^self name: appName extent: appExtent data: nil
]

{ #category : #'instance creation' }
TEmbeddedApp class >> name: appName extent: appExtent data: appData [ 
	^self new name: appName extent: appExtent data: appData 
]

{ #category : #'app registry' }
TEmbeddedApp class >> registerApp: appClass [
	"Register the given class as handling applications"
	self registerApp: appClass name: appClass name
]

{ #category : #'app registry' }
TEmbeddedApp class >> registerApp: appClass name: appName [
	"Register the given class as handling applications with the given appName"
	RegisteredApps ifNil:[self initialize].
	RegisteredApps at: appName put: appClass.

]

{ #category : #'app registry' }
TEmbeddedApp class >> rmoveAppNamed: appName [
	"Remove the app with the given name"
	RegisteredApps removeKey: appName ifAbsent:[]
]

{ #category : #utilities }
TEmbeddedApp class >> updateDisplay: displayTForm app: anApp [
	"This method is to decouple embedded apps from dealing with TFormManager directly"
	^TFormManager default substituteForm: displayTForm
]

{ #category : #accessing }
TEmbeddedApp >> appData [
	^appData
]

{ #category : #accessing }
TEmbeddedApp >> appData: anObject [
	appData := anObject
]

{ #category : #accessing }
TEmbeddedApp >> appExtent [
	"Answer the application extent for this display"
	^appExtent
]

{ #category : #accessing }
TEmbeddedApp >> appExtent: aPoint [
	"Answer the application extent for this display"
	appExtent := aPoint.
	self aspect: appExtent y / appExtent x asFloat.
	self extent: appExtent * 0.01. "@@@@Magic#"
	self uvScale: (appExtent / appExtent asLargerPowerOfTwo) asFloatPoint.
]

{ #category : #accessing }
TEmbeddedApp >> appID [
	"Answer the application ID for this display"
	^appID
]

{ #category : #accessing }
TEmbeddedApp >> appID: anID [
	"Set the application ID for this display"
	appID := anID
]

{ #category : #accessing }
TEmbeddedApp >> appName [
	"Answer the name of this app"
	^appName
]

{ #category : #accessing }
TEmbeddedApp >> appName: aString [
	"Set the name of this app"
	appName := aString.
]

{ #category : #events }
TEmbeddedApp >> containerHasClosed [

	self signal: #containerHasClosed
]

{ #category : #events }
TEmbeddedApp >> containerHasOpened [

	self signal: #containerHasOpened
]

{ #category : #initialize }
TEmbeddedApp >> destroy [
	self signal: #destroy with: self.
	self unregisterApp.
	super destroy.
]

{ #category : #accessing }
TEmbeddedApp >> displaySHA [
	"Answer the SHA key used for the display form"
	^tform sha
]

{ #category : #initialize }
TEmbeddedApp >> initialize [
	| pseudoSHA |
	super initialize.
	appID := TObjectID new.

	self eventMask: (EventKeyboard bitOr: (EventPointerOver bitOr: EventPointerDown)).
	onscreenRate := 100. 	"ms when visible"
	offscreenRate := 1000.	"ms when not visible"
	stepRate := -1. 			"not stepping"

	"Create a pseudo SHA used to identify the TForm"
	pseudoSHA := TFormManager generateSHA: (TObjectID for: 'TEmbeddedDisplay>>pseudoSHA').
	tform := TForm new 
		initialize: nil sha: pseudoSHA 
		form: (Form extent: 32@32 depth: 32)
		mipmap: false shrinkFit: true extension: nil. 
	tform bThumb: true.
	self setup.
	(self material)
		ambientColor: #(0.0 0.0 0.0 1.0);
		diffuseColor: #(0.0 0.0 0.0 1.0);
		emissiveColor: #(1.0 1.0 1.0 1.0);
		specularColor: #(0.0 0.0 0.0 1.0);
		yourself


]

{ #category : #events }
TEmbeddedApp >> keyDown: event [
	"Pass the event to the app"
	self passEvent: event type: #keyDown.
]

{ #category : #events }
TEmbeddedApp >> keyStroke: event [
	"Pass the event to the app"
	self passEvent: event type: #keystroke.
]

{ #category : #events }
TEmbeddedApp >> keyUp: event [
	"Pass the event to the app"
	self passEvent: event type: #keyUp.
]

{ #category : #accessing }
TEmbeddedApp >> material: mat [
	| copy |
	copy := mat copy.
	copy texture: self.
	copy uvScale: self uvScale.
	copy uvAngle: self uvAngle.
	copy uvOffset: self uvOffset.
	super material: copy.

]

{ #category : #initialize }
TEmbeddedApp >> name: aString extent: aPoint data: anObject [ 
	self appName: aString.
	self appData: anObject.
	self appExtent: aPoint.
	self registerApp.

]

{ #category : #accessing }
TEmbeddedApp >> offscreenRate [
	"Set the update rate for the application when the display is not in view"
	^offscreenRate
]

{ #category : #accessing }
TEmbeddedApp >> offscreenRate: aNumber [
	"Set the update rate for the application when the display is not in view"
	offscreenRate := aNumber
]

{ #category : #accessing }
TEmbeddedApp >> onscreenRate [
	"Answer the update rate for the application when the display is in view (being rendered)"
	^onscreenRate
]

{ #category : #accessing }
TEmbeddedApp >> onscreenRate: aNumber [
	"Set the update rate for the application when the display is in view (being rendered)"
	onscreenRate := aNumber
]

{ #category : #accessing }
TEmbeddedApp >> originalAspect [

	"Provide the aspect ratio of the target application,
	 so that aspect-preserving displays display the app proportionally."
	(appExtent x = 0) ifTrue: [
		 ^ super originalAspect.
	].
	^appExtent y / appExtent x asFloat 
]

{ #category : #events }
TEmbeddedApp >> passEvent: anEvent type: evtType [
	"Convert the event and pass it on to the embedded app"
	| pt |
	"Make sure the event is intended for me"
	anEvent selection frame == self ifFalse:[^nil].

	"Convert from 3D to 2D"
	pt := anEvent selection point x @ anEvent selection point y.
	pt := pt / self extent + 0.5.
	pt := pt * appExtent.
	pt := pt x @ (appExtent y - pt y).

	"Dispatch event"
	(evtType == #mouseDown or:[evtType == #mouseUp or:[evtType == #mouseMove]]) ifTrue:[
		^self signal: #mouseEvent with: {
			evtType.
			anEvent timeStamp.
			anEvent buttons.
			anEvent userID.
			pt truncated.
		}.
	].
	(evtType == #keyDown or:[evtType == #keyUp or:[evtType == #keystroke]]) ifTrue:[
		^self signal: #keyboardEvent with: {
			evtType.
			anEvent timeStamp.
			anEvent buttons.
			anEvent userID.
			anEvent keyValue.
		}.
	].
]

{ #category : #events }
TEmbeddedApp >> pointerDown: event [
	"Pass the event to the app"
	self passEvent: event type: #mouseDown
]

{ #category : #events }
TEmbeddedApp >> pointerEnter: event [
	"Currently unused"
]

{ #category : #events }
TEmbeddedApp >> pointerLeave: event [
	"Currently unused"
]

{ #category : #events }
TEmbeddedApp >> pointerMove: event [
	"Pass the event to the app"
	self passEvent: event type: #mouseMove
]

{ #category : #events }
TEmbeddedApp >> pointerOver: event [
	"Currently unused"
]

{ #category : #events }
TEmbeddedApp >> pointerUp: event [
	"Pass the event to the app"
	self passEvent: event type: #mouseUp
]

{ #category : #'fileIn/Out' }
TEmbeddedApp >> postImportFromIslandCopier: importer [
	| pseudoSHA |
	"Copies get their own apps and own state (including their own tform)."
	appID := (TObjectID for: self).
	pseudoSHA := TFormManager generateSHA: (TObjectID for: 'TembeddedDisplay>>pseudoSHA').
	tform := TForm new
		initialize: nil sha: pseudoSHA
		form: (Form extent: 32@32 depth: 32)
		mipmap: false shrinkFit: true extension: nil.	
	tform bThumb: true.

	"The above should be done before super stuff, which might mess with the form."
	super postImportFromIslandCopier: importer.
	self registerApp.
]

{ #category : #'fileIn/Out' }
TEmbeddedApp >> prepareToExportOnIslandCopier: exporter [
	super prepareToExportOnIslandCopier: exporter.
	
	"Clean up event map, which has FarRefs. Registering on import will bring them back."
	myProperties := myProperties copy.  "Otherwise the next line will clobber the original!!."
	self myEventMap: IdentityDictionary new. "Will be filled in by registerApp postImport."



]

{ #category : #initialize }
TEmbeddedApp >> registerApp [
	"Register the embedded app. Note: Only send #registerApp once receiver is fully initialized since a client will want to know name/extent/data."
	| apps |
	apps := self island at: #embeddedApps ifAbsent:[#()].
	self island at: #embeddedApps put: (apps copyWith: self).
	self island signal: #updateEmbeddedApps with: self island.
]

{ #category : #render }
TEmbeddedApp >> render: ogl [
	"We're visible; update the step rate"
	stepRate := onscreenRate.
	^super render: ogl
]

{ #category : #render }
TEmbeddedApp >> renderAlpha: ogl [
	"We're visible; update the step rate"
	stepRate := onscreenRate.
	^super renderAlpha: ogl
]

{ #category : #stepping }
TEmbeddedApp >> startStepping [
	self stopStepping.
	stepRate := self offscreenRate.
	self step.

]

{ #category : #stepping }
TEmbeddedApp >> step [
	"Post an update message to the underlying app"
	stepRate <= 0 ifTrue:[^nil].
	self signal: #step with: Processor activeIsland time with: self.
	(self future: stepRate) step.
	"If render calls startStepping before my next step, the following will be overridden; 
	this is how we vary the refresh rate for onscreen versus offscreen."
	stepRate := self offscreenRate.

]

{ #category : #stepping }
TEmbeddedApp >> stopStepping [
	stepRate := -1.
	Processor activeIsland unscheduleMessageMatching:[:msg|
		msg receiver == self and:[msg selector == #step].
	].

]

{ #category : #initialize }
TEmbeddedApp >> unregisterApp [
	"Unregister the embedded app"
	| apps |
	apps := self island at: #embeddedApps ifAbsent:[#()].
	self island at: #embeddedApps put: (apps copyWithout: self).

]

{ #category : #accessing }
TEmbeddedApp >> wantsKeyboardFocus [ 

	^true		"embedded applications usually need keyboard focus, if not wanted, reset with setter method"
]
