Extension { #name : #UndefinedObject }

{ #category : #'*Croquet-Copier' }
UndefinedObject class >> decodeFromIslandCopierStream: byteStream [
	^nil
]

{ #category : #'*Croquet-Copier' }
UndefinedObject >> exportLiteralOnIslandCopier: byteStream [
	"Do nothing. nil is unique"
]

{ #category : #'*Croquet-Copier' }
UndefinedObject >> exportOnIslandCopier: copier [
	^copier exportLiteral: self
]

{ #category : #'*Croquet-Kernel' }
UndefinedObject >> markSelfAndConnectedControllers [

	
]

{ #category : #'*Croquet-Kernel' }
UndefinedObject >> withGcDataDo: block [

	^block value: nil
]
