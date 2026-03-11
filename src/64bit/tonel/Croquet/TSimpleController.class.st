"
I am a simplified controller making use of the simplified router.

This is a change to the comment to ensure that Squeak Git Browser picks it up and that the commits go to the git server.
"
Class {
	#name : #TSimpleController,
	#superclass : #TRemoteController,
	#instVars : [
		'sessionKey',
		'loginPromise'
	],
	#category : #'Croquet-Router-Controller'
}

{ #category : #constants }
TSimpleController class >> defaultPort [
	"Who cares, it's for testing only"
	^1234
]

{ #category : #actions }
TSimpleController >> listFacets: data from: aClient [
	"Receive a list of invokable facets"
	| stream fid |
	connection sendCypher: (TARC4Cypher key: sessionKey).
	self revokeFacetCalled:  #listFacets.
	"Read facets"
	stream := data readStream.
	#(join send sync heartbeat beServer leave timeStamp) do:[:facetName|
		fid := stream nextInto: TObjectID nilObjectID.
		fid isZero ifFalse:[facets at: facetName put: fid].
	].
	status := #ready. "to roll"
	loginPromise onResolved: true.
	loginPromise := nil.
]

{ #category : #initialize }
TSimpleController >> login: userName password: pwd [
	"Use usrName/pwd for the simple router"
	| userHash passHash |
	userHash := TCryptoRandom hashMessage: userName.
	passHash := pwd isString ifTrue:[TCryptoRandom hashMessage: pwd] ifFalse:[pwd].
	^self userHash: userHash passHash: passHash
]

{ #category : #printing }
TSimpleController >> printOn: aStream [
	super printOn: aStream.
	aStream nextPut: $:.
	aStream print: self senderID.
	aStream print:' '.


]

{ #category : #initialize }
TSimpleController >> userHash: userHash passHash: passHash [
	"Use usrName/pwd for the simple router"
	| loginFacet listFacet cryptKey cryptFacet cypher p |
	p := loginPromise := TPromise new.
	status := #authenticating.

	self revokeFacetCalled: #listFacets.

	"Create login facet"
	loginFacet := TCryptoRandom arc4: userHash key: passHash.

	"Create new session key"
	sessionKey := TObjectID for: 'Session'.

	"Install decoding cypher"
	connection recvCypher: (TARC4Cypher key: sessionKey).

	listFacet := self addFacetCalled: #listFacets sending: #listFacets:from:.

	"Encode session key and list facet"
	cryptKey := sessionKey shallowCopy.
	cryptFacet := listFacet shallowCopy.
	cypher := TARC4Cypher key: passHash.
	cypher process: cryptKey.
	cypher process: cryptFacet.

	"Create a promise so client code gets informed when listing complete"
	connection outQueue nextPut: (TDatagram facet: loginFacet data: userHash, cryptKey, cryptFacet).
	^p
]

{ #category : #initialize }
TSimpleController >> userName: usrName password: pwd [
	"Obsolete."
	^self login: usrName password: pwd
]
