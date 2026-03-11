Extension { #name : #ChangeSet }

{ #category : #'*Croquet-Copier' }
ChangeSet >> exportOnIslandCopier: copier [
	^copier exportProhibited: self
]
