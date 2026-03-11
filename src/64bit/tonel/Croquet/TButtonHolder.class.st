"
TButtonHolder contains and positions TButtons in a 2D surface. This is used by the pop-up window and the Wicket CAD system. The TButtonHolder can be set into radio button mode by sending #radioOn. This sets it such that only one switch button can be selected at a time. 

DAS
"
Class {
	#name : #TButtonHolder,
	#superclass : #TRectangle,
	#instVars : [
		'buttonWidth',
		'radio',
		'radioButton'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TButtonHolder >> addChild: bttn [

	| size box scale |
	box := bttn boundingBox.
	scale := 0.8*buttonWidth/(box extentMax).
	bttn scale: scale.

	super addChild: bttn.
	size := (frameChildren size)sqrt*buttonWidth.
	self extent: (size@size).
	radio ifTrue:[
		bttn target: self action: #radio:.
		bttn target2: self action2: #radio:.
		frameChildren size = 1 ifTrue:[
			bttn switch: true.
			radioButton := bttn.
		].
	].
]

{ #category : #accessing }
TButtonHolder >> buttonWidth: bw [

	buttonWidth := bw.
]

{ #category : #accessing }
TButtonHolder >> doRadio: bttn [

	frameChildren do:[:fc |
		fc switch:fc = bttn.
		fc switch ifTrue:[self radioButton: fc].
		].
]

{ #category : #accessing }
TButtonHolder >> extent: ext [

	| dx dy ddx ddy topCorner box across |

	frameChildren ifNil:[^super extent: ext].
	dx := ext x/buttonWidth. 
	dx < 1 ifTrue: [ dx := 1.].
	dy := frameChildren size / dx.
	(dx*dy) < frameChildren size ifTrue:[dy := dy + buttonWidth.].
	extent := (dx asFloat * buttonWidth)@(dy asFloat*buttonWidth).
	topCorner := (extent x/-2.0 + (buttonWidth/2.0))@(extent y/2.0 - (buttonWidth/2.0)).
	across := (dx+0.5) asInteger.
	frameChildren doWithIndex:[ :fc :index |
		ddx := (index-1\\across)*buttonWidth.
		ddy := (index-1//across)*buttonWidth negated.
		box := fc boundingBox.
		fc translationX: topCorner x + ddx-box center x y: topCorner y + ddy-box center y z:0.0.
		].

]

{ #category : #initialize }
TButtonHolder >> initialize [
	super initialize.
	extent := 1.0@1.0.
	self solid: false.
	buttonWidth := 1.0.
	radio := false.
	^self

]

{ #category : #render }
TButtonHolder >> material: mat [

	"don't allow materials to be set via this, because TWindows will do the wrong thing. 
	use #baseMaterial: instead."
]

{ #category : #render }
TButtonHolder >> pick: pointer [

	^ false.
"	^super pick: pointer."
]

{ #category : #accessing }
TButtonHolder >> radio: ptr [

	self doRadio: ptr selectedObject.

]

{ #category : #accessing }
TButtonHolder >> radioButton [

	^ radioButton.
]

{ #category : #accessing }
TButtonHolder >> radioButton: rb [

	radioButton := rb.
]

{ #category : #accessing }
TButtonHolder >> radioOn [

" this sets the button holder in radio mode. This means that only one button in its group can be selected at a time. You can retrieve the current selected button via #radioButton."
	radio := true.
	frameChildren ifNotNil:[
		frameChildren doWithIndex:[:bttn :index |
			bttn target: self action: #radio:.
			bttn target2: self action2: #radio:.
			index = 1 ifTrue:[
				bttn switch: true.
				radioButton := bttn.
			].
		].
	].

]

{ #category : #render }
TButtonHolder >> render: ogl [

	"do nothing."

]

{ #category : #render }
TButtonHolder >> renderAlpha: ogl [

	"do nothing."
	super renderAlpha: ogl.
]
