"
I am an experimental IslandWriter used for replication.
"
Class {
	#name : #TSnapshotWriter,
	#superclass : #IslandWriter,
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'as yet unclassified' }
TSnapshotWriter class >> archiveVersionID [
	^UUID fromString: 'b51bf9e4-9c4a-7845-bef8-1dea48449177'
]

{ #category : #'as yet unclassified' }
TSnapshotWriter class >> objectVersionID [
	^UUID fromString: '66038dec-4b5e-4b40-a1a6-46fc9cdf6bb1'
]

{ #category : #export }
TSnapshotWriter >> exportFarRef: farRef [
	^self exportNil: farRef
]

{ #category : #accessing }
TSnapshotWriter >> lockRefsDuring: aBlock [
	| farRefLock |
	farRefLock := TFarRef allFarRefs asArray.
	farRefLock. "fake usage"
	^super lockRefsDuring: aBlock
]

{ #category : #accessing }
TSnapshotWriter >> rootsOf: anIsland [

	^anIsland send:[:obj| obj roots].
]
