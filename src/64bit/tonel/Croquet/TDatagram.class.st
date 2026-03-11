"
I am a simple datagram representation which allows to decouple the facet and the argument data (and reuse the data in many datagrams).

Instance variables:
	facet	<TObjectID>	The facet to invoke.
	data	<ByteArray>	The arguments for the invokation.
"
Class {
	#name : #TDatagram,
	#superclass : #Object,
	#instVars : [
		'facet',
		'data',
		'complete'
	],
	#category : #'Croquet-Router-Common'
}

{ #category : #'instance creation' }
TDatagram class >> facet: aFacet data: bytes [
	^self new facet: aFacet data: bytes
]

{ #category : #'instance creation' }
TDatagram class >> facet: aFacet data: bytes complete: aBlock [
	^self new
		facet: aFacet data: bytes complete: aBlock
]

{ #category : #accessing }
TDatagram >> complete [
	"Answer the completion block for the receiver"
	^complete
]

{ #category : #accessing }
TDatagram >> complete: aBlock [
	"Set the completion block for the receiver"
	complete := aBlock
]

{ #category : #accessing }
TDatagram >> data [
	^data
]

{ #category : #accessing }
TDatagram >> data: bytes [
	data := bytes.
]

{ #category : #accessing }
TDatagram >> facet [
	^facet
]

{ #category : #accessing }
TDatagram >> facet: aTObjectID [
	facet := aTObjectID
]

{ #category : #initialize }
TDatagram >> facet: aFacet data: bytes [
	facet := aFacet.
	data := bytes.
]

{ #category : #initialize }
TDatagram >> facet: aFacet data: bytes complete: aBlock [
	facet := aFacet.
	data := bytes.
	complete := aBlock.
]
