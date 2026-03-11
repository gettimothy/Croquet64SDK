Extension { #name : #Metaclass }

{ #category : #'*Croquet-Copier' }
Metaclass >> exportOnIslandCopier: copier [
	^copier exportProhibited: self
]
