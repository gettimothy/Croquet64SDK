Extension { #name : #StandardFileStream }

{ #category : #'*Croquet-Copier' }
StandardFileStream >> exportOnIslandCopier: copier [
	^copier exportProhibited: self
]
