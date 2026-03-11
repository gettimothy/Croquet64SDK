"
I am an experimental IslandReader used for replication.
"
Class {
	#name : #TSnapshotReader,
	#superclass : #IslandReader,
	#category : #'Croquet-Kernel-Support'
}

{ #category : #accessing }
TSnapshotReader class >> archiveVersionID [
	^TSnapshotWriter archiveVersionID
]

{ #category : #accessing }
TSnapshotReader class >> objectVersionID [
	^TSnapshotWriter objectVersionID
]
