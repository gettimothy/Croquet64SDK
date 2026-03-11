"
TGroup is a TFrame which is always guaranteed to be invisible. It is used as a container and root object of a collection of child frames.

DAS
"
Class {
	#name : #TGroup,
	#superclass : #TFrame,
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TGroup >> colorize: col [

	"Apply this color to all children of the group."

	frameChildren ifNotNil:[frameChildren do:[ :fc | fc colorize: col].].
]

{ #category : #initialize }
TGroup >> initialize [
	super initialize.
	visible := false.
]

{ #category : #testing }
TGroup >> isGroup [

	^ true.
]

{ #category : #accessing }
TGroup >> visibleTree: bool [

	"Skip yourself, just do the children."
	frameChildren ifNotNil:[
		frameChildren do:[ :fc | fc visibleTree: bool.].].
]
