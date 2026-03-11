"
TRover is the 3D rover that is used in the mars simulation.
"
Class {
	#name : #TRover,
	#superclass : #TGroup,
	#instVars : [
		'wheelRays',
		'wheelRadius',
		'wheelAngle',
		'wheelBase',
		'axleLength',
		'wheels',
		'frontTurn',
		'rearTurn',
		'leftFrontPair',
		'rightFrontPair',
		'leftSide',
		'rightSide',
		'rot',
		'speed',
		'wheelRotSpeed',
		'deltaSpeed',
		'turn',
		'turnAngle',
		'turnSpeed',
		'v1',
		'v2',
		'v3',
		'vlr',
		'trans',
		'lastFrameNumber',
		'body',
		'doStep'
	],
	#category : #'Croquet-Demo'
}

{ #category : #events }
TRover >> eventMask [
	^EventKeyboard
]

{ #category : #initialize }
TRover >> initialize [

	| ray mesh |
	super initialize.
	mesh := (TLoad3DSMax new initializeWithFileName: (FileDirectory pathFromURI: 'Content/Mars/rover.ASE') scale: 0.05) frame.
	mesh translationX: 0 y:0 z:0.
	mesh collapse.
	mesh boundsDepth: 2.
	mesh initBounds.
	self addChild: mesh.
	body := (mesh find:[:frm | frm objectName = 'RoverBody']) at: 1.
	wheels := OrderedCollection new.
	wheels add: ((mesh find:[:frm | frm objectName = 'LFWheel']) at: 1).
	wheels add: ((mesh find:[:frm | frm objectName = 'LMWheel']) at: 1).
	wheels add: ((mesh find:[:frm | frm objectName = 'LRWheel']) at: 1).
	wheels add: ((mesh find:[:frm | frm objectName = 'RFWheel']) at: 1).
	wheels add: ((mesh find:[:frm | frm objectName = 'RMWheel']) at: 1).
	wheels add: ((mesh find:[:frm | frm objectName = 'RRWheel']) at: 1).
	wheelRays := OrderedCollection new.
	wheels do:[ :w | 
		w solid: false.
		ray := TRay new.
		ray downRay: true.
		ray setAutomatic: false.
		wheelRays add: ray.
		w parent addChild: ray.
	]. 
	frontTurn := OrderedCollection new.
	frontTurn add:((mesh find:[:frm | frm objectName = 'LFrtWhlAssembly']) at: 1).
	frontTurn add:((mesh find:[:frm | frm objectName = 'RFrtWhlAssembly']) at: 1).
	rearTurn := OrderedCollection new.
	rearTurn add:((mesh find:[:frm | frm objectName = 'LRearWhlAssembly']) at: 1).
	rearTurn add:((mesh find:[:frm | frm objectName = 'RRearWhlAssembly']) at: 1).
	leftFrontPair := ((mesh find:[:frm | frm objectName = 'LFrtWheelPair']) at: 1).
	rightFrontPair  := ((mesh find:[:frm | frm objectName = 'RFrtWheelPair']) at: 1).
	leftSide := OrderedCollection new.
	leftSide add:((mesh find:[:frm | frm objectName = 'LFrontWheelGroup']) at: 1).
	leftSide add:((mesh find:[:frm | frm objectName = 'LRearWheelGroup']) at: 1).
	rightSide := OrderedCollection new.
	rightSide add:((mesh find:[:frm | frm objectName = 'RFrontWheelGroup']) at: 1).
	rightSide add:((mesh find:[:frm | frm objectName = 'RRearWheelGroup']) at: 1).

	wheelRadius := (wheels at: 1)frameBox extent x/2.0.
	wheelBase := ((wheels at: 1) globalPosition - (wheels at: 3) globalPosition) length.
	axleLength :=((wheels at: 1) globalPosition - (wheels at: 4) globalPosition) length.
	speed := 0.0.
	wheelRotSpeed := 0.0.
	wheelAngle := 0.0.
	deltaSpeed := 0.1.
	turn := 0.0.
	turnAngle := 0.
	turnSpeed := 0.0.
	v1 := (wheels at: 1) globalPosition - (wheels at: 2) globalPosition.
	v2 := leftFrontPair globalPosition - (wheels at:2) globalPosition.
	v3 := leftFrontPair globalPosition - (wheels at:3) globalPosition.
	vlr := (leftSide at: 1) globalPosition - (rightSide at: 1) globalPosition.
	trans := 50.
	doStep := false.
]

{ #category : #events }
TRover >> keyStroke: event [

	| c v |
	v := event keyValue.
	c := event keyCharacter.

	(c asLowercase = $i ) ifTrue:[ "inspect current state"
		self inspect.
		].
	(v = 30 or:[ c asLowercase = $f ]) ifTrue:[ "move forward" 
		self setSpeed: (speed + deltaSpeed).
		].
	(v = 31 or:[ c asLowercase = $b ])ifTrue:[ "move backwards" 
		self setSpeed: (speed - deltaSpeed).
		].
	(v = 28 or:[ c asLowercase = $l ]) ifTrue:[ "turn left" 
		self setTurn: (turn + 1).
		].
	(v = 29 or:[ c asLowercase = $r ]) ifTrue:[ "turn right" 
		self setTurn: (turn - 1).
		].
	v = 32 ifTrue:[ "stop" 
		self stopStepping.
		].

]

{ #category : #accessing }
TRover >> setSpeed: spd [

	speed := spd.
	speed abs < (deltaSpeed/2.0) ifTrue:[speed := 0.0. self stopStepping.]ifFalse:[ self startStepping.].
	wheelRotSpeed := (speed/wheelRadius) radiansToDegrees negated.
	self updateTurn.

]

{ #category : #accessing }
TRover >> setTurn: trn [

	turn := trn.
	turn > 45 ifTrue:[turn := 45].
	turn < -45 ifTrue:[turn := -45].
	frontTurn do:[ :ft | ft rotationAroundY: turn.].
	rearTurn do:[ :ft | ft rotationAroundY:( turn negated)].
	self updateTurn.

]

{ #category : #stepping }
TRover >> startStepping [

	doStep ifFalse:[
		doStep := true.
		wheelRays do:[ :wr | wr setAutomatic: true.].
		self step.
	].
]

{ #category : #stepping }
TRover >> step [
	| yloc a1 a2 dv py secs |
	doStep ifFalse:[ ^ self ].
	secs := 0.05.
	speed ~= 0.0 ifTrue:[
		wheelAngle := wheelAngle + (wheelRotSpeed * secs).
		turnAngle := turnAngle + (turnSpeed * secs).
		turnAngle > 360 ifTrue:[ turnAngle := turnAngle - 360.].
		turnAngle < 0 ifTrue:[ turnAngle := turnAngle + 360].
		wheels do:[ :w | w rotationAroundZ: wheelAngle.].
		self translation: self translation+(self globalTransform column1*speed*secs).
		self rotationAroundY: turnAngle.
		(wheelRays at:1) selectedDistance ~= Float infinity ifTrue:[
			yloc := Array ofSize: 6.
			1 to: 6 do:[:index |
				yloc at: index put: ((wheels at: index) globalPosition y) - 
					((wheelRays at: index) selectedDistance - wheelRadius).].		
			dv := v1 copy.
			dv y: (yloc at:2) -(yloc at:1).
			a1 := v1 angleTo: dv.
			dv y > v1 y ifTrue:[a1 := a1 negated].
			py := (yloc at: 2) + (v2 x * (a1 sin)) + (v2 y * (a1 cos)).
			dv := v3 copy.
			dv y: py - (yloc at: 3).
			a2 := v3 angleTo: dv.
			dv y < v3 y ifTrue:[ a2 := a2 negated].
			a1 := (a1 - a2) radiansToDegrees.
			a2 := a2 radiansToDegrees.
			leftFrontPair rotationAroundZ:  a1.
			(leftSide at: 1) rotationAroundZ: a2.
			(leftSide at: 2) rotationAroundZ: a2.

			dv := v1 copy.
			dv y: (yloc at:5) -(yloc at:4).
			a1 := v1 angleTo: dv.
			dv y > v1 y ifTrue:[a1 := a1 negated].
			py := (yloc at: 5) + (v2 x * (a1 sin)) + (v2 y * (a1 cos)).
			dv := v3 copy.
			dv y: py - (yloc at: 6).
			a2 := v3 angleTo: dv.
			dv y < v3 y ifTrue:[ a2 := a2 negated].
			a1 := (a1 - a2) radiansToDegrees.
			a2 := a2 radiansToDegrees.
			rightFrontPair rotationAroundZ:  a1.
			(rightSide at: 1) rotationAroundZ: a2.
			(rightSide at: 2) rotationAroundZ: a2.
			py := (wheelRays at: 3) selectedDistance + ((wheelRays at:6) selectedDistance)/2.0.
			self translation: (self translation - (0@(py - wheelRadius)@0)).
		].
	].
	(self future: 100) step.
]

{ #category : #stepping }
TRover >> stopStepping [

	doStep ifTrue:[
		speed := 0.0.
		wheelRotSpeed := 0.0.
		turnSpeed := 0.0.
		self updateTurn.
		doStep := false.
		wheelRays do:[ :wr | wr setAutomatic: false.].
	].
]

{ #category : #accessing }
TRover >> turnAngle [

	^ turnAngle.
]

{ #category : #accessing }
TRover >> turnAngle: ta [

	turnAngle := ta.
	self rotationAroundY: ta.
]

{ #category : #accessing }
TRover >> updateTurn [

	| turnRadius |
	turn = 0 ifTrue:[turnSpeed := 0.] ifFalse:[
		turn > 0 ifTrue:[ turnRadius := (wheelBase/2.0) * ((90-turn) degreesToRadians tan).]
		ifFalse:[turnRadius := (wheelBase/2.0) * ((90+turn) degreesToRadians tan negated).].
		turnSpeed := (speed/turnRadius) radiansToDegrees.
	].

]
