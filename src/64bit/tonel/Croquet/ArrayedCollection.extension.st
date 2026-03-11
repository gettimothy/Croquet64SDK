Extension { #name : #ArrayedCollection }

{ #category : #'*Croquet-Copier' }
ArrayedCollection >> objectToExportOnIslandCopier [
	"Don't copy collections by default"
    ^self
]

{ #category : #'*Croquet-Copier' }
ArrayedCollection >> swapEndianness [
	(self class isBytes or:[self class isPointers])
		ifFalse:[Bitmap swapBytesIn: self from: 1 to: self basicSize]
]
