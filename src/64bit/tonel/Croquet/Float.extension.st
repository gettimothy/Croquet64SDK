Extension { #name : #Float }

{ #category : #'*Croquet-Copier' }
Float class >> decodeFromIslandCopierStream: byteStream [
	| lit value |
	lit := byteStream next: 8.
	value := 0 asFloat.
	value basicAt: 1 put: (lit unsignedLongAt: 1 bigEndian: true).
	value basicAt: 2 put: (lit unsignedLongAt: 5 bigEndian: true).
	^value
]

{ #category : #'*Croquet-Copier' }
Float >> exportLiteralOnIslandCopier: byteStream [
	| lit |
	lit := ByteArray new: 8.
	lit unsignedLongAt: 1 put: (self basicAt: 1) bigEndian: true.
	lit unsignedLongAt: 5 put: (self basicAt: 2) bigEndian: true.
	byteStream nextPutAll: lit.
]

{ #category : #'*Croquet-Copier' }
Float >> exportOnIslandCopier: copier [
	^copier exportLiteral: self
]
