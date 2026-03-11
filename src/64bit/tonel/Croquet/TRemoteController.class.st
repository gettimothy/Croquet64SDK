"
This island controller uses a remote message router. For security reasons, a controller is generally set up with two bits of information: a ""session key"" (used for encryption with the router) and a ""list facet"" which the controller can use to list other available facets. How to actually transfer those two bits of information is what makes my subclasses and the associated routers special. In the simplest case, we might just use no encryption (no session key) and a well-known list facet. In a more realisitic case, however, we would use either encryption or out-of-band techniques (email, https) to get this information across. However, since in general we expect there to be *some* form of authentication, TRemoteController provides the method login:password: as a generic entry point (which then needs to be implemented by the subclasses properly).

Instance variables:
	connection		<TMessageRelay>	The primary connection to a router
	connections	<OrderedCollection of TMessageRelay>	All connections that we could use to transmit
	sessionID		<TObjectID>			The id of the island I'm connected to
	promises		<Dictionary: TObjectID -> TPromise>	Dictionary mapping reply facets
																to TPromises to resolve
	sentMessages	<Dictionary>			Measuring the start time of messages.
	sentCounter	<SmallInteger>		A message ID counter.
	latencyStats	<Bag>					A bag full of latency stats.
	messageStats	<Bag>					A bag full of message stats.
	cacheManager	<TCacheManager>	A cache manager to deliver the resources for this island
	backDoor		<TMessageRouter>	The back-door to the message router if hosted on the same machine.
	url				<>
	downstream	<TMessageRouter>	The frontend to the proxy I am the backend for, or nil if I'm a regular client
	isServer		<Boolean>			True if I'm willing to serve sync and resource requests; false otherwise
	heartbeat		<Integer>				The rate, in milliseconds, at which I'd like the router to update my clock,
											or nil if I don't need that

"
Class {
	#name : #TRemoteController,
	#superclass : #TIslandController,
	#instVars : [
		'connection',
		'connections',
		'sessionID',
		'sentMessages',
		'sentCounter',
		'latencyStats',
		'messageStats',
		'cacheManager',
		'url',
		'downstream',
		'isServer',
		'heartbeat'
	],
	#category : #'Croquet-Router-Controller'
}

