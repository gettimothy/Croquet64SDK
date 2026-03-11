"
Base class for resources that can live outside and be shared between islands.
"
Class {
	#name : #TMediaResource,
	#superclass : #Object,
	#instVars : [
		'sha'
	],
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TMediaResource >> fakeSHA: fakeSHA [
	sha := fakeSHA
]

{ #category : #accessing }
TMediaResource >> sha [
	^ sha copy
]
