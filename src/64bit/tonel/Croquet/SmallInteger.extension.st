Extension { #name : #SmallInteger }

{ #category : #'*Croquet-Copier' }
SmallInteger class >> decodeFromIslandCopierStream: byteStream [
	^byteStream nextInt32
]

{ #category : #'*Croquet-Copier' }
SmallInteger >> exportLiteralOnIslandCopier: byteStream [
	byteStream nextInt32Put: self.
]

{ #category : #'*Croquet-Copier' }
SmallInteger >> exportOnIslandCopier: copier [
	^copier exportLiteral: self
]
