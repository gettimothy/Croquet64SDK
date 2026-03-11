Extension { #name : #Boolean }

{ #category : #'*Croquet-Copier' }
Boolean >> exportLiteralOnIslandCopier: byteStream [
	"Do nothing. Knowing the class is enough."
]

{ #category : #'*Croquet-Copier' }
Boolean >> exportOnIslandCopier: copier [
	^copier exportLiteral: self
]
