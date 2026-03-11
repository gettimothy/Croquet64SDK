Class {
	#name : #TDemoFish,
	#superclass : #TGroup,
	#instVars : [
		'target',
		'contents',
		'speed',
		'count',
		'normalMaterial',
		'overMaterial',
		'downMaterial'
	],
	#category : #'Croquet-Demo'
}

{ #category : #stepping }
TDemoFish >> chooseTarget [
	target := self root frameChildren detect:[:any| any name = 'light'].

]

{ #category : #initialize }
TDemoFish >> contents: cnt [

	contents := cnt.
	self addChild: contents.
]

{ #category : #accessing }
TDemoFish >> distanceTo: aFrame [
	^((self globalPosition - aFrame globalPosition) * (1@0@1))length
]

{ #category : #accessing }
TDemoFish >> downMaterial [
	^downMaterial
]

{ #category : #accessing }
TDemoFish >> downMaterial: aMaterial [
	downMaterial := aMaterial
]

{ #category : #events }
TDemoFish >> eventMask [

	^ EventPointerOver bitOr: EventPointerDown.
]

{ #category : #stepping }
TDemoFish >> forward: delta [
	self transformBy: (Matrix4x4 withOffset: 0@0@delta negated)
]

{ #category : #initialize }
TDemoFish >> initialize [
	super initialize.
	overMaterial := TMaterial new.
	overMaterial color: #(1 1 0 1).
	downMaterial := TMaterial new.
	downMaterial color: #(0 0 1 1).
	normalMaterial := TMaterial new.
	normalMaterial color: #(1 1 1 1).
	speed := (1 to: 5) atRandom/5.0.
	(self future: (100 atRandom + 100))move.

]

{ #category : #stepping }
TDemoFish >> move [
	| distanceBefore distanceAfter incSpeed |

	target ifNil:[^self].
	"Compute the incremental speed" 
	incSpeed := speed / 20.0.

	"Compute the distance to the target"
	distanceBefore := self distanceTo: target.

	"Now move..."
	self forward: incSpeed.

	"If we're far away then move faster"
	distanceBefore > 50 ifTrue:[
		self forward: 4*incSpeed.
	].

	distanceBefore > 25 ifTrue:[
		self forward: 2*incSpeed.
	].
	"If we're relatively far away, then see if
	we're running away from the target. If so,
	turn around a little so that we get back on track."
	distanceBefore > 5 ifTrue:[
		distanceAfter := self distanceTo: target.
		distanceAfter > distanceBefore ifTrue:[
			self turn: (-25 to: 25) atRandom.
		].
	].
	self turn: (-5 to: 5) atRandom.
	(self future: 200)move.

]

{ #category : #accessing }
TDemoFish >> normalMaterial [
	^normalMaterial
]

{ #category : #accessing }
TDemoFish >> normalMaterial: aMaterial [
	normalMaterial := aMaterial
]

{ #category : #accessing }
TDemoFish >> overMaterial [
	^overMaterial
]

{ #category : #accessing }
TDemoFish >> overMaterial: aMaterial [
	overMaterial := aMaterial
]

{ #category : #events }
TDemoFish >> pointerDown: event [

	contents ifNotNil:[contents material: downMaterial.].
]

{ #category : #events }
TDemoFish >> pointerEnter: event [

	contents ifNotNil:[contents material: overMaterial.].
]

{ #category : #events }
TDemoFish >> pointerLeave: event [ 

	contents ifNotNil:[contents material: normalMaterial.].
]

{ #category : #events }
TDemoFish >> pointerUp: event [ 

	contents ifNotNil:[contents material: overMaterial.].

]

{ #category : #accessing }
TDemoFish >> speed [
	^speed
]

{ #category : #accessing }
TDemoFish >> speed: aSpeed [
	speed := aSpeed
]

{ #category : #accessing }
TDemoFish >> target [
	^target
]

{ #category : #accessing }
TDemoFish >> target: aTarget [
	target := aTarget.

]

{ #category : #stepping }
TDemoFish >> turn: angle [
	self rotateBy: angle around: (0@1@0)
]