{ #category : #constants }
TRemoteController class >> defaultPort [
	"Different kinds of routers run on different ports so request disambiguation"
	^self subclassResponsibility
]

{ #category : #'router switching' }
TRemoteController >> addConnection: aConnection [

	^ self addConnectionLast: aConnection
]

{ #category : #'router switching' }
TRemoteController >> addConnectionFirst: aConnection [
"Add aConnection to the list of fallback connections. It will be the first one to try if we need to switch"

	^ self critical: [connections add: aConnection after: connection]
]

{ #category : #'router switching' }
TRemoteController >> addConnectionLast: aConnection [
"Add aConnection to the list of fallback connections. It will be the last one to try if we need to switch"

	^ self critical: [connections add: aConnection before: connection]
]

{ #category : #statistics }
TRemoteController >> addToStatistics: msg [
	"Take stats for the given message"
	| startTime latency |
	messageStats add: msg selector.
	startTime := sentMessages removeKey: msg sid ifAbsent:[^nil].
	latency := RealTime millisecondClockValue - startTime.
	latencyStats add: latency.

]

{ #category : #actions }
TRemoteController >> advanceTo: newTime [
	super advanceTo: newTime.
	self isProxy ifTrue: [downstream timeStamp: newTime].
]

{ #category : #'accessing connection' }
TRemoteController >> allPromisesEmpty [

	^ connection
		ifNotNilDo: [ :conn | conn allPromisesEmpty]
		ifNil: [true]
]

{ #category : #'accessing connection' }
TRemoteController >> backDoor [
	^ connection backDoor
]

{ #category : #'accessing connection' }
TRemoteController >> backDoor: aMessageRouter [
	connection backDoor: aMessageRouter
]

{ #category : #'actions connection' }
TRemoteController >> beServer [
	"Act as a server, e.g., a participant trusted to replicate an island."
	isServer := true.
	self ensureServeFacet
]

{ #category : #initialize }
TRemoteController >> breakPromises [
	"Break any unresolved promises"
	connections do: [:con |
		con promises do: [:ea | ea resolve: false].
		con promises: Dictionary new]
]

{ #category : #accessing }
TRemoteController >> cacheManager [
	"Answer the receiver's cache manager"
	^cacheManager
]

{ #category : #accessing }
TRemoteController >> cacheManager: aCacheManager [
	"Answer the receiver's cache manager"
	cacheManager := aCacheManager
]

{ #category : #initialize }
TRemoteController >> connectTo: address port: port sessionID: aSessionID [
	sessionID := aSessionID.
	status := #connecting.
	connection connectTo: address port: port sessionID: sessionID.
	status := connection ifNil:[#invalid] ifNotNil:[#connected].
]

{ #category : #accessing }
TRemoteController >> connection [
	^connection
]

{ #category : #initialize }
TRemoteController >> connectionClass [
	^ TRemoteControllerConnection
]

{ #category : #'router switching' }
TRemoteController >> connectionsDo: aBlock [
"Do aBlock for the connections, in round-robin order, starting with the first fallback connection, and ending with the primary connection"

	| primary |
	self critical: [ "Don't want the connections changing during enumeration"
		primary := connections indexOf: connection.
		connections from: primary + 1 to: connections size do: aBlock.
		connections from: 1 to: primary do: aBlock]
]

{ #category : #initialize }
TRemoteController >> destroy [
	connection ifNotNil:[connection destroy].
	self stopProxy.
	super destroy.
]

{ #category : #accessing }
TRemoteController >> downstream [
	^ downstream
]

{ #category : #accessing }
TRemoteController >> downstream: aMessageRouter [
	downstream := aMessageRouter
]

{ #category : #actions }
TRemoteController >> dropMessagesFrom: newIsland before: newTime syncPromise: syncPromise [
	"Drop incoming network messages from newIsland appearing before newTime"
	| nextMsg |
	[nextMsg := networkQueue nextOrNil.
	nextMsg == nil] whileFalse:[
		nextMsg time > newTime ifTrue:[
			"This is the first 'real' message arriving."
			newIsland send:[:obj| obj decodeScheduleAndExecute: nextMsg]. "execute it"
			self island: newIsland. "install island"
			syncPromise resolve: island. "signal success"
			^nil]. "done"
		"otherwise, silently skip the message"
	].
	"This is ugly but it prevents executing #dropMessages needlessly with 100% load"
	(Delay forMilliseconds: 100) wait.
	"Note: We cannot just pull the early messages out of the queue since this method is run via the controller's event loop and the same event loop will deliver the incoming messages. Therefore, sitting in an infinite loop here will deadlock so we must post the message to be processed later."
	eventQueue nextPut: (MessageSend 
		receiver: self 
		selector: #dropMessagesFrom:before:syncPromise:
		arguments: (Array with: newIsland with: newTime with: syncPromise)).

]

{ #category : #'actions connection' }
TRemoteController >> ensureServeFacet [
	"Act as a server, e.g., a participant trusted to replicate an island."
	| joinFacet serveFacet |
	"Revoke the prior #recv/serve facets"
	serveFacet := facets at: #serve ifAbsent:[nil].
	serveFacet ifNotNil:[self revokeMessageFacet: serveFacet].

	"Create a new #serve facet"
	serveFacet := self addMessageFacet: #serve:from:.
	facets at: #serve put: serveFacet.

	joinFacet := facets at: #beServer.
	connection outQueue nextPut: (TDatagram facet: joinFacet data: serveFacet).
]

{ #category : #'actions connection' }
TRemoteController >> heartbeat: tickPeriod [
	heartbeat := tickPeriod.
	self updateHeartbeat
]

{ #category : #initialize }
TRemoteController >> initialize [
	super initialize.
	sentCounter := 0.
	sentMessages := Dictionary new.
	latencyStats := Bag new.
	messageStats := Bag new.
	connection := self newRemoteControllerConnection. 
	connection networkQueue: networkQueue.
	connection facets: facets.
	connections := OrderedCollection with: connection.
	status := #closed. "Need to connect"
]

{ #category : #initialize }
TRemoteController >> install: data [
	| time newIsland logMsg newTime nextMsg |
	time := Time millisecondClockValue.
	newIsland := self restore: data.
	time := Time millisecondClockValue - time.
	log ifNotNil:[
		logMsg := 'STARTUP: ', data size asStringWithCommas, ' bytes ',
			'(', time printString, ' msecs) '.
		self log:logMsg.
	].
	"Drop all messages before the islands time"
	newTime := newIsland send:[:obj| obj time].
	[true] whileTrue:[
		nextMsg := networkQueue next.
		nextMsg time > newTime ifTrue:[
			"This is the first 'real' message arriving."
			newIsland send:[:obj| obj decodeScheduleAndExecute: nextMsg]. "execute it"
			self island: newIsland. "install island"
			^nil]. "done"
		"otherwise, silently skip the message"
	].
]

{ #category : #testing }
TRemoteController >> isProxy [
	^ downstream notNil
]

{ #category : #testing }
TRemoteController >> isServer [
"Answers true if I have requested to serve island data myself; false otherwise"
	^ isServer == true
]

{ #category : #'actions connection' }
TRemoteController >> join [
	^ connection join
]

{ #category : #actions }
TRemoteController >> joinComplete: data from: aConnection facet: facet [
	"Joining is complete; from here on we'll get messages"
	| joinPromise |
	self revokeMessageFacet: facet.
	joinPromise := aConnection promises removeKey: facet.
	joinPromise resolve: true
]

{ #category : #statistics }
TRemoteController >> latencyInfo [
	"Answer more useful information than the raw latency stats"
	^latencyStats sortedElements
]

{ #category : #statistics }
TRemoteController >> latencyStats [
	"Answer the raw latency stats"
	^latencyStats
]

{ #category : #actions }
TRemoteController >> leave [
	"LEAVE: Request no more messages for this island."
	| facet |
	facet := facets at: #leave.
	connection outQueue nextPut: (TDatagram facet: facet data: #())
]

{ #category : #accessing }
TRemoteController >> loadResourceFor: resourceDesc [

	| result  data |
	url ifNil: [ ^nil ].
	result := (url newFromRelativeText: resourceDesc sha) retrieveContents.
	result contentStream binary.
 	data := result contents asByteArray.
	^data


]

{ #category : #initialize }
TRemoteController >> login: userName password: password [
	"Login with the given credentials"
	^self subclassResponsibility
]

{ #category : #statistics }
TRemoteController >> messageInfo [
	"Answer more useful information than the raw message stats"
	^messageStats sortedCounts
]

{ #category : #statistics }
TRemoteController >> messageStats [
	"Answer the raw message stats"
	^messageStats
]

{ #category : #initialize }
TRemoteController >> newRemoteControllerConnection [

	| newConnection |
	newConnection := self connectionClass new.
	newConnection controller: self.
	newConnection eventQueue: eventQueue.
	^ newConnection
]

{ #category : #'router switching' }
TRemoteController >> nextActiveConnection [
"Answers the next connection that is active (ie. recieving messages). Answers the currently used connection if none of the backups are active. Answers nil if no connections are active."

	self connectionsDo: [:ea | (ea facets includesKey: #recv) ifTrue: [^ ea]].
	^ nil
]

{ #category : #'accessing connection' }
TRemoteController >> promises [
	^ connection promises
]

{ #category : #actions }
TRemoteController >> recv: data from: aConnection [
	"Receive a broadcast message from aConnection"
	| msg logMsg |
	msg := TMessageData new.
	msg readFrom: data readStream.
	self isProxy ifTrue: [downstream dispatchMessage: msg].
	msg sender = senderID ifTrue:[self addToStatistics: msg].
	aConnection networkQueue nextPut: msg.
	log ifNotNil:[
		logMsg := 'RECV: ', msg selector.
		self log: logMsg.
	].
]

{ #category : #initialize }
TRemoteController >> releaseConnection: aConnection [
	aConnection == connection ifTrue:[
		connection := nil.
		status := #invalid.
		self breakPromises.
	].
]

{ #category : #'actions connection' }
TRemoteController >> requiredHeartbeat [
"Answer the heartbeat period that will satisfy this controller's heartbeat request and that of any child controllers. Answers infinity if nobody needs a heartbeat"

	| requiredHeartbeat |
	requiredHeartbeat := heartbeat ifNil: [Float infinity].
	self isProxy ifFalse: [^ requiredHeartbeat].
	^ requiredHeartbeat min: downstream requiredHeartbeat
]

{ #category : #actions }
TRemoteController >> routerStamp: timeValue [
	"ROUTERSTAMP: Change the router's time stamp"
	| stampData stampFacet replyFacet stampPromise |
	replyFacet := self addMessageFacet: #stampComplete:from:facet:.
	stampPromise := connection promises at: replyFacet put: TPromise new.
	stampFacet := facets at: #timeStamp.
	stampData := ByteArray new: 8.
	stampData unsignedLongAt: 1 put: (timeValue basicAt: 1) bigEndian: true.
	stampData unsignedLongAt: 5 put: (timeValue basicAt: 2) bigEndian: true.
	connection outQueue nextPut: (TDatagram facet: stampFacet data: replyFacet, stampData).
	^stampPromise
]

{ #category : #'actions connection' }
TRemoteController >> sendMessage: msg [
	"SEND: Broadcast a message to all participants."

	| facet |
	status == #invalid ifTrue: [^self]..
	facet := facets at: #send ifAbsent:[nil].  
	facet
		ifNil:[
			log ifNotNil:[self log: 'WARNING: No send facet'].
			^nil
		].
	sentCounter := sentCounter + 1 \\ 16r3FFFFFFF.
	msg sender: senderID.
	msg sid: sentCounter.
	sentMessages size < 100
		ifTrue:[
			"Note: If we have more then 100 outstanding messages 
			there is really no point whatsoever in trying to measure latency"
			sentMessages at: sentCounter put: RealTime millisecondClockValue.
		].
	connection backDoor
		ifNil:[
			"the usual way"
			connection outQueue nextPut: (TDatagram facet: facet data: msg asByteArray).
		]
		ifNotNil:[
			"For optimization: Avoid an entire round-trip (encrypt, send, recv, decrypt)
			if we have a backDoor entry into the router."
			connection backDoor eventQueue
				nextPut: (
					MessageSend
						receiver: connection backDoor
						selector: #send:from:
						arguments: (Array with: msg asByteArray with: nil)
				).
		].

]

{ #category : #actions }
TRemoteController >> serve: data from: aClient [
	"Serve snapshot data to/for aClient"
	"@@@@ TODO: This is a very simple variant which indirects through the router to serve the data. It is probably better to connect client and server directly since this avoids having the router in the middle. On the other hand, it's nice to see the machines so completely decoupled; a participant cannot even tell where he's getting the data from, and the server can't tell who he's serving the data to."
	| facet snapshot resID |
	self assert: [self isServer or: [self isProxy]].
	self isServer ifFalse: [^ downstream serve: data from: aClient].

	"get the response facet to invoke"
	facet := data copyFrom: 1 to: 16.
	resID := data copyFrom: 17 to: data size.
	snapshot := self snapshotOrResourceAt: resID.
	snapshot ifNil:[^nil].

	"send snapshot back to router"
	aClient outQueue nextPut:(TDatagram facet: facet data: snapshot).

	"and send a dummy message so that the other guy can play catch up"
	island future yourself.
]

{ #category : #accessing }
TRemoteController >> sessionID [
	^sessionID
]

{ #category : #accessing }
TRemoteController >> sessionID: aSessionID [
	sessionID := aSessionID
]

{ #category : #actions }
TRemoteController >> snapshotOrResourceAt: resID [
	| snapshot time logMsg |
	resID = sessionID ifFalse:[
		"Simple resource request"
		cacheManager ifNotNil:[snapshot := cacheManager find: resID asString].
		snapshot ifNil:[snapshot := ByteArray new].
		^ snapshot].

	time := Time millisecondClockValue.
	snapshot := self snapshot.
	time := Time millisecondClockValue - time.
	snapshot ifNil:[^nil].

	log ifNotNil:[
		logMsg := 'SNAPSHOT: ', snapshot size asStringWithCommas, ' bytes ',
			'(', time printString, ' msecs) '.
		self log: logMsg.
	].

	^ snapshot
]

{ #category : #actions }
TRemoteController >> stampComplete: data from: aConnection facet: respFacet [
	"Router time stamp is complete; from here on we'll use the new time basis"
	| stampPromise |
	"Drop the old network queue - any external messages are 
	invalid after a change in the time base"
	connection networkQueue: SharedQueue new.
	networkQueue := connection networkQueue.
	self revokeMessageFacet: respFacet.
	stampPromise := aConnection promises removeKey: respFacet.
	stampPromise resolve: true.
]

{ #category : #proxy }
TRemoteController >> stopProxy [
	self isProxy ifFalse: [^ self].
	downstream destroy.
	downstream := nil.
	self updateHeartbeat.

	"also need to revoke server facet for the upstream router if I am not a server but one of my children was. Currently no way in the protocol to tell the other side about a revoked facet"
	self flag: #mtf.
]

{ #category : #'actions connection' }
TRemoteController >> sync [
	"SYNC: Request a copy of the island from the router."
	^self sync: sessionID
]

{ #category : #'actions connection' }
TRemoteController >> sync: resID [
	^ connection sync: resID
]

{ #category : #actions }
TRemoteController >> sync: data from: aConnection facet: facet [
	"Obtain snapshot data from connection."
	| syncPromise |
	self revokeMessageFacet: facet.
	syncPromise := aConnection promises removeKey: facet.
	syncPromise resolve: (data size = 0 ifTrue:[nil] ifFalse:[data])
]

{ #category : #actions }
TRemoteController >> tick: data from: aClient [
	"Receive a broadcast message from aClient"
	| time |
	time := Float basicNew: 2.
	time basicAt: 1 put: (data unsignedLongAt: 1 bigEndian: true).
	time basicAt: 2 put: (data unsignedLongAt: 5 bigEndian: true).
	eventQueue nextPut: (MessageSend receiver: self selector: #advanceTo: argument: time).
]

{ #category : #'actions connection' }
TRemoteController >> updateHeartbeat [
	"HEARTBEAT: Request period update information from the router"
	| tickFacet heartbeatFacet tickData tickPeriod |
	tickPeriod := self requiredHeartbeat.
	tickPeriod = Float infinity ifTrue: [^ self].

	"--Check to be sure we have the facet...if not we probably don't have permissions
		to use this function, so just exit silently. Maybe we should throw a permissions
		exception?"
	heartbeatFacet := facets at: #heartbeat ifAbsent: [^self].
	heartbeatFacet isZero
		ifTrue: [ ^self ].
	"Revoke the prior tick facet"
	tickFacet := facets at: #tick ifAbsent:[nil].
	tickFacet ifNil:[
		"Create a new #tick facet"
		tickFacet := self addMessageFacet: #tick:from:.
		facets at: #tick put: tickFacet].
	tickData := ByteArray new: 4.
	tickData unsignedLongAt: 1 put: tickPeriod bigEndian: true.
	connection outQueue nextPut: (TDatagram facet: heartbeatFacet data: tickFacet, tickData).
]

{ #category : #accessing }
TRemoteController >> url [
	^url

]

{ #category : #accessing }
TRemoteController >> url: xxx [
	url := xxx

]

{ #category : #accessing }
TRemoteController >> urlString: xxx [
	
	 url :=  xxx ifNotNil: [Url absoluteFromText: xxx]

]

{ #category : #'router switching' }
TRemoteController >> useConnection: aConnection [

	self critical: [
		connection := aConnection.
		networkQueue := aConnection networkQueue.
		facets := aConnection facets.
	]
]

{ #category : #actions }
TRemoteController >> waitForDone [

	self flag: #jrd. "This is probably the wrong approach to this,"
	[self allPromisesEmpty]
		whileFalse: [ (Delay forMilliseconds: 2) wait ].

]
