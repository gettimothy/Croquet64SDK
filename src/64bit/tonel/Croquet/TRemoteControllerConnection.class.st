"
A message relay used as remote controller connection.

Instance variables:
	controller		<TRemoteController>				The remote controller
	networkQueue	<SharedQueue of TMessageData>	The island messages recieved on this connection
"
Class {
	#name : #TRemoteControllerConnection,
	#superclass : #TMessageRelay,
	#instVars : [
		'status',
		'controller',
		'networkQueue',
		'promises',
		'backDoor',
		'isServer',
		'heartbeat'
	],
	#category : #'Croquet-Router-Controller'
}

{ #category : #accessing }
TRemoteControllerConnection >> allPromisesEmpty [

	^ promises isEmpty
]

{ #category : #accessing }
TRemoteControllerConnection >> backDoor [
	^backDoor
]

{ #category : #accessing }
TRemoteControllerConnection >> backDoor: aMessageRouter [
	backDoor := aMessageRouter
]

{ #category : #actions }
TRemoteControllerConnection >> beServer [
	"Act as a server, e.g., a participant trusted to replicate an island."
	isServer := true.
	self ensureServeFacet
]

{ #category : #accessing }
TRemoteControllerConnection >> controller [
	^controller
]

{ #category : #accessing }
TRemoteControllerConnection >> controller: aController [
	controller := aController.
]

{ #category : #initialize }
TRemoteControllerConnection >> destroy [
	controller ifNotNil:[controller releaseConnection: self].
	super destroy.
]

{ #category : #actions }
TRemoteControllerConnection >> ensureServeFacet [
	"Act as a server, e.g., a participant trusted to replicate an island."
	| joinFacet serveFacet |
	"Revoke the prior #recv/serve facets"
	serveFacet := facets at: #serve ifAbsent:[nil].
	self flag: #mtf. "revoked too early"
	serveFacet ifNotNil:[self revokeMessageFacet: serveFacet].

	"Create a new #serve facet"
	serveFacet := self addMessageFacet:
		(controller messageFacetNamed: #serve:from:).
	facets at: #serve put: serveFacet.

	joinFacet := facets at: #beServer.
	outQueue nextPut: (TDatagram facet: joinFacet data: serveFacet).
]

{ #category : #actions }
TRemoteControllerConnection >> heartbeat: tickPeriod [
	"HEARTBEAT: Request period update information from the router"
	| tickFacet heartbeatFacet tickData |
	heartbeat := tickPeriod.
	self flag: #mtf. "implement turning off the heartbeat"
	tickPeriod = Float infinity ifTrue: [^ self].

	"--Check to be sure we have the facet...if not we probably don't have permissions
		to use this function, so just exit silently. Maybe we should throw a permissions
		exception?"
	heartbeatFacet := facets at: #heartbeat ifAbsent: [^self].
	heartbeatFacet isZero
		ifTrue: [ ^self ].
	"Revoke the prior tick facet"
	self flag: #mtf. "This facet is revoked too early. We may receive a tick between now and when the new heartbeat starts. Need a heartbeat reply message and revoke on promise completion"
	tickFacet := facets at: #tick ifAbsent:[nil].
	tickFacet ifNil:[
		"Create a new #tick facet"
		tickFacet := self addMessageFacet: 
			(controller messageFacetNamed: #tick:from:).
		facets at: #tick put: tickFacet].
	tickData := ByteArray new: 4.
	tickData unsignedLongAt: 1 put: tickPeriod bigEndian: true.
	outQueue nextPut: (TDatagram facet: heartbeatFacet data: tickFacet, tickData).
]

{ #category : #initialize }
TRemoteControllerConnection >> initialize [
	super initialize.
	promises := Dictionary new.
]

{ #category : #actions }
TRemoteControllerConnection >> join [
	"JOIN: Request to receive messages for this island."
	| recvFacet joinFacet respFacet joinPromise |
	"Revoke the prior receive facet"
	recvFacet := facets at: #recv ifAbsent:[nil].
	recvFacet ifNotNil:[self revokeMessageFacet: recvFacet].
	self flag: #mtf. "This facet is revoked too early. We may receive a message between now and when the new join completes"
	"Create a new #recv facet"
	recvFacet := self addMessageFacet:  
		(controller messageFacetNamed: #recv:from:).
	facets at: #recv put: recvFacet.

	"Create response facet"
	respFacet := self addMessageFacet: 
		(controller messageFacetNamed: #joinComplete:from:facet:).
	joinPromise := TPromise new.
	promises at: respFacet put: joinPromise.

	joinFacet := facets at: #join.
	outQueue nextPut: (TDatagram facet: joinFacet data: recvFacet, respFacet).
	^joinPromise
]

{ #category : #accessing }
TRemoteControllerConnection >> networkQueue [
	^networkQueue
]

{ #category : #accessing }
TRemoteControllerConnection >> networkQueue: aSharedQueue [
	networkQueue := aSharedQueue
]

{ #category : #accessing }
TRemoteControllerConnection >> promises [
	^ promises
]

{ #category : #accessing }
TRemoteControllerConnection >> promises: aDictionary [
	promises := aDictionary
]

{ #category : #actions }
TRemoteControllerConnection >> sync [
	"SYNC: Request a copy of the island from the router."
	^self sync: controller sessionID
]

{ #category : #actions }
TRemoteControllerConnection >> sync: resID [
	"SYNC: Request a copy of some resource from the router."
	| facet syncPromise |
	facet := self addMessageFacet: 
		(controller messageFacetNamed: #sync:from:facet:).
	syncPromise := promises at: facet put: TPromise new.
	outQueue nextPut: (TDatagram facet: (facets at: #sync) data: facet, resID).
	^syncPromise
]
