Extension { #name : #ShortRunArray }

{ #category : #'*Croquet-Copier' }
ShortRunArray >> swapEndianness [
	Smalltalk swapHalvesIn: self from: 1 to: self basicSize
]
