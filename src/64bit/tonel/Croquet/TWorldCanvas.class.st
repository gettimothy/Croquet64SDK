Class {
	#name : #TWorldCanvas,
	#superclass : #FormCanvas,
	#instVars : [
		'monitor'
	],
	#category : #'Croquet-Embed-Morphic'
}

{ #category : #'as yet unclassified' }
TWorldCanvas class >> on: aForm [
	^ self new on: aForm

]

{ #category : #'as yet unclassified' }
TWorldCanvas >> finish [
	self finish: { form boundingBox }.
]

{ #category : #'as yet unclassified' }
TWorldCanvas >> finish: allDamage [
	| fixAlpha |
	form depth = 32 ifTrue:[
		fixAlpha := BitBlt toForm: form.
		fixAlpha combinationRule: 40 "fixAlpha:with:".
	].
	allDamage do:[:r|
		fixAlpha ifNotNil:[fixAlpha destRect: r; copyBits].
		monitor sendDamage: r.
	].

]

{ #category : #'as yet unclassified' }
TWorldCanvas >> on: aTMorphicWorld [
	monitor := aTMorphicWorld.
	self setForm: monitor canvasForm.
]
