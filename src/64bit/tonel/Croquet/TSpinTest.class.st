Class {
	#name : #TSpinTest,
	#superclass : #TFrame,
	#instVars : [
		'angle'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'as yet unclassified' }
TSpinTest >> initialize [

	super initialize.
	angle := 0.
	(self future: (250 atRandom+250)) step.
]

{ #category : #'as yet unclassified' }
TSpinTest >> step [

	self addRotationAroundY: angle.
	angle := angle + 0.1.
	angle >= 360.0 ifTrue:[angle := 0.0].

	(self future: 500) step.
]
