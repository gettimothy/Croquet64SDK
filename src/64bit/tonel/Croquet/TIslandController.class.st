"
I control an island's execution.

Instance variables:
	status			<Symbol>			A symbol indicating the status of the controller:
		#closed			- Unconnected
		#connecting		- Trying to connect to a router
		#authenticating	- Authenticating a user
		#ready				- Connected and ready to use.
		#invalid			- Something went really, really wrong.
	log				<Stream>			A log stream for debug messages.
	island			<TIsland>			The island I am responsible for.
	eventQueue	<SharedQueue of MessageSend>	The shared queue holding the messages for
															the event loop.
	eventLoop		<Process>		The process handling messages in the queue.
	networkQueue	<SharedQueue of TMessageData>	The queue of messages to send into the island
	facets			<Dictionary>		A dictionary storing two kinds of data on facets, depending on key:
		<TObjectID -> MessageSend>	Maps a facet ID to a message and reciever to invoke
		<Symbol -> TObjectID>			Maps a convenient name to a facet ID (not necessarily
											one I understand)
	mutex			<TMutex>			The mutex used to gain exclusive access to an island.
	senderID		<TObjectID>		This controller's sender ID.
"
Class {
	#name : #TIslandController,
	#superclass : #TObject,
	#instVars : [
		'status',
		'log',
		'island',
		'eventQueue',
		'eventLoop',
		'networkQueue',
		'facets',
		'mutex',
		'senderID',
		'gcData',
		'messageRecorder'
	],
	#classVars : [
		'AccessProtect',
		'Registry'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #accessing }
TIslandController class >> controllerWithID: id [
	^AccessProtect critical:[Registry at: id ifAbsent:[nil]]
]

