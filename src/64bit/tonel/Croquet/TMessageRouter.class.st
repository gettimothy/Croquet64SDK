"
I route incoming messages from croquet clients.

Instance variables:
	logStream		<Stream>						My log stream
	clients			<Array of TMessageClient>	My Croquet clients that I handle
	eventQueue	<SharedQueue>				The event queue for handling messages
	eventLoop		<Process>					The process executing the event queue
	facets			<Dictionary>					The facets defined for the router
	lastTick		<Integer>						The millisecond clock value for the last message sent
	timeStamp		<Float>						The current time stamp for the island
	autoStop		<Boolean>					If true, close the router when the last client goes away
	upstream		<TRemoteController>		The backend to the proxy I am the frontend for, or nil if I'm a root router

"
Class {
	#name : #TMessageRouter,
	#superclass : #Object,
	#instVars : [
		'logStream',
		'clients',
		'eventQueue',
		'eventLoop',
		'facets',
		'lastTick',
		'timeStamp',
		'autoStop',
		'shouldLog',
		'upstream'
	],
	#category : #'Croquet-Router-Common'
}

{ #category : #'as yet unclassified' }
TMessageRouter class >> newWithConfig: config [


	^self new
]

{ #category : #server }
TMessageRouter >> acceptConnectionFrom: aSocket [
	"Accept a new client socket"
	| client |
	client := self newMessageRouterClient.
	client address: aSocket remoteAddress port: aSocket remotePort.
	client socket: aSocket.
	client router: self.
	client eventQueue: eventQueue.
	client facets: Dictionary new.
	facets keysAndValuesDo:[:key :val| client facets at: key put: val].
	client startUp.
	self logMessage: '{New client: ', (self printClient: client) , '}'.
	clients := clients copyWith: client.
	shouldLog
		ifNotNil:[
			clients
				do:[:each| logStream crtab; nextPutAll: (self printClient: each). ].
			logStream flush.
			logStream nextPutAll: '}' ; cr ; flush.
		].
]

{ #category : #facets }
TMessageRouter >> addMessageFacet: aFacet [
	"Add the given message send as a facet under the provided 128 bit id"
	| fid msgSend |
	aFacet isSymbol 
		ifTrue:[msgSend := self messageFacetNamed: aFacet]
		ifFalse:[msgSend := aFacet].
	fid := TObjectID for: 'Facet'.
	facets at: fid put: msgSend.
	^fid
]

{ #category : #accessing }
TMessageRouter >> address [
	"Answer the receiver's ip address"
	"^socket localAddress" "@@@@ FIXME: This doesn't work; rather than the interface it answer 0.0.0.0"
	^NetNameResolver localHostAddress
]

{ #category : #accessing }
TMessageRouter >> autoStop [
	^autoStop
]

{ #category : #accessing }
TMessageRouter >> autoStop: aBool [
	autoStop := aBool.
]

{ #category : #actions }
TMessageRouter >> beServer: data from: aClient [
	"Mark aClient as a server, e.g., a participant trusted to replicate an island"
	aClient serveFacet: (data copyFrom: 1 to: 16).
	self logMessage: (self printClient: aClient), ': new server'.
	self isProxy ifTrue: [upstream ensureServeFacet].
]

{ #category : #accessing }
TMessageRouter >> clients [
	^clients
]

{ #category : #initialize }
TMessageRouter >> destroy [
	upstream := nil.
	clients do:[:each| each destroy].
	self stopEventLoop.

]

{ #category : #actions }
TMessageRouter >> dispatchMessage: msg [
	| data |
	data := msg asByteArray.
	clients do:[:each| each recvFacet ifNotNil:[
		each outQueue nextPut: (TDatagram facet: each recvFacet data: data).
	]].
]

{ #category : #accessing }
TMessageRouter >> eventQueue [
	^eventQueue
]

{ #category : #accessing }
TMessageRouter >> facets [
	^facets
]

{ #category : #accessing }
TMessageRouter >> facets: aMap [
	facets := aMap.
]

{ #category : #server }
TMessageRouter >> futureAcceptConnectionFrom: aSocket [
	"Fork it off, e.g. put it into the event queue"
	eventQueue nextPut: (MessageSend 
		receiver: self 
		selector: #acceptConnectionFrom: 
		argument: aSocket)

]

{ #category : #actions }
TMessageRouter >> heartbeat: data from: aClient [
	"aClient wants to receive heartbeat information."
	| facet tickRate |
	facet := (data copyFrom: 1 to: 16).
	tickRate := data unsignedLongAt: 17 bigEndian: true.
	aClient tickFacet: facet.
	aClient tickPeriod: tickRate.
	aClient startHeartbeat.
	self isProxy ifTrue: [upstream updateHeartbeat].
]

{ #category : #initialize }
TMessageRouter >> initialize [
	super initialize.
	eventQueue := SharedQueue new.
	clients := #().
	facets := Dictionary new.
	lastTick := Time millisecondClockValue.
	timeStamp := Time totalSeconds * 1000.0 + (Time millisecondClockValue \\ 1000).
	self startEventLoop.
	autoStop := true.

	self initializeFacets.
]

{ #category : #initialize }
TMessageRouter >> initializeFacets [
	"Initialize standard facets"
	| facetName selector facet |
	#(join leave sync heartbeat send beServer timeStamp) do:[:symbol|
		facetName := (symbol,'Facet') asSymbol.
		selector := (symbol,':from:') asSymbol.
		facet := self addMessageFacet: selector.
		facets at: facetName put: facet.
	].

]

{ #category : #testing }
TMessageRouter >> isProxy [
	^ upstream notNil
]

{ #category : #testing }
TMessageRouter >> isValid [
	^eventLoop notNil and:[eventLoop isTerminated not]
]

{ #category : #actions }
TMessageRouter >> join: data from: aClient [
	"aClient wants to join, e.g., receive messages"
	| recvFacet responseFacet |
	recvFacet := data copyFrom: 1 to: 16.
	responseFacet := data copyFrom: 17 to: 32.
	aClient recvFacet: recvFacet.
	aClient outQueue nextPut: (TDatagram facet: responseFacet data: ByteArray new).
	self logMessage: 'JOIN: ', (self printClient: aClient).
	self isProxy ifTrue: [upstream facets at: #recv ifAbsent: [upstream join]].
]

{ #category : #accessing }
TMessageRouter >> lastTick [
	^lastTick
]

{ #category : #accessing }
TMessageRouter >> lastTick: msecs [
	lastTick := msecs
]

{ #category : #actions }
TMessageRouter >> leave: data from: aClient [
	"aClient wants to leave, e.g., stop receiving messages"
	self logMessage: 'LEAVE: ', (self printClient: aClient).
	aClient recvFacet: nil.
	aClient destroy.

]

{ #category : #server }
TMessageRouter >> logError: exception from: aClient stack: longStack [
	| logMsg mtime |
	logMsg := 'xERROR: ', (self printClient: aClient), ' ', exception description.

	self logMessage:logMsg.
	logStream ifNotNil:[
		logStream cr; nextPutAll: longStack; flush.
	].

	TLogger withLogFileDo:[:file|
		mtime := DateAndTime now.
		file cr.
		mtime printYMDOn: file.
		file nextPut: $T.
		mtime printHMSOn: file.
		file cr; nextPutAll: logMsg; flush.
		file cr; nextPutAll: longStack; flush.
	].
]

{ #category : #initialize }
TMessageRouter >> logMessage: aString [
	"Log a message"
	logStream ifNotNil:[logStream cr; nextPutAll: aString; flush].
]

{ #category : #accessing }
TMessageRouter >> logStream [
	^logStream
]

{ #category : #accessing }
TMessageRouter >> logStream: aStream [
	logStream := aStream.
]

{ #category : #facets }
TMessageRouter >> messageFacetNamed: aSelector [
	"Create and answer an invokable facet for the given selector"
	^MessageSend receiver: self selector: aSelector
]

{ #category : #server }
TMessageRouter >> newMessageRouterClient [
	^TMessageRouterClient new
]

{ #category : #printing }
TMessageRouter >> printClient: aClient [
	| s |
	s := WriteStream on: (String new: 20).
	aClient ifNil: [s nextPutAll: 'nil'] ifNotNil: [
		aClient address do:[:octet| s print: octet] separatedBy:[s nextPut: $.].
		s nextPut: $:.
		s print: aClient port.
	].
	^s contents
]

{ #category : #printing }
TMessageRouter >> printHex: ba [
	| string v index map |
	map := '0123456789abcdef'.
	string := String new: ba size * 2. "hex"
	index := 0.
	1 to: ba size do:[:i| 
		v := ba at: i.
		string at: (index := index + 1) put: (map at: (v bitShift: -4) + 1). 
		string at: (index := index + 1) put: (map at: (v bitAnd: 15) + 1).
	].
	^string
]

{ #category : #server }
TMessageRouter >> removeClient: aClient [
	"Add a new client to my list of clients"
	self logMessage: 'Destroying client: ', (self printClient: aClient).
	clients := clients copyWithout: aClient.
	(autoStop and:[clients isEmpty]) ifTrue:[
		eventQueue nextPut: (MessageSend receiver: self selector: #destroy).
	].

]

{ #category : #proxy }
TMessageRouter >> requiredHeartbeat [
"Answer the heartbeat period that will satisfy the heartbeat requests of all my clients. Answers infinity if nobody needs a heartbeat"

	^ clients inject: Float infinity into: [:min :ea | min min: ea requiredHeartbeat]
]

{ #category : #facets }
TMessageRouter >> revokeMessageFacet: fid [
	"Revoke the facet with the given fid"
	facets removeKey: fid ifAbsent:[].
]

{ #category : #'event loop' }
TMessageRouter >> runEventLoop [
	| msg |
	[true] whileTrue:[
		msg := eventQueue next.
		msg receiver perform: msg selector withArguments: msg arguments.
	].

]

{ #category : #actions }
TMessageRouter >> send: data from: aClient [
	"aClient wants to send, e.g., broadcast a replicated message"
	| msg logMsg |
	msg := TMessageData new.
	msg readFrom: data readStream.
	self isProxy ifTrue: [^ upstream sendMessage: msg].

	self stampMessage: msg.
	self dispatchMessage: msg.
	"log ifNotNil:[
		logMsg := 'SEND: ', (self printClient: aClient), ': ', msg selector.
		log cr; nextPutAll: logMsg; flush.
	]."

]

{ #category : #proxy }
TMessageRouter >> serve: data from: aClient [
"Proxy a serve request from upstream to my children"
	self halt: 'Unimplemented'.
	self flag: #mtf

]

{ #category : #actions }
TMessageRouter >> serversFor: aClient [
"Answer a list of candidate servers that could answer a reply from aClient"

	| serverList |
	"Find a server, e.g., a client with a serve facet"
	serverList := clients select:[:each| each serveFacet notNil].
	"But exclude the client itself - since he asked for the sync he doesn't have it."
	^ serverList copyWithout: aClient.

]

{ #category : #initialize }
TMessageRouter >> shouldLog [
	^false
]

{ #category : #actions }
TMessageRouter >> stampMessage: msg [
	"Put a time stamp on the given message"
	| nextTick delta |
	nextTick := Time millisecondClockValue.
	(nextTick = lastTick or: [self isProxy]) ifFalse:[
		delta := nextTick - lastTick.
		"check for milliseconds clock overflow"
		delta < 0 ifTrue:[delta := 0].
		lastTick := nextTick.
		"update the current time stamp based on the number of msecs elapsed"
		timeStamp := timeStamp + delta.
	].
	msg time: timeStamp.
]

{ #category : #'event loop' }
TMessageRouter >> startEventLoop [
	self stopEventLoop.
	eventLoop := self fork: #runEventLoop at: Processor userSchedulingPriority + 1.
]

{ #category : #'event loop' }
TMessageRouter >> stopEventLoop [
	eventLoop ifNotNil:[eventLoop terminate].
	eventLoop := nil.
]

{ #category : #actions }
TMessageRouter >> sync: data from: aClient [
	"aClient wants to sync, e.g., receive a copy of the replicated state"
	| serverList any resID snapshot requestorFacet replyFacet |
	"Get the response facet"
	requestorFacet := data copyFrom: 1 to: 16.
	resID := data copyFrom: 17 to: data size.


	"first see if I can provide the snapshot myself"
	(self isProxy and: [upstream isServer]) ifTrue: [
		self halt. "untested code path"
		"code adapted from TRemoteController >> serve:from:"
		snapshot := upstream snapshotOrResourceAt: resID.
		snapshot ifNil:[^nil].

		"send snapshot back to client. Fake an incoming data packet"
		replyFacet := TObjectID new.
		aClient syncFacets at: replyFacet put: requestorFacet.
		aClient syncReply: snapshot from: nil facet: replyFacet.

		"and send a dummy message so that the other guy can play catch up"
		^ upstream island future yourself].


	"next see if any of my children can serve the request"
	serverList := self serversFor: aClient.
	(self serversFor: aClient) ifNotEmpty: [
		"choose a server at random for now"
		any := serverList atRandom.
		self logMessage: 'SYNC: ', (self printHex: resID), ' --> ', (self printClient: any).

		"and invoke the sync facet on the server"
		replyFacet := any addMessageFacet: (MessageSend receiver: aClient selector: #syncReply:from:facet:).
		aClient syncFacets at: replyFacet put: requestorFacet.
		^ any outQueue nextPut: (TDatagram facet: any serveFacet data: replyFacet, resID)].


	"finally, try forwarding the request up to my parent"
	self isProxy ifTrue: [
		"code adapted from TRemoteController >> sync:"
		replyFacet := upstream addMessageFacet: (MessageSend
			receiver: aClient
			selector: #syncReply:from:facet:).
		aClient syncFacets at: replyFacet put: requestorFacet.
		^ upstream connection outQueue nextPut: (TDatagram
			facet: (upstream facets at: #sync)
			data: replyFacet, resID)].


	"if we reach here, we don't know where a server is. Send back an empty snapshot"
	self logMessage: 'SYNC: NO SERVERS FOR ', (self printClient: aClient).
	clients do:[:each| self logMessage: '		', (self printClient: each)].
	replyFacet := TObjectID new.
	aClient syncFacets at: replyFacet put: requestorFacet.
	^ aClient syncReply: ByteArray new from: nil facet: replyFacet
]

{ #category : #accessing }
TMessageRouter >> timeStamp [
	^timeStamp
]

{ #category : #accessing }
TMessageRouter >> timeStamp: time [
	timeStamp := time
]

{ #category : #actions }
TMessageRouter >> timeStamp: data from: aClient [
	"aClient wants to change the clock of the router. This probably should be an admin-only facet, once permissions are implemented"
	| stamp replyFacet |
	replyFacet := data copyFrom: 1 to: 16.
	stamp := 0.0 shallowCopy.
	stamp basicAt: 1 put: (data unsignedLongAt: 17 bigEndian: true).
	stamp basicAt: 2 put: (data unsignedLongAt: 21 bigEndian: true).

	self isProxy ifTrue: [self halt: 'Unimplemented'].
	"implement forwarding this message to the parent, and the reply"
	self flag: #mtf.

	self timeStamp: stamp.
	aClient outQueue nextPut: (TDatagram facet: replyFacet data: ByteArray new).
	self logMessage: 'STAMP: ', (self printClient: aClient), ' => ', stamp printString.
]

{ #category : #accessing }
TMessageRouter >> upstream [
	^ upstream
]

{ #category : #accessing }
TMessageRouter >> upstream: aController [
	upstream := aController
]
