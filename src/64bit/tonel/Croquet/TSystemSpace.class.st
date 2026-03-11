Class {
	#name : #TSystemSpace,
	#superclass : #TSpace,
	#instVars : [
		'corners',
		'cornerVector',
		'views'
	],
	#category : #'Croquet-Islands'
}

{ #category : #initialize }
TSystemSpace >> bounds: bnds [
]

{ #category : #events }
TSystemSpace >> eventMask [

" eat all of the spurious events - these would normally go to the avatar, but the overlay is not handled in quite the same way "
	^ EventPointerOver bitOr: (EventPointerDown bitOr: EventKeyboard).
]

{ #category : #initialize }
TSystemSpace >> initialize [
	| light frame sphere mat |
	super initialize.
	light := TLight new.
	self addChild: light.
true ifTrue:[^self].
	corners := OrderedCollection new.
	4 timesRepeat:[
		frame := TSpinTest new.
		sphere := TSphere new.
mat := TMaterial new.
mat color: #(0.3 0.8 0.3 1).
		sphere material: mat.
		sphere radius: 0.5.
		frame addChild: sphere.
		self addChild: frame.
		frame translation:((10-(20 atRandom))@(10-(20 atRandom))@(-5-(20 atRandom))).
		frame addRotationAroundX: 360 atRandom.
		frame addRotationAroundY: 360 atRandom.
		frame addRotationAroundZ: 360 atRandom.
		corners add: frame.
	].

]

{ #category : #initialize }
TSystemSpace >> rearrange: ogl [

	frameChildren ifNotNil:[
		frameChildren do:[ :fc | fc rearrange: ogl].].
"corners ifNil:[^self].
	cornerVector ~= ogl camera cornerVector ifTrue:[
		cornerVector := ogl camera cornerVector.
		vec := cornerVector*8.
		(corners at:1) translation: vec.
		(corners at:2) translation: vec x@ vec y negated@vec z.
		(corners at:3) translation: vec x negated@vec y negated@vec z.
		(corners at:4) translation: vec x negated@vec y@vec z.
	]."
]

{ #category : #render }
TSystemSpace >> renderClearBounds: ogl [

" do nothing "
]
