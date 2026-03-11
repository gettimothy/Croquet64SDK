Extension { #name : #SoundBuffer }

{ #category : #'*Croquet-Copier' }
SoundBuffer >> swapEndianness [
	Smalltalk swapHalvesIn: self from: 1 to: self basicSize.
]
