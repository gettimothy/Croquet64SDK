Extension { #name : #Socket }

{ #category : #'*Croquet-Router' }
Socket >> remotePrettyString [
	^ self remoteAddress asString, ':', self remotePort asString
]
