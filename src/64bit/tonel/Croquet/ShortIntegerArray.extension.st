Extension { #name : #ShortIntegerArray }

{ #category : #'*Croquet-Copier' }
ShortIntegerArray >> swapEndianness [
	Smalltalk swapHalvesIn: self from: 1 to: self basicSize
]
