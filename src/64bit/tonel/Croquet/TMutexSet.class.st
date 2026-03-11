"
A TMutexSet aquires all of the mutexes inside it.
"
Class {
	#name : #TMutexSet,
	#superclass : #Object,
	#instVars : [
		'array'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #'instance creation' }
TMutexSet class >> withAll: mutexList [
	^self new withAll: mutexList
]

{ #category : #'mutual exclusion' }
TMutexSet >> critical: aBlock [
	"Evaluate aBlock aquiring all mutexes"
	^self pvtCritical: aBlock startingAt: 1
]

{ #category : #private }
TMutexSet >> pvtCritical: aBlock startingAt: index [
	| mutex |
	index > array size ifTrue:[^aBlock value].
	mutex := array at: index.
	^mutex critical:[self pvtCritical: aBlock startingAt: index+1].
]

{ #category : #initialize }
TMutexSet >> withAll: mutexList [
	array := mutexList.
]
