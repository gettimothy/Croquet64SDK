Extension { #name : #ByteArray }

{ #category : #'*Croquet-Kernel-Objects' }
ByteArray >> asTObjectID [
	^(TObjectID new: self size)
		replaceFrom: 1 to: self size with: self startingAt: 1;
		yourself
]

{ #category : #'*Croquet-Kernel-printing' }
ByteArray >> hexLowerCase [
	| stream |
	stream := '' writeStream.
	self do: [ :each |
		stream
			nextPut: ('0123456789abcdef' at: each // 16 + 1);
			nextPut: ('0123456789abcdef' at: each \\ 16 + 1)].
	^ stream contents
]
