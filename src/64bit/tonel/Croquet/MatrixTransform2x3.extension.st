Extension { #name : #MatrixTransform2x3 }

{ #category : #'*Croquet-Copier' }
MatrixTransform2x3 >> swapEndianness [
	Bitmap swapBytesIn: self from: 1 to: self basicSize
]
