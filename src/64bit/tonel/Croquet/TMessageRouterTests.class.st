"
Tests for message routers
"
Class {
	#name : #TMessageRouterTests,
	#superclass : #TestCase,
	#instVars : [
		'log',
		'dispatcher',
		'router',
		'controller',
		'participant'
	],
	#category : #'Croquet-Router-Common'
}

{ #category : #testing }
TMessageRouterTests class >> isAbstract [
	^self subclasses size > 0
]

{ #category : #defaults }
TMessageRouterTests >> adminLogin [
	^'admin'
]

{ #category : #defaults }
TMessageRouterTests >> adminPassword [
	^TObjectID readHexFrom: 'd17660cedc15c0be6ee32be31c94505a'
]

{ #category : #defaults }
TMessageRouterTests >> anonLogin [
	^'unknown'
]

{ #category : #defaults }
TMessageRouterTests >> anonPassword [
	^TObjectID readHexFrom: 'fc66f332a36f6b32a886876a0ca51b6f'
]

{ #category : #defaults }
TMessageRouterTests >> guestLogin [
	^'guest'
]

{ #category : #defaults }
TMessageRouterTests >> guestPassword [
	^TObjectID readHexFrom: '5bd4e2cb5e2e62c36c8f8738a82336f8'
]

{ #category : #'router tests' }
TMessageRouterTests >> loginAdmin: aController [
	"Log in as admin"
	| promise |
	promise := aController login: self adminLogin password: self adminPassword.
	promise wait.

	self assert: aController status == #ready.

	"Required facets"
	self assert: (aController facets includesKey: #join).
	self assert: (aController facets includesKey: #send).
	self assert: (aController facets includesKey: #sync).
	self assert: (aController facets includesKey: #heartbeat).
	self assert: (aController facets includesKey: #beServer).
	self assert: (aController facets includesKey: #leave).
	self assert: (aController facets includesKey: #timeStamp).

]

{ #category : #'router tests' }
TMessageRouterTests >> loginGuest: aController [
	"Log in as guest"
	| promise |
	promise := aController login: self guestLogin password: self guestPassword.
	promise wait.

	self assert: aController status == #ready.

	"Required facets"
	self assert: (aController facets includesKey: #join).
	self assert: (aController facets includesKey: #sync).
	self assert: (aController facets includesKey: #heartbeat).
	self assert: (aController facets includesKey: #leave).

]

{ #category : #'router tests' }
TMessageRouterTests >> loginMember: aController [
	"Log in as admin"
	| promise |
	promise := aController login: self memberLogin password: self memberPassword.
	promise wait.

	self assert: aController status == #ready.

	"Required facets"
	self assert: (aController facets includesKey: #join).
	self assert: (aController facets includesKey: #send).
	self assert: (aController facets includesKey: #sync).
	self assert: (aController facets includesKey: #heartbeat).
	self assert: (aController facets includesKey: #leave).


]

{ #category : #defaults }
TMessageRouterTests >> memberLogin [
	^'member'
]

{ #category : #defaults }
TMessageRouterTests >> memberPassword [
	^TObjectID readHexFrom: 'de6b9186f2ee413779a9179720a0b087'
]

{ #category : #setup }
TMessageRouterTests >> newController [
	^self subclassResponsibility
]

{ #category : #setup }
TMessageRouterTests >> sessionID [
	^TObjectID readHexFrom: '4d28c80756cedcdc0208148a03fd4271'
]

{ #category : #setup }
TMessageRouterTests >> setUp [
	"Create the dispatcher and (if needed router)"
	log := nil. "log := Transcript."
]

{ #category : #setup }
TMessageRouterTests >> tearDown [
	participant ifNotNil:[
		participant destroy.
		participant := nil.
	].
	controller ifNotNil:[
		controller destroy.
		controller := nil.
	].
	router ifNotNil:[
		router destroy.
		router := nil.
	].
	dispatcher ifNotNil:[
		dispatcher destroy.
		dispatcher := nil.
	].

]

{ #category : #'router tests' }
TMessageRouterTests >> testBackdoorLatency [
	"Test the message roundtrip lateny to the router"
	<timeout: 10>
	| island ref latencyStats avg start label count gcCount |
	"No logging while we're measuring latency"
	log := nil.
	self testMasterStage3.
	island := controller island.
	controller backDoor: router.
	start := Time millisecondClockValue.
	gcCount := Smalltalk vmParameterAt: 7.
	"Run test for five seconds"
	count := 0.
	[Time millisecondClockValue - start < 5000] whileTrue:[
		count := count + 1.
		ref := island future yourself.
		[ref isResolved] whileFalse:[controller processMessages].
	].
	latencyStats := controller latencyStats.
	label := self class name, '>>testBackdoorLatency'.
	Transcript cr; show: '-------------------- ', label, ' -------------------'.
	Transcript crtab; show: 'Count: ', count.
	Transcript crtab; show: 'Min latency: ', latencyStats min asFloat, ' ms'.
	Transcript crtab; show: 'Max latency: ', latencyStats max asFloat, ' ms'.
	Transcript crtab; show: 'Avg latency: ', (avg := latencyStats average) asFloat, ' ms'.

	gcCount = (Smalltalk vmParameterAt: 7)
		ifFalse:[Transcript crtab; show: '***** FULL GC detected *****'].

	"Average roundtrip latency should be WAY below 5ms for the trivial case"
	self assert: avg < 5.0.
	self assert: count > 1000.
]

{ #category : #'router tests' }
TMessageRouterTests >> testMasterStage1 [
	"Create a controller; connect to new router"
	controller := self newController.
	controller turnLoggingOn.
	controller 
		connectTo: NetNameResolver localHostAddress 
		port: dispatcher port
		sessionID: self sessionID.
	(Delay forMilliseconds: 200) wait. "give router time to complete"
	self assert: controller status == #connected. "but not ready yet!"
]

{ #category : #'router tests' }
TMessageRouterTests >> testMasterStage2 [
	"Log in as admin"
	self testMasterStage1.
	self loginAdmin: controller.
]

{ #category : #'router tests' }
TMessageRouterTests >> testMasterStage3 [
	"Create a server island"
	| island pt ref xx yy promise |
	self testMasterStage2.
	promise := controller join.				"receive messages"
	promise wait.
	controller heartbeat: 1000.
	controller beServer.			"act as server"
	island := controller newIsland. "Create a new island handled by the controller"
	pt := island future new: Point.
	pt future setX: 123 setY: 456.
	ref := island future at: #testPoint put: pt.
	ref wait.
	self assert: ref isResolved.

	island send:[:obj| pt := obj at: #testPoint].
	pt send:[:obj|
		xx := obj x.
		yy := obj y.
	].
	self assert: xx = 123.
	self assert: yy = 456.

]

{ #category : #'router tests' }
TMessageRouterTests >> testParticipantStage1 [
	"Connect another participant to the master island"
	self testMasterStage3.
	router ifNotNil:[self assert: router clients size = 1].
	"Connect participant"
	participant := self newController.
	participant turnLoggingOn.
	participant 
		connectTo: NetNameResolver localHostAddress 
		port: dispatcher port
		sessionID: self sessionID.
	(Delay forMilliseconds: 200) wait. "give router time to complete"
	self assert: participant status == #connected. "but not ready yet!"
	router ifNotNil:[self assert: router clients size = 2].

]

{ #category : #'router tests' }
TMessageRouterTests >> testParticipantStage2 [
	"Login, sync and join participant"
	| pt xx yy promise |
	self testParticipantStage1.

	"Login participant"
	self loginMember: participant.
	self assert: participant status == #ready.

	promise := participant join. 	"request messages"
	promise wait.
	participant heartbeat: 1000.
	promise := participant sync. 	"request replicated state"
	promise wait.
	self assert: promise isResolved.
	participant install: promise result.	"install replicated state"

	participant island send:[:obj| pt := obj at: #testPoint].
	pt send:[:obj|
		xx := obj x.
		yy := obj y.
	].
	self assert: xx = 123.
	self assert: yy = 456.

]

{ #category : #'router tests' }
TMessageRouterTests >> testReplicateSends [
	"Connect another participant to the master island"
	| original ref replica sync |
	<timeout: 10>

	self testParticipantStage2.

	"Replicate from controller to participant"
	original := 'Hello World'.
	ref := controller island future at: #hello put: original.
	ref wait.
	sync := participant island future yourself.
	sync wait.
	participant island send:[:obj| replica := obj at: #hello].
	self assert: replica = original.

	"Replicate from participant to controller"
	original := 'Testing, testing, one, two'.
	ref := participant island future at: #hello put: original.
	ref wait.
	sync := controller island future yourself.
	sync wait.
	controller island send:[:obj| replica := obj at: #hello].
	self assert: replica = original.

]

{ #category : #'router tests' }
TMessageRouterTests >> testRoundtripLatency [
	"Test the message roundtrip lateny to the router"
	<timeout: 10>
	| island ref latencyStats avg start label count gcCount |
	"No logging while we're measuring latency"
	log := nil.
	self testMasterStage3.
	island := controller island.
	start := Time millisecondClockValue.
	gcCount := Smalltalk vmParameterAt: 7.
	"Run test for five seconds"
	count := 0.
	[Time millisecondClockValue - start < 5000] whileTrue:[
		count := count + 1.
		ref := island future yourself.
		[ref isResolved] whileFalse:[controller processMessages].
	].
	latencyStats := controller latencyStats.
	label := self class name, '>>testRoundtripLatency'.
	Transcript cr; show: '-------------------- ', label, ' -------------------'.
	Transcript crtab; show: 'Count: ', count.
	Transcript crtab; show: 'Min latency: ', latencyStats min asFloat, ' ms'.
	Transcript crtab; show: 'Max latency: ', latencyStats max asFloat, ' ms'.
	Transcript crtab; show: 'Avg latency: ', (avg := latencyStats average) asFloat, ' ms'.
	"If a full GC hits chances are that this run is not valid"
	gcCount = (Smalltalk vmParameterAt: 7)
		ifFalse:[Transcript crtab; show: '***** FULL GC detected *****'].
	"Average roundtrip latency should be WAY below 5ms for the trivial case"
	self assert: avg < 5.0.
	self assert: count > 1000.
]
