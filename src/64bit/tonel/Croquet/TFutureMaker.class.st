"
I transform messages into future messages.
"
Class {
	#name : #TFutureMaker,
	#superclass : #TMessageMaker,
	#instVars : [
		'deltaMSecs'
	],
	#category : #'Croquet-Kernel-Messages'
}

{ #category : #accessing }
TFutureMaker >> doesNotUnderstand: aMessage [
	"Package up the message and send it"
	^myTarget futureSend: aMessage selector at: deltaMSecs args: aMessage arguments
]

{ #category : #private }
TFutureMaker >> setDeltaMSecs: delta target: futureTarget [
	deltaMSecs := delta.
	myTarget := futureTarget.
]
