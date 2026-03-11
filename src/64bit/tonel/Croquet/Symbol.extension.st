Extension { #name : #Symbol }

{ #category : #'*Croquet-Copier' }
Symbol class >> decodeFromIslandCopierStream: byteStream [
	^(byteStream next: (byteStream nextUInt32)) asString asSymbol.

]

{ #category : #'*Croquet-Copier' }
Symbol >> exportLiteralOnIslandCopier: byteStream [
	byteStream nextUInt32Put: self basicSize.
	byteStream nextPutAll: self asByteArray
]

{ #category : #'*Croquet-Copier' }
Symbol >> exportOnIslandCopier: copier [
	^copier exportLiteral: self
]
