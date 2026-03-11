"
I am a simplified router which exposes all the facets if provided with the right login facet. I can be used for testing Croquet in an environment where actual authorization schemes haven't been chosen. For now, TSimpleRouter can be provided with a set of user names/passwords or their md5 hashes for authentification.

The model provided here is overly simplified since we NEVER want to give unrestricted access to anything in a real-life use. But for now it is convenient while we're looking for better ways of doing it.

"
Class {
	#name : #TSimpleRouter,
	#superclass : #TMessageRouter,
	#instVars : [
		'passwords',
		'login'
	],
	#category : #'Croquet-Router-Simple'
}

{ #category : #login }
TSimpleRouter >> addUserHash: userHash passHash: passHash [
	
	passwords at: userHash put: passHash.
	login := TCryptoRandom arc4: userHash key: passHash.
	facets at: login put: (self messageFacetNamed: #login:from:)
]

{ #category : #login }
TSimpleRouter >> addUserName: usrName password: password [
	| userHash passHash |
	userHash := TCryptoRandom hashMessage: usrName.
	password isString 
		ifTrue:[passHash := TCryptoRandom hashMessage: password] 
		ifFalse:[passHash := password].
	^self addUserHash: userHash passHash: passHash
]

{ #category : #initialize }
TSimpleRouter >> initialize [
	super initialize.
	passwords := Dictionary new.
]

{ #category : #actions }
TSimpleRouter >> login: data from: aClient [
	"aClient wants to login, e.g., authenticate itself. Format:
		[ 1 .. 16] MD5 hash of user name
		[17 .. 32] RC4 encrypted session key
		[33 .. 48] RC4 encrypted listFacets id
	Once session key is established it will be used for both directions.
	"
	| userHash passHash sessionKey listFacet cypher result |
	userHash := data copyFrom: 1 to: 16.
	passHash := self lookupHash: userHash asTObjectID ifAbsent:[
		^self error: 'Unknown user with hash: ', userHash
	].
	"self logStream cr ; show: 'client connected: ', (self printClient: aClient)."
	Transcript show:  'client connected: ', (self printClient: aClient).
	sessionKey := data copyFrom: 17 to: 32.
	listFacet := data copyFrom: 33 to: 48.

	"Decrypt session key and list facet"
	cypher := TARC4Cypher key: passHash.
	cypher process: sessionKey.
	cypher process: listFacet.
	aClient recvCypher: (TARC4Cypher key: sessionKey).
	aClient sendCypher: (TARC4Cypher key: sessionKey).

	"And list the facets for this client"
	result := 
		(facets at: #joinFacet),
		(facets at: #sendFacet),
		(facets at: #syncFacet),
		(facets at: #heartbeatFacet),
		(facets at: #beServerFacet),
		(facets at: #leaveFacet),
		(facets at: #timeStampFacet).
	aClient outQueue nextPut: (TDatagram facet: listFacet data: result).
]

{ #category : #login }
TSimpleRouter >> lookupHash: userHash ifAbsent: aBlock [
^passwords associations first value.
]
