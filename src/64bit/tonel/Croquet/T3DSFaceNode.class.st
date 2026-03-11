Class {
	#name : #T3DSFaceNode,
	#superclass : #Link,
	#instVars : [
		'face'
	],
	#category : #'Croquet-Import'
}

{ #category : #'as yet unclassified' }
T3DSFaceNode class >> face: theFace [
	"Create a new node with the face in it"

	|  |
	(self class new) face: theFace.
]

{ #category : #'as yet unclassified' }
T3DSFaceNode >> face [
	"Return the value for the face"

	|  |
	^face.
]

{ #category : #'as yet unclassified' }
T3DSFaceNode >> face: value [
	"Set the value for the face"

	|  |
	face := value.
]
