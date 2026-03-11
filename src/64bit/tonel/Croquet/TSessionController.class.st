"
(c) 2006 Qwaq Inc. TSessionController provides authentication based on the fact that both router and controller share a secret (the password hash) which can be used to initiate a secure connection. To log in, the controller only sends the user name to which the router responds with a challenge - namely an encrypted version of the session key and the list facet (both of which are XORed against the password hash). The controller then requests a list of the available facets which, once the router responds to it, completes the authentification phase. Some interesting notes:
* this scheme never transfers either plain or hashes of passwords over the wire
* the only way to determine whether you responded correctly to the challenge by the router is to see whether the facets are actually listed - if the controller just closes the connection you must assume that password is incorrect

Instance variables:
	password	<TSecureID>	The password hash.
"
Class {
	#name : #TSessionController,
	#superclass : #TRemoteController,
	#instVars : [
		'password',
		'loginPromise'
	],
	#category : #'Croquet-Router-Controller'
}

{ #category : #constants }
TSessionController class >> defaultPort [
	"Need a real port here..."
	^4242
]

{ #category : #constants }
TSessionController class >> loginFacet [
	^TObjectID readHexFrom: 'ec7fa3fda4524733b607f1ec6f42a24c'.
]

{ #category : #actions }
TSessionController >> challenge: data from: aConnection [
	"Router sends challenge to start this session. Format:
		[ 1 .. 16] - Encrypted session key
		[17 .. 32] - Encrypted list facet
	After the session key has been decrypted, we can make full use the connection."
	| facet listFacet sessionKey |

	"Revoke old startSession facet"
	facet := facets at: #challenge ifAbsent:[nil].
	facet ifNotNil:[self revokeMessageFacet: facet].

	"Decode session key and listFacet"
	sessionKey := password bitXor: (data copyFrom: 1 to: 16).
	listFacet := password bitXor: (data copyFrom: 17 to: 32).
	password := nil. "don't need that any longer"

	"Set up the cyphers"
	connection sendCypher: (TARC4Cypher key: sessionKey).
	connection recvCypher: (TARC4Cypher key: sessionKey).

	"Create the response to invoke"
	facet := facets at: #recvFacets ifAbsent:[nil].
	facet ifNotNil:[self revokeMessageFacet: facet].
	facet := self addMessageFacet: #recvFacets:from:.
	facets at: #recvFacets put: facet.

	connection outQueue nextPut: (TDatagram facet: listFacet data: facet).
]

{ #category : #initialize }
TSessionController >> login: userName password: passHash [
	"Perform a login with user, password and session ID. Note that login must be performed as the very first step after connecting to the router since it will be used to list the remote facets."
	| data responseFacet utf8Name loginFacet p |
	status := #authenticating.
	p := loginPromise := TPromise new.
	password := passHash.
	password isString ifTrue:[password := TCryptoRandom hashMessage: password].

	"Revoke prior startSession facet"
	responseFacet := facets at: #challenge ifAbsent:[nil].
	responseFacet ifNotNil:[self revokeMessageFacet: responseFacet].

	"Create a new challenge facet"
	responseFacet := self addMessageFacet: #challenge:from:.
	facets at: #challenge put: responseFacet.

	utf8Name := userName isoToUtf8.
	data := responseFacet, utf8Name.
	loginFacet := TSessionController loginFacet.
	connection outQueue nextPut: (TDatagram facet: loginFacet data: data).
	^p
]

{ #category : #accessing }
TSessionController >> password [
	"Answer the password hash"
	^password
]

{ #category : #accessing }
TSessionController >> password: aByteArray [
	"Set the password hash"
	password := aByteArray.
]

{ #category : #actions }
TSessionController >> recvFacets: data from: aConnection [
	"Receive a list of invokable facets"
	| facet stream fid |
	facet := facets at: #recvFacets.
	self revokeMessageFacet: facet.  "revoke recvFacets:from:"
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
