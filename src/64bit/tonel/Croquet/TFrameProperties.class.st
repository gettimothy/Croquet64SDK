Class {
	#name : #TFrameProperties,
	#superclass : #TObjectProperties,
	#instVars : [
		'behaviors',
		'player'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TFrameProperties >> behaviors [
	^behaviors
]

{ #category : #accessing }
TFrameProperties >> behaviors: anArray [
	behaviors := anArray
]

{ #category : #accessing }
TFrameProperties >> player [
	^player
]

{ #category : #accessing }
TFrameProperties >> player: aPlayer [
	player := aPlayer
]
