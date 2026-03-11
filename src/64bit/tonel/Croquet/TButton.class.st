"
TButton is an active frame that tracks user events to initiate actions. When the user's pointer is over a child frame of a TButton it is highlighted. When it is clicked, a message can be sent to a target. TButton can have two different child frames to show a boolean state and generate two different messages as it toggles. The TButton itself has no representation, but expects to contain some kind of visible TFrame object that is selectable. This frame (or frames) is added using the #initializeWithFrame: or #initializeWithFrame:frame2: methods. (This should probably be changed to #contents:)

When you use the targetWhileDown:action: this will create a TButton that sends the action message to the target as long as the button is pressed.
DAS
"
Class {
	#name : #TButton,
	#superclass : #TGroup,
	#instVars : [
		'enable',
		'frame',
		'frame2',
		'action',
		'target',
		'action2',
		'target2',
		'animateTime',
		'color',
		'persist',
		'switch',
		'spin',
		'doSpin',
		'local',
		'deltaSpin',
		'stepping',
		'whileDown',
		'stepWhileDown',
		'whileDownTime',
		'pointerOnTop'
	],
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TButton class >> createNewWithFileName: fName scale: scl [

	| tframe |
		tframe := (TLoad3DSMax new initializeWithFileName:  fName scale: scl) frame.
		tframe boundsDepth: 1.
		tframe initBounds.
"		TExporter export: tframe asBinary:url."
		tframe do:[ :tf |
			tf isMesh ifTrue:[ tf materialList do:[ :ml |
				ml ambientColor: #(0.2 0.5 1.0 0.8).
				ml diffuseColor:#(0.2 0.5 1.0 0.8).
				ml textureMode: GLModulate.
				].
			tf checkAlpha.
			].
		].
	^ tframe.

]

