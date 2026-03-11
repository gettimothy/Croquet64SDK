"
(c) 2006 Qwaq Inc. An example controller using no authorization whatsoever. Login name and password are both ignored.
"
Class {
	#name : #TExampleController,
	#superclass : #TRemoteController,
	#instVars : [
		'loginPromise'
	],
	#category : #'Croquet-Router-Controller'
}

{ #category : #constants }
TExampleController class >> defaultPort [
	"Who cares, it's for testing only"
	^55234
]

{ #category : #constants }
TExampleController class >> loginFacet [
	^TObjectID readHexFrom: 'cfa774f53248a0b29e02e5c8c43ba48e'
]

{ #category : #initialize }
TExampleController >> login: userName password: passHash [
	"Perform a login operation. For the example router this is meaningless; all we need to do is to invoke the login facet"
	| facet p |
	status := #authenticating.
	p := loginPromise := TPromise new.

	"Create the response to invoke"
	self revokeFacetCalled: #recvFacets.
	facet := self addFacetCalled: #recvFacets sending: #recvFacets:from: .

	connection outQueue nextPut: (TDatagram facet: TExampleController loginFacet data: facet).
	^p
]

{ #category : #initialize }
TExampleController >> recvFacets: data from: aClient [
	"Receive a list of invokable facets"

	| stream fid |
	self revokeFacetCalled: #recvFacets.
	"Read facets"
	stream := data readStream.
	#(join send sync heartbeat beServer leave timeStamp) do:[:facetName|
		"receive the facet identifiers and map them to the message symbols
		See TExampleRouter>>login:from:"
		fid := stream nextInto: TObjectID nilObjectID.
		fid isZero ifFalse:[facets at: facetName put: fid].
	].
	status := #ready. "to roll"
	loginPromise onResolved: true.
	loginPromise := nil.
]
