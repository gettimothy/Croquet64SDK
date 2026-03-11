"
Instance variables:
	router		<TMessageRouter>	The router
	recvFacet	<TObjectID>			The recv: facet which allows me to receive msgs.
	syncFacets	<Dictionary: TObjectID -> TObjectID>	Maps incoming sync reply facets to outgoing reply facets.
	serveFacet	<TObjectID>			The serve: facet which allows me to recv a snapshot.
	tickFacet	<TObjectID>			The tick facet which allows me to get time information.
	listFacet		<TObjectID>			The list: facet which allows me to list other facets.

"
Class {
	#name : #TMessageRouterClient,
	#superclass : #TMessageRelay,
	#instVars : [
		'router',
		'recvFacet',
		'syncFacets',
		'serveFacet',
		'tickFacet',
		'listFacet',
		'tickPeriod',
		'heartbeat',
		'tickMsg'
	],
	#category : #'Croquet-Router-Common'
}

{ #category : #initialize }
TMessageRouterClient >> destroy [
	router ifNotNil:[router removeClient: self].
	self stopHeartbeat.
	super destroy.

]

{ #category : #initialize }
TMessageRouterClient >> handleError: exception stack: longStack [
	router logError: exception from: self stack: longStack.
	super handleError: exception stack: longStack.
]

{ #category : #initialize }
TMessageRouterClient >> initialize [
	super initialize.
	tickMsg := TMessageData new.
	tickPeriod := 1000.
	syncFacets := Dictionary new.
]

{ #category : #accessing }
TMessageRouterClient >> listFacet [
	^listFacet
]

{ #category : #accessing }
TMessageRouterClient >> listFacet: aFacet [
	listFacet := aFacet.
]

{ #category : #accessing }
TMessageRouterClient >> recvFacet [
	^recvFacet
]

{ #category : #accessing }
TMessageRouterClient >> recvFacet: aFacet [
	recvFacet := aFacet
]

{ #category : #accessing }
TMessageRouterClient >> requiredHeartbeat [
"Answer the heartbeat period that will satisfy my client's heartbeat request. Answers infinity if they don't need a heartbeat"

	^ tickPeriod ifNil: [Float infinity]
]

{ #category : #accessing }
TMessageRouterClient >> router [
	^router
]

{ #category : #accessing }
TMessageRouterClient >> router: aRouter [
	router := aRouter
]

{ #category : #heartbeat }
TMessageRouterClient >> runHeartbeat [
	"Run the heartbeat process"
	| lastTick nextTick delta delay timeStamp |
	lastTick := router lastTick.
	timeStamp := router timeStamp.
	delay := Delay forMilliseconds: tickPeriod.
	[true] whileTrue:[
		"See if we've exceeded the period between ticks"
		nextTick := Time millisecondClockValue.
		router timeStamp > timeStamp ifTrue:[
			timeStamp := router timeStamp.
			lastTick := router lastTick.
		].
		delta := nextTick - lastTick.
		delta < 0 ifTrue:[delta := tickPeriod]. "clock overflow, send tick now"
		delta >= tickPeriod ifTrue:[
			tickFacet ifNotNil:[
				delta := nextTick - lastTick.
				"check for milliseconds clock overflow"
				delta < 0 ifTrue:[delta := 0].
				lastTick := nextTick.
				"Schedule message with router so serialize time stamps"
				router eventQueue nextPut: (MessageSend
					receiver: self
					selector: #sendTick
					arguments: #()).
			].
			delta := 0.
		].
		delay setDelayDuration: tickPeriod - delta.
		delay wait.
	].
]

{ #category : #heartbeat }
TMessageRouterClient >> sendTick [
	| timeStamp data |
	router stampMessage: tickMsg.
	timeStamp := tickMsg time.
	data := ByteArray new: 8.
	data unsignedLongAt: 1 put: (timeStamp basicAt: 1) bigEndian: true.
	data unsignedLongAt: 5 put: (timeStamp basicAt: 2) bigEndian: true.
	outQueue nextPut: (TDatagram facet: tickFacet data: data).

]

{ #category : #accessing }
TMessageRouterClient >> serveFacet [
	^serveFacet
]

{ #category : #accessing }
TMessageRouterClient >> serveFacet: fid [
	serveFacet := fid.
]

{ #category : #heartbeat }
TMessageRouterClient >> startHeartbeat [
	"Start the heart beat process"
	self stopHeartbeat.
	heartbeat := self fork: #runHeartbeat at: Processor userSchedulingPriority + 1.
]

{ #category : #heartbeat }
TMessageRouterClient >> stopHeartbeat [
	"Start the heart beat process"
	heartbeat ifNotNil:[heartbeat terminate].
	heartbeat := nil.

]

{ #category : #accessing }
TMessageRouterClient >> syncFacets [
	^syncFacets
]

{ #category : #actions }
TMessageRouterClient >> syncReply: data from: aClient facet: facet [
	"Reply with snapshot data"
	| replyFacet |
	self revokeMessageFacet: facet.
	replyFacet := syncFacets removeKey: facet.
	router logMessage: 'SYNC: ', (router printClient: self), '  <-- ', data size asStringWithCommas,' bytes'.
	self outQueue nextPut: (TDatagram facet: replyFacet data: data)
]

{ #category : #accessing }
TMessageRouterClient >> tickFacet [
	^tickFacet
]

{ #category : #accessing }
TMessageRouterClient >> tickFacet: aFacet [
	tickFacet := aFacet.
]

{ #category : #accessing }
TMessageRouterClient >> tickPeriod [
	"Answer the tick period (heartbeat rate) for this client"
	^tickPeriod
]

{ #category : #accessing }
TMessageRouterClient >> tickPeriod: aNumber [
	"Set the tick period (heartbeat rate) for this client"
	tickPeriod := aNumber
]
