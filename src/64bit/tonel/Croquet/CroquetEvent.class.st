"
The CroquetEvent includes a complete description of a user event including which mouse and keyboard buttons have been selected, a complete description of the 3D target objects inside of the selection, and the avatarID. It is the object passed to the Croquet objects to act upon when an event occurs.

The shiftPressed instance variable is there because the mouse scrollwheel does not return the correct value of the shift key. This requires a fix of the VM at some later date.

DAS
"
Class {
	#name : #CroquetEvent,
	#superclass : #Object,
	#instVars : [
		'userID',
		'buttons',
		'keyValue',
		'selection',
		'avatarID',
		'camera',
		'timeStamp'
	],
	#category : #'Croquet-Harness'
}

{ #category : #constants }
CroquetEvent class >> anyButton [
	^ 7
]

{ #category : #constants }
CroquetEvent class >> blueButton [
	^ 1
]

{ #category : #islands }
CroquetEvent class >> howToPassAsArgument [
	^#passByClone:
]

{ #category : #constants }
CroquetEvent class >> redButton [
	^ 4
]

{ #category : #constants }
CroquetEvent class >> yellowButton [
	^ 2
]

{ #category : #'button state' }
CroquetEvent >> anyButtonPressed [
	"Answer true if any mouse button is being pressed."

	^ buttons anyMask: self class anyButton
]

{ #category : #accessing }
CroquetEvent >> anyModifierKeyPressed [
	"ignore, however, the shift keys 'cause that's not REALLY a command key "

	^ self buttons anyMask: 16r70	"cmd | opt | ctrl"
]

{ #category : #accessing }
CroquetEvent >> avatar [
	^avatarID ifNotNil:[self island lookup: avatarID]
]

{ #category : #accessing }
CroquetEvent >> avatar: atar [
	avatarID := atar ifNotNil:[atar get: #objectID].
]

{ #category : #'button state' }
CroquetEvent >> blueButtonPressed [
	"Answer true if the blue mouse button is being pressed. This is the third mouse button or cmd+click on the Mac."

	^ buttons anyMask: self class blueButton
]

{ #category : #accessing }
CroquetEvent >> buttons [
	"Return the a word encoding the mouse and modifier buttons for this event."

	^ buttons
]

{ #category : #accessing }
CroquetEvent >> buttons: bttns [
	"Set the a word encoding the mouse and modifier buttons for this event."

	buttons := bttns.
]

{ #category : #accessing }
CroquetEvent >> camera [

	^ camera.
]

{ #category : #accessing }
CroquetEvent >> camera: cam [

	camera := cam.
]

{ #category : #selection }
CroquetEvent >> cameraTransform [

	^ selection cameraTransform.
]

{ #category : #accessing }
CroquetEvent >> ck [
	"Answer true if the control key on the keyboard was being held down when this event occurred."

	^ buttons .

]

{ #category : #accessing }
CroquetEvent >> commandKeyPressed [
	"Answer true if the command key on the keyboard was being held down when this event occurred."

	^ buttons anyMask: 64
]

{ #category : #accessing }
CroquetEvent >> commandKeyPressed: aBool [

	buttons := aBool ifTrue:[buttons bitOr: 64] ifFalse:[buttons bitClear: 64]
]

{ #category : #accessing }
CroquetEvent >> controlKeyPressed [
	"Answer true if the control key on the keyboard was being held down when this event occurred."
	^buttons anyMask: 16
]

{ #category : #accessing }
CroquetEvent >> controlKeyPressed: cp [

	buttons := cp ifTrue:[buttons bitOr: 16] ifFalse:[buttons bitClear: 16].
]

{ #category : #selection }
CroquetEvent >> distance [

	^ selection distance.
]

{ #category : #selection }
CroquetEvent >> distanceSquared [

	^ selection distanceSquared.
]

{ #category : #selection }
CroquetEvent >> frame [

	^ selection frame
]

{ #category : #selection }
CroquetEvent >> framePosition [

	^ selection framePosition
]

{ #category : #selection }
CroquetEvent >> index [

	^ selection index
]

{ #category : #initialize }
CroquetEvent >> initialize [
	"Initialize the receiver"
	buttons := 0.
	keyValue := 0.
	timeStamp := 0.
]

{ #category : #accessing }
CroquetEvent >> keyCharacter [
	"Answer the character corresponding this keystroke. This is defined only for keystroke events."

	^ keyValue asCharacter
]

{ #category : #accessing }
CroquetEvent >> keyValue [
	^keyValue
]

{ #category : #accessing }
CroquetEvent >> keyValue: kval [

	keyValue := kval.
]

{ #category : #accessing }
CroquetEvent >> makePointer [

	| pointer |
	pointer := TRay new.
	pointer globalTransform: (selection cameraTransform composeWith: selection rayTransform ).
	pointer frameScale: selection scale.
	^ pointer.
]

{ #category : #selection }
CroquetEvent >> normal [

	^ selection normal
]

{ #category : #selection }
CroquetEvent >> parent [

	^ selection parent
]

{ #category : #selection }
CroquetEvent >> point [

	^ selection point
]

{ #category : #selection }
CroquetEvent >> portal [

	^ selection portal.
]

{ #category : #selection }
CroquetEvent >> portalPoint [

	^ selection portalPoint.
]

{ #category : #'button state' }
CroquetEvent >> redButtonPressed [
	"Answer true if the red mouse button is being pressed. This is the first mouse button."

	^ buttons anyMask: self class redButton
]

{ #category : #accessing }
CroquetEvent >> selection [

	^selection
]

{ #category : #accessing }
CroquetEvent >> selection: sel [

	selection := sel.
]

{ #category : #accessing }
CroquetEvent >> shiftPressed [
	"Answer true if the shift key on the keyboard was being held down when this event occurred."
	^buttons anyMask: 8
]

{ #category : #accessing }
CroquetEvent >> shiftPressed: sp [
	buttons := sp ifTrue:[buttons bitOr: 8] ifFalse:[buttons bitClear: 8].
]

{ #category : #selection }
CroquetEvent >> target [

	^ selection target
]

{ #category : #accessing }
CroquetEvent >> timeStamp [
	^timeStamp
]

{ #category : #accessing }
CroquetEvent >> timeStamp: aNumber [
	timeStamp := aNumber
]

{ #category : #selection }
CroquetEvent >> triangle [

	^ selection triangle
]

{ #category : #accessing }
CroquetEvent >> userID [

	^ userID.
]

{ #category : #accessing }
CroquetEvent >> userID: uid [

	userID := uid.
]

{ #category : #'button state' }
CroquetEvent >> yellowButtonPressed [
	"Answer true if the yellow mouse button is being pressed. This is the second mouse button or option+click on the Mac."

	^ buttons anyMask: self class yellowButton
]
