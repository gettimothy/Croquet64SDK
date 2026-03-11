"
I encode and decode stuff for TMessageData.
"
Class {
	#name : #TMessageEncoder,
	#superclass : #ReferenceStream,
	#instVars : [
		'island'
	],
	#category : #'Croquet-Kernel-Messages'
}

{ #category : #'instance creation' }
TMessageEncoder class >> decode: aString in: island [
	^(self basicNew setStream: (ReadStream on: aString)) 
		island: island;
		next
]

{ #category : #'instance creation' }
TMessageEncoder class >> new [
	^self basicNew setStream: (ReadWriteStream on: (ByteArray new: 100)).
]

{ #category : #accessing }
TMessageEncoder >> island [
	^island
]

{ #category : #accessing }
TMessageEncoder >> island: anIsland [
	island := anIsland.
]

{ #category : #encoding }
TMessageEncoder >> nextPut: obj [
	"@@@@ FIXME: This needs to follow the rules in IslandArgumentCopier to the letter. 
	Right now it doesn't (or where it does it is by chance) @@@@"
	| ref |
	(obj class howToPassAsArgument) == #passByProxy: ifTrue:[
		ref := obj isFarRef ifTrue:[obj] ifFalse:[obj island asFarRef: obj].
		^super nextPut: ref
	].
	^super nextPut: obj
]

{ #category : #encoding }
TMessageEncoder >> sameIslandAs: tFarRef [

	^island sameIslandAs: tFarRef
]

{ #category : #private }
TMessageEncoder >> setStream: aStream [
	"PRIVATE -- Initialization method."
	aStream binary.
	basePos := aStream position.	"Remember where we start.  Earlier part of file contains a class or method file-in.  Allow that to be edited.  We don't deal in absolute file locations."
	byteStream := aStream.
	references := IdentityDictionary new: 17.
	objects := IdentityDictionary new: 17.
	fwdRefEnds := IdentityDictionary new.
	skipping := IdentitySet new.
	insideASegment := false.
	blockers ifNil: [blockers := IdentityDictionary new].	"keep blockers we just passed in"

]
