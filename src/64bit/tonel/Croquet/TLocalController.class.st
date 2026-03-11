"
An entirely non-replicated, loop-back kind of controller, requiring no network connectivity.
"
Class {
	#name : #TLocalController,
	#superclass : #TIslandController,
	#instVars : [
		'lastTick',
		'timeStamp',
		'heartbeat',
		'tickPeriod',
		'tickMsg',
		'connectedToControllers'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #actions }
TLocalController >> beServer [
	"For local islands, this is a no-op"
]

{ #category : #initialize }
TLocalController >> destroy [
	self stopHeartbeat.
	super destroy.
]

{ #category : #actions }
TLocalController >> dispatchMessage: msg [
	networkQueue nextPut: msg
]

{ #category : #actions }
TLocalController >> heartbeat: aNumber [
	tickPeriod := aNumber.
	self startHeartbeat.
]

{ #category : #initialize }
TLocalController >> initialize [
	super initialize.
	lastTick := Time millisecondClockValue.
	timeStamp := (Time totalSeconds * 1000.0) + (Time millisecondClockValue \\ 1000).
	tickPeriod := 1000. "1/sec by default"
	status := #ready. "ready by default since I'm local"
]

{ #category : #actions }
TLocalController >> join [
	"For local islands, this is a no-op but create a proper (e.g., resolved) promise"
	| promise |
	promise := TPromise new.
	promise resolve: true.
	^promise
]

{ #category : #actions }
TLocalController >> leave [
	"For local islands, this is a no-op"
]

{ #category : #initialize }
TLocalController >> reconnect [
"For local islands, this is a no-op"
]

{ #category : #actions }
TLocalController >> routerStamp: timeValue [
	"ROUTERSTAMP: Change the router's time stamp"
	| p |
	timeStamp := timeValue.
	"Create a resolved promise to adhere to the protocol"
	p := TPromise new.
	p resolve: true.
	^p
]

{ #category : #heartbeat }
TLocalController >> runHeartbeat [
	"Run the heartbeat process"
	| nextTick delta delay |
	tickMsg := TMessageData new.
	delay := Delay forMilliseconds: tickPeriod.
	[true] whileTrue:[
		"See if we've exceeded the period between ticks"
		nextTick := Time millisecondClockValue.
		delta := nextTick - lastTick.
		delta < 0 ifTrue:[delta := tickPeriod]. "clock overflow, send tick now"
		delta >= tickPeriod ifTrue:[
			self stampMessage: tickMsg.
			eventQueue nextPut:
				(MessageSend receiver: self selector: #advanceTo: argument: tickMsg time).
			delta := 0.
		].
		delay setDelayDuration: tickPeriod - delta.
		delay wait.
	].
]

{ #category : #actions }
TLocalController >> sendMessage: msg [
	"Send the message, e.g., put it into the network queue"
	self stampMessage: msg.
	self dispatchMessage: msg.
]

{ #category : #actions }
TLocalController >> stampMessage: msg [
	"Put a time stamp on the given message"
	| nextTick delta |
	nextTick := Time millisecondClockValue.
	nextTick = lastTick ifFalse:[
		delta := nextTick - lastTick.
		"check for milliseconds clock overflow"
		delta < 0 ifTrue:[delta := 0].
		lastTick := nextTick.
		"update the current time stamp based on the number of msecs elapsed"
		timeStamp := timeStamp + delta.
	].
	msg time: timeStamp.
]

{ #category : #heartbeat }
TLocalController >> startHeartbeat [
	"Start the heart beat process"
	self stopHeartbeat.
	heartbeat := self fork: #runHeartbeat at: Processor userSchedulingPriority + 1.
]

{ #category : #heartbeat }
TLocalController >> stopHeartbeat [
	"Start the heart beat process"
	heartbeat ifNotNil:[heartbeat terminate].
	heartbeat := nil.

]

{ #category : #actions }
TLocalController >> sync [
	"For local islands, this is a no-op but create a proper (e.g., resolved) promise"
	| promise |
	promise := TPromise new.
	promise resolve: island.
	^promise
]

{ #category : #actions }
TLocalController >> sync: resID [
	"For local islands, this is a no-op but create a proper (e.g., resolved) promise"
	| promise |
	promise := TPromise new.
	promise resolve: nil.
	^promise
]

{ #category : #accessing }
TLocalController >> tickPeriod [
	^tickPeriod
]

{ #category : #accessing }
TLocalController >> tickPeriod: msecs [
	tickPeriod := msecs
]

{ #category : #accessing }
TLocalController >> timeStamp [
	^timeStamp
]

{ #category : #accessing }
TLocalController >> timeStamp: time [
	timeStamp := time
]
