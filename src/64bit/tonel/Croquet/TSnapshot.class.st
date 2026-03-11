Class {
	#name : #TSnapshot,
	#superclass : #Object,
	#instVars : [
		'myEventMap',
		'space',
		'globalTransform',
		'postcard',
		'form',
		'update'
	],
	#category : #'Croquet-Demo'
}

{ #category : #accessing }
TSnapshot >> bounds [
	^form ifNil:[self defaultBounds] ifNotNil:[0@0 extent: form extent].
]

{ #category : #initialize }
TSnapshot >> defaultBounds [
	^0@0 corner: 128@96
]

{ #category : #accessing }
TSnapshot >> form [
	^form
]

{ #category : #accessing }
TSnapshot >> form: aForm [
	self signalChanged: #formChanged from: form to: aForm.
	form := aForm.
	update := false.

]

{ #category : #accessing }
TSnapshot >> globalTransform [
	^globalTransform
]

{ #category : #accessing }
TSnapshot >> globalTransform: tfm [
	globalTransform := tfm
]

{ #category : #private }
TSnapshot >> myEventMap [
	^myEventMap
]

{ #category : #private }
TSnapshot >> myEventMap: aMap [
	myEventMap := aMap
]

{ #category : #accessing }
TSnapshot >> postcard [
	^postcard
]

{ #category : #initialize }
TSnapshot >> postcard: pc [
	postcard := pc.
	update := true.
]

{ #category : #accessing }
TSnapshot >> space [
	^space
]

{ #category : #accessing }
TSnapshot >> space: aSpace [
	space := aSpace
]

{ #category : #initialize }
TSnapshot >> space: aSpace transform: tfm [
	space := aSpace.
	globalTransform := tfm.
	update := true.
]

{ #category : #accessing }
TSnapshot >> update [
	^update
]

{ #category : #accessing }
TSnapshot >> update: aBool [
	update := aBool
]
