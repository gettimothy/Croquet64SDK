Extension { #name : #ProcessorScheduler }

{ #category : #'*Croquet-Copier' }
ProcessorScheduler >> exportOnIslandCopier: copier [
	^copier exportProhibited: self
]
