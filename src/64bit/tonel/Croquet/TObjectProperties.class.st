"
I represent some optional state for TObjects which is allocated lazily if needed.
"
Class {
	#name : #TObjectProperties,
	#superclass : #Object,
	#instVars : [
		'eventMap',
		'scripts',
		'properties'
	],
	#category : #'Croquet-Kernel-Support'
}

{ #category : #accessing }
TObjectProperties >> eventMap [
	^eventMap
]

{ #category : #accessing }
TObjectProperties >> eventMap: aMap [
	eventMap := aMap.
]

{ #category : #accessing }
TObjectProperties >> scripts [
	^scripts
]

{ #category : #accessing }
TObjectProperties >> scripts: anArray [
	scripts := anArray.
]
