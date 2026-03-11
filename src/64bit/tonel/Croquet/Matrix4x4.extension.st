Extension { #name : #Matrix4x4 }

{ #category : #'*Croquet-Objects' }
Matrix4x4 >> localBoxToGlobal: aTBox [

	^TBox min: (self localPointToGlobal: aTBox min) max: (self localPointToGlobal: aTBox max).
]
