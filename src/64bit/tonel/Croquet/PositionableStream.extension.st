Extension { #name : #PositionableStream }

{ #category : #'*Croquet-Copier' }
PositionableStream >> nextBytesInto: byteObject [

	| bytes |
	bytes := self next: byteObject basicSize.
	byteObject replaceFrom: 1 to: bytes size with: bytes startingAt: 1.
	^byteObject
]

{ #category : #'*Croquet-Copier' }
PositionableStream >> nextUInt32 [
	"Read a 32-bit signed integer from the next 4 bytes"
	^(self next: 4) unsignedLongAt: 1 bigEndian: true
]

{ #category : #'*Croquet-Copier' }
PositionableStream >> nextUInt32Put: int32 [
	"Write a signed integer to the next 4 bytes"
	^self nextPutAll: ((ByteArray new: 4) unsignedLongAt: 1 put: int32 bigEndian: true; yourself).
]

{ #category : #'*Croquet-Copier' }
PositionableStream >> readWordsInto: aBitmap [ 
	| blt string |
	string := self next: aBitmap basicSize * 4.
	blt := (BitBlt current toForm: (Form new hackBits: aBitmap)) 
				sourceForm: (Form new hackBits: string).
	blt combinationRule: Form over.  "store"
	blt sourceX: 0; sourceY:  0; height: aBitmap basicSize; width: 4.
	blt destX: 0; destY: 0.
	blt copyBits.
	^ aBitmap

]

{ #category : #'*Croquet-Copier' }
PositionableStream >> storeWordsFrom: aCollection [
	"Write the argument a word-like object in big endian format on the receiver.
	May be used to write other than plain word-like objects (such as ColorArray)."
	| bytes |
	bytes := ByteArray new: aCollection basicSize * 4.
	(Form new hackBits: aCollection) displayOn: (Form new hackBits: bytes).
	self nextPutAll: bytes.
	^aCollection
]

{ #category : #'*Croquet-Objects' }
PositionableStream >> upToAnyOf: aCharacterSet [ 
	"Answer string until aCharacterSet found. The answer INCLUDES the 
	character "
	"'test' readStream upToAnyOf: {$e} asCharacterSet"
	| pos buffer count |
	pos := self position.
	buffer := self next: 100.
	(count := String
					findFirstInString: buffer
					inSet: aCharacterSet byteArrayMap
					startingAt: 1) > 0
		ifTrue: [self position: pos + count.
			^ buffer copyFrom: 1 to: count].
	self atEnd
		ifTrue: ["Never found it, and hit end of file"
			^ buffer , Character end asString].
	"Never found it, but there's more..."
	^ buffer
		, (self upToAnyOf: aCharacterSet)
]