{ #category : #accessing }
TButton class >> downColor [
	
	"^ #(0.1 0.7 0.5 0.8) asVectorColor."	"Strong blue-green"

	^ #(0.0 1.0 0.0 0.8) asVectorColor.

]

{ #category : #accessing }
TButton class >> downColorLite [
	
	^ #(0.2 1.0 0.5 0.4) asVectorColor.
]

{ #category : #accessing }
TButton class >> hiliteColor [
	
	"^ #(0.3 0.6 0.9 0.9) asVectorColor."	"strong warm green"

	^ #(1.0 1.0 0.2 0.5) asVectorColor.
]

{ #category : #accessing }
TButton class >> hiliteColorLite [
	
	^ #(1.0 1.0 0.2 0.25) asVectorColor.
]

{ #category : #accessing }
TButton class >> normColor [
	
	^ #(0.32 0.44 0.54 0.8) asVectorColor.  " weak warm blue "

	"^ #(0.5 0.7 0.7 0.5) asVectorColor."
]

{ #category : #accessing }
TButton class >> normColorLite [
	
	^ #(0.5 0.7 0.7 0.25) asVectorColor.
]

{ #category : #accessing }
TButton class >> overColor [
	
	"^ #(0.1 0.4 0.9 0.8) asVectorColor."   "Strong blue."

	^ #(0.2 0.5 1.0 0.8) asVectorColor.
]

{ #category : #accessing }
TButton class >> overColorLite [
	
	^ #(0.2 0.5 1.0 0.4) asVectorColor.
]

{ #category : #accessing }
TButton >> action [

	^ action
]

{ #category : #accessing }
TButton >> action2 [

	^ action2
]

{ #category : #accessing }
TButton >> action2: act [
	action2 := act.
]

{ #category : #accessing }
TButton >> action: act [
	action := act.
]

{ #category : #accessing }
TButton >> color: col [
	color := col.
	frame colorize: color.
	frame2 ifNotNil:[frame2 colorize: color.].

]

{ #category : #action }
TButton >> disable [
	persist ifFalse:[
		animateTime := self now + self fadeDelay.
		self startStepping.
	].

]

{ #category : #action }
TButton >> enable [

	self color: TButton overColor.
	switch ifNil:[ frame solidVisibleTree: true. ] ifNotNil:[
		frame solidVisibleTree: switch not.
		frame2 solidVisibleTree: switch.
		].
	animateTime := nil.
	persist ifFalse:[self startStepping].
]

{ #category : #events }
TButton >> eventMask [

	^ (EventPointerOver bitOr: EventPointerDown) bitOr: EventBlockRecurse. 

]

{ #category : #accessing }
TButton >> fadeDelay [
	^2500.0  "2.5 seconds"
]

{ #category : #accessing }
TButton >> fadeDelta [
	^125.0 "1/8 second"
]

{ #category : #action }
TButton >> fire: aSelector target: aTarget with: optArg [
	aTarget ifNil:[^nil].
	aSelector ifNil:[^nil].
	aSelector numArgs = 0 ifTrue:[^aTarget perform: aSelector].
	aSelector numArgs = 1 ifTrue:[^aTarget perform: aSelector with: optArg].
	self error:'Wrong number of args'
]

{ #category : #initialize }
TButton >> initialize [
	super initialize.
	stepping := false.
	persist := false.
	animateTime := nil.
	switch := nil.
	enable := false.
	spin := false.
	local := false.
	whileDown := false.
	pointerOnTop := false.
]

{ #category : #initialize }
TButton >> initializeSwitchWithFrame: fr frame2: fr2 [

	frame := fr.
	frame2 := fr2.
	self addChild: frame.
	self addChild: frame2.
	self color: TButton normColor.
	frame solidVisibleTree: false.
	frame2 solidVisibleTree: false.
	switch := false.
	^self

]

{ #category : #initialize }
TButton >> initializeWithFrame: fr [

	frame := fr.
	self addChild: frame.
	self color: TButton normColor.
	frame solidVisibleTree: false.
	^self

]

{ #category : #testing }
TButton >> isSolid [

	^ false.
]

{ #category : #testing }
TButton >> isSwitch [
	^frame2 notNil
]

{ #category : #accessing }
TButton >> local:bool [

	local := bool.
]

{ #category : #accessing }
TButton >> persist [

	^ persist.
]

{ #category : #accessing }
TButton >> persist: bool [

	persist := bool.
	persist ifTrue:[ 	
		self color: TButton overColor.
		self enable].
	persist ifFalse:[self disable].
]

{ #category : #events }
TButton >> pointerDown: event [ 

	self color: TButton downColor.
	frame2 ifNotNil:[
		switch ifNotNil:[
			frame solidVisibleTree: switch not.
			frame2 solidVisibleTree: switch.
			] ifNil:[
			frame solidVisibleTree: false.
			frame2 solidVisibleTree: true.
			].
		].
	pointerOnTop := true.
	whileDown ifTrue:[self startWhileDown: event.].
	self pointerMove: event.
]

{ #category : #events }
TButton >> pointerEnter: event [

	self enable.
	persist ifTrue:[self startStepping].
	self color: TButton hiliteColor.
	spin ifTrue:[
		deltaSpin := -1.
		doSpin := doSpin + deltaSpin.
	].
]

{ #category : #events }
TButton >> pointerLeave: event [ 

	self disable.
	self color: (persist ifTrue:[TButton overColor] ifFalse:[TButton normColor]).
	spin ifTrue:[
		doSpin > -180 ifTrue:[
			deltaSpin := deltaSpin negated.].
		].
]

{ #category : #events }
TButton >> pointerMove: event [

	| pointer |
	pointer :=  event makePointer.
	(pointer pointerPickTree: self) ifTrue:[ 
		pointerOnTop := true.
		self color: TButton downColor.
		switch ifNotNil:[
			frame solidVisibleTree: switch.
			frame2 solidVisibleTree: switch not.
		] ifNil:[
			frame2 ifNotNil:[
				frame solidVisibleTree: false.
				frame2 solidVisibleTree: true. 
			].
		].
	] ifFalse:[ 
		pointerOnTop := false.
		self color: TButton hiliteColor. 
		switch ifNotNil:[
			frame solidVisibleTree: switch not.
			frame2 solidVisibleTree: switch.
		] ifNil:[
			frame2 ifNotNil:[
				frame solidVisibleTree: true.
				frame2 solidVisibleTree: false. 
			].
		].
	].

]

{ #category : #events }
TButton >> pointerOver: event [

]

{ #category : #events }
TButton >> pointerUp: event [
	| pointer |

	pointer := event makePointer.

	(pointer pointerPickTree: self) ifTrue:[
		switch ifNotNil:[
			self switch: switch not.
			switch 
				ifTrue:[self fire: action target: target with: event]
				ifFalse:[self fire: action2 target: target2 with: event]
		] 
		ifNil:[
			target ifNotNil:[self fire: action target: target with: event].
			frame solidVisibleTree: true.
			frame2 ifNotNil:[ frame2 solidVisibleTree: false.].
			].
		] ifFalse:[
			switch ifNotNil:[
				frame solidVisibleTree: switch not.
				frame2 solidVisibleTree: switch.
			]ifNil:[
				frame solidVisibleTree: true.
				frame2 ifNotNil:[ frame2 solidVisibleTree: false.].
			].
		].
	self color: (persist ifTrue:[TButton overColor] ifFalse:[TButton normColor]).
	pointerOnTop := false.
	whileDown ifTrue:[self stopWhileDown.].
]

{ #category : #accessing }
TButton >> scale: scl [

	frame scale: scl.
	frame2 ifNotNil:[frame2 scale: scl].
]

{ #category : #accessing }
TButton >> spin: bool [

	spin := bool.
	doSpin := 0.
]

{ #category : #accessing }
TButton >> spinDelta [
	^125.0 "1/8 second"
]

{ #category : #stepping }
TButton >> startStepping [
	stepping ifFalse:[
		stepping := true.
		self step].
]

{ #category : #stepping }
TButton >> startWhileDown: event [
	
	stepWhileDown := true.
	self stepWhileDown: event.
]

{ #category : #stepping }
TButton >> step [

	"interpolate color"
	| timeLeft |
	persist ifFalse:[
		animateTime ifNotNil: [
			timeLeft := animateTime - self now.
			timeLeft <= 0 ifTrue: [
				stepping := false.
				animateTime := nil. 
				frame solidVisibleTree: false. 
				frame2 ifNotNil:[frame2 solidVisibleTree: false. ].
			] ifFalse: [
				color at: 4 put: timeLeft asFloat / self fadeDelay
			].
			self color: color.
		].
	].
	spin ifTrue:[ 
		doSpin ~= 0 ifTrue:[
			doSpin := doSpin + deltaSpin. 
			doSpin < -360 ifTrue:[doSpin := 0.].
			self rotationAroundY: doSpin.
		].
		doSpin = 0 ifTrue:[persist ifTrue:[stepping := false]].
	] ifFalse:[
		persist ifTrue:[stepping := false].
	].
	stepping ifTrue:[(self future: 100) step].
]

{ #category : #stepping }
TButton >> stepWhileDown: event [
	
	target ifNil:[ ^self ].
	action ifNil:[ ^self ].
	stepWhileDown ifTrue:[
	"only do this when the cursor is actually on the button."
	"	pointerOnTop ifTrue:["
		self fire: action target: target with: event.
	"]. "
		(self future: whileDownTime) stepWhileDown: event.
	].

]

{ #category : #stepping }
TButton >> stepping [
	^stepping
]

{ #category : #stepping }
TButton >> stopWhileDown [
	
	stepWhileDown := false.
]

{ #category : #accessing }
TButton >> switch [

	^ switch.
]

{ #category : #events }
TButton >> switch: bool [

	switch := bool.
	(frame visibleTree or:[frame2 visibleTree])ifTrue:[
		frame solidVisibleTree: switch not.
		frame2 solidVisibleTree: switch.
	].

]

{ #category : #accessing }
TButton >> target [
	
	^ target.
]

{ #category : #action }
TButton >> target2: trgt action2: act [

	target2 := trgt.
	action2 := act.
]

{ #category : #action }
TButton >> target: trgt action: act [

	target := trgt.
	action := act.
]

{ #category : #action }
TButton >> targetWhileDown: trgt action: act [

	self targetWhileDown: trgt action: act repeatTime: 100

]

{ #category : #action }
TButton >> targetWhileDown: trgt action: act repeatTime: rt [

	target := trgt.
	action := act.
	whileDown := true.
	whileDownTime := rt.
]
