"
I am a message queue sorting elements primarily by their time values and secondarily by their sequence number.
"
Class {
	#name : #TMessageQueue,
	#superclass : #Heap,
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'as yet unclassified' }
TMessageQueue >> downHeapSingle: anIndex [
	"This version is optimized for the case when only one element in the receiver can be at a wrong position. It avoids one comparison at each node when travelling down the heap and checks the heap upwards after the element is at a bottom position. Since the probability for being at the bottom of the heap is much larger than for being somewhere in the middle this version should be faster."
	| value k n j |
	anIndex = 0 ifTrue:[^self].
	n := tally bitShift: -1.
	k := anIndex.
	value := array at: anIndex.
	[k <= n] whileTrue:[
		j := k + k.
		"use max(j,j+1)"
		(j < tally and:[self sorts: (array at: j+1) before: (array at: j)])
				ifTrue:[	j := j + 1].
		array at: k put: (array at: j).
		indexUpdateBlock ifNotNil: [ indexUpdateBlock value: value value: k ].
		"and try again with j"
		k := j].
	array at: k put: value.
	indexUpdateBlock ifNotNil: [ indexUpdateBlock value: value value: k ].
	self upHeap: k
]

{ #category : #comparing }
TMessageQueue >> sorts: msgA before: msgB [
	msgA time = msgB time 
		ifFalse:[^msgA time < msgB time].
	msgA sequenceNumber = msgB sequenceNumber
		ifFalse:[^msgA sequenceNumber < msgB sequenceNumber].
	^self error: 'These messages run at the same time'
]

{ #category : #'as yet unclassified' }
TMessageQueue >> upHeap: anIndex [
	"Check the heap upwards for correctness starting at anIndex.
	 Everything below anIndex is ok."
	| value k kDiv2 tmp |
	anIndex = 0 ifTrue:[^self].
	k := anIndex.
	value := array at: anIndex.
	[ (k > 1) and:[self sorts: value before: (tmp := array at: (kDiv2 := k bitShift: -1))] ] 
		whileTrue:[
			array at: k put: tmp.
			indexUpdateBlock ifNotNil: [ indexUpdateBlock value: value value: k ].
			k := kDiv2].
	array at: k put: value.
	indexUpdateBlock ifNotNil: [ indexUpdateBlock value: value value: k ]
]