{ #category : #accessing }
TIslandController class >> initialize [
	"TRemoteController initialize"
	AccessProtect := TMutex new.
	Registry := WeakValueDictionary new.
]

{ #category : #facets }
TIslandController >> addFacetCalled: symbolName sending: selector [

	| msgFacet |
	msgFacet := self addMessageFacet: selector.
	facets at: symbolName put: msgFacet.
	^msgFacet

]

{ #category : #facets }
TIslandController >> addMessageFacet: aFacet [
	"Add the given message send as a facet under the provided 128 bit id"
	| fid msgSend |
	aFacet isSymbol 
		ifTrue:[msgSend := self messageFacetNamed: aFacet]
		ifFalse:[msgSend := aFacet].
	fid := TObjectID for: 'Facet'.
	facets at: fid put: msgSend.
	^fid
]

{ #category : #actions }
TIslandController >> advanceTo: newTime [
  
	island ifNil:[^nil]. "we are probably still sync-ing"
	self processMessages. "process all the messages thus far"
	island send:[:obj| obj advanceTo: newTime].
]

{ #category : #actions }
TIslandController >> beServer [
	"Act as a server, e.g., a participant trusted to replicate an island."
	^self subclassResponsibility
]

{ #category : #accessing }
TIslandController >> cacheManager [
	"Backstop"
	^nil
]

{ #category : #accessing }
TIslandController >> cacheManager: aCacheMgr [
	"Backstop"
	^nil
]

{ #category : #locking }
TIslandController >> critical: aBlock [
	"Aquire exclusive access to the island for the duration of aBlock"
	^mutex critical: aBlock
]

{ #category : #initialize }
TIslandController >> destroy [
	AccessProtect critical:[Registry removeKey: senderID ifAbsent:[]].
	status := #invalid.
	self stopEventLoop.
	self withGcDataDo: [ : aGcData | aGcData controller: nil].
	gcData := nil.

]

{ #category : #accessing }
TIslandController >> eventQueue [
	^eventQueue
]

{ #category : #accessing }
TIslandController >> facets [
	^facets
]

{ #category : #accessing }
TIslandController >> facets: aMap [
	facets := aMap
]

{ #category : #accessing }
TIslandController >> gcData [

	^gcData
]

{ #category : #accessing }
TIslandController >> gcData: aGcData [

	gcData := aGcData

	
]

{ #category : #actions }
TIslandController >> heartbeat: tickPeriod [
	"HEARTBEAT: Request period update information from the router"
	^self subclassResponsibility
]

{ #category : #initialize }
TIslandController >> initialize [
	super initialize.
	status := #invalid. "default - subclasses should change status if appropriate"
	senderID := TObjectID for: self.
	AccessProtect critical:[Registry at: senderID put: self].
	mutex := TMutex new.
	eventQueue := SharedQueue new.
	networkQueue := SharedQueue new.
	facets := Dictionary new.
	self startEventLoop.

]

{ #category : #accessing }
TIslandController >> island [
	^island
]

{ #category : #accessing }
TIslandController >> island: anIsland [
	self shutdownIslandSignalHandlers.
	island := anIsland.
	self setupIslandSignalHandlers.
]

{ #category : #initialize }
TIslandController >> islandClass [

	^TIsland
]

{ #category : #actions }
TIslandController >> join [
	"JOIN: Request to receive messages for this island."
	^self subclassResponsibility
]

{ #category : #actions }
TIslandController >> leave [
	"LEAVE: Request no more messages for this island."
	^self subclassResponsibility
]

{ #category : #printing }
TIslandController >> logControllerTMessage: msg [
]

{ #category : #actions }
TIslandController >> measureRoundtrip: msg [
]

{ #category : #facets }
TIslandController >> messageFacetNamed: aSelector [
	"Create and answer an invokable facet for the given selector"
	^MessageSend receiver: self selector: aSelector
]

{ #category : #locking }
TIslandController >> mutex [
	^mutex
]

{ #category : #initialize }
TIslandController >> newIsland [
	"Create and install new island for this controller."
	| newIsland |
	newIsland := self islandClass new.
	newIsland send:[:obj| obj controller: self].
	self island: newIsland.
	^island
]

{ #category : #printing }
TIslandController >> printExtrasOn: aStream [
	aStream nextPut:$(.
	aStream nextPutAll: status asString.
	aStream nextPut:$).

]

{ #category : #printing }
TIslandController >> printOn: aStream [
	super printOn: aStream.
	self printExtrasOn: aStream.

]

{ #category : #actions }
TIslandController >> processMessages [
	"Process pending messages for this island"
	| nextMsg |
	island ifNil:[^nil]. "we are probably still sync-ing"
	self critical:[
		"Get the next message from the (concurrent) network queue"
		[nextMsg := networkQueue nextOrNil.
		nextMsg == nil] whileFalse:[
			"And have the island decode, schedule, and update to that message"
			island send:[:obj| obj decodeScheduleAndExecute: nextMsg].
		].
	].

]

{ #category : #initialize }
TIslandController >> reflectReplicateValues: valueRef  into:  ocRef [

	ocRef future addLast: ( self senderID copy  ->  valueRef value).
]

{ #category : #debugging }
TIslandController >> relatedRefOwnersToIsland [

	| myFarRefOwners |
	myFarRefOwners := IdentitySet new.
	TFarRef allFarRefs
		allForIsland: island
		do: [ :each |
			myFarRefOwners addAll: (each inboundPointers)
		].
	^myFarRefOwners
]

{ #category : #snapshot }
TIslandController >> restore: data [
	"Restore a snapshot of an island"
	| reader newIsland |
	reader := TSnapshotReader new.
	newIsland := reader readObjectFrom: data readStream.
	newIsland send:[:obj| obj controller: self].
	^newIsland


"
	| newIsland refId |
	newIsland := super restore: data.
	restoringFromCache = true \ifTrue: [
		refId := newIsland myName.
		newIsland send: [:i | i compactNameMap: refId.].
		self setRouterTime: (newIsland get: #time).
	].
	^newIsland."
]

{ #category : #snapshot }
TIslandController >> restore: data newIslandId: islandID [
	"Restore a snapshot of an island"
	| reader newIsland oldId idsToChange |
	reader := TSnapshotReader new.
	newIsland := reader readObjectFrom: data readStream.
	newIsland send:[:obj| obj controller: self].
	self setupIslandSignalHandlers.
	islandID
		ifNotNil: [
			oldId := newIsland get: #id.
			idsToChange := TObjectID allInstances select: [ :eachTObjectID | eachTObjectID == oldId].
			idsToChange do: [ :eachId |  "@@@@@ swap new ids with old ids?" ].
		].
	^newIsland


"
	| newIsland refId |
	newIsland := super restore: data.
	restoringFromCache = true \ifTrue: [
		refId := newIsland myName.
		newIsland send: [:i | i compactNameMap: refId.].
		self setRouterTime: (newIsland get: #time).
	].
	^newIsland."
]

{ #category : #facets }
TIslandController >> revokeFacetCalled: symbolName [

	| nameFacet |
	nameFacet := facets at: symbolName ifAbsent:[nil].
	nameFacet ifNotNil:[self revokeMessageFacet: nameFacet].

]

{ #category : #facets }
TIslandController >> revokeMessageFacet: fid [
	"Revoke the facet with the given fid"
	facets removeKey: fid ifAbsent:[].
]

{ #category : #actions }
TIslandController >> routerStamp: timeValue [
	"ROUTERSTAMP: Change the router's time stamp"
	^self subclassResponsibility
]

{ #category : #'event loop' }
TIslandController >> runEventLoop [
	| msg |
	[true] whileTrue:[
		msg := eventQueue next.
		messageRecorder
			ifNotNilDo: [ :x | x recordMsg: msg].
		msg receiver perform: msg selector withArguments: msg arguments.
	].

]

{ #category : #actions }
TIslandController >> sendMessage: aTMessageData [
	"SEND: Broadcast a message to all participants."
	^self subclassResponsibility
]

{ #category : #accessing }
TIslandController >> senderID [
	^senderID
]

{ #category : #accessing }
TIslandController >> senderID: aTObjectID [
	senderID := aTObjectID
]

{ #category : #accessing }
TIslandController >> sessionID [
	"Backstop"
	^nil
]

{ #category : #initialize }
TIslandController >> setupIslandSignalHandlers [

	island ifNotNil: [ self runScript: #reflectReplicateValues:into: when: {island . #collectReplicateValues}. ]

]

{ #category : #initialize }
TIslandController >> shutdown [

	Transcript show: '{CONTROLLER-SHUTDOWN}'.
	self shutdownIslandSignalHandlers.
]

{ #category : #initialize }
TIslandController >> shutdownIslandSignalHandlers [

	island ifNotNil: [ "island" self stopScript: #reflectReplicateValues:into: ]
]

{ #category : #snapshot }
TIslandController >> snapshot [
	"Create a snapshot of this island"
	| writer file |
	self critical:[
		writer := TSnapshotWriter new.
		"Prepare the island for saving"
		"island ifNil:[self newIsland]."
		island send:[:obj| obj controller: nil].
		writer snapshot: island.
		writer failed ifTrue:[^nil].
		file := (ByteArray new: 4000) writeStream.
		writer saveObjectOn: file.
		self log info: ('Snapshot Size:' , file size printString).
		island send:[:obj| obj controller: self].
	].
	^file contents
]

{ #category : #'event loop' }
TIslandController >> startEventLoop [
	self stopEventLoop.
	eventLoop := self fork:  #runEventLoop at: Processor userSchedulingPriority + 1.
]

{ #category : #initialize }
TIslandController >> startRecieving [
"Start recieving messages on this connection using the recommended settings"

	| p |
	p := self join.			"receive messages"
	p wait. "see above"
	self heartbeat: 20.
	self beServer.	"act as server"
]

{ #category : #accessing }
TIslandController >> status [
	^status
]

{ #category : #'event loop' }
TIslandController >> stopEventLoop [
	eventLoop ifNotNil:[eventLoop terminate].
	eventLoop := nil.
]

{ #category : #actions }
TIslandController >> sync [
	"SYNC: Request a copy of the island from the router."
	^self subclassResponsibility
]

{ #category : #actions }
TIslandController >> sync: resID [
	"SYNC: Request a copy of some resource from the router."
	^self subclassResponsibility
]

{ #category : #initialize }
TIslandController >> turnLoggingOff [

	log := nil
]

{ #category : #initialize }
TIslandController >> turnLoggingOn [

	log := true
]

{ #category : #accessing }
TIslandController >> withGcDataDo: doBlock [

	^gcData ifNotNil: [ doBlock value: gcData]
]
