Class {
	#name : #TRotTexture,
	#superclass : #TTexture,
	#instVars : [
		'angle'
	],
	#category : #'Croquet-Islands'
}

{ #category : #'as yet unclassified' }
TRotTexture >> initialize [

	super initialize.
	angle := 0.
]

{ #category : #'as yet unclassified' }
TRotTexture >> spinTexture [

	angle := angle +1.
	angle >= 360 ifTrue:[angle := 0].
	self uvAngle: angle.
	self uvOffset:0.01@0.01*angle.
	self uvScale:1@1*(angle/60.0).
	(self future:100) spinTexture.

]

{ #category : #'as yet unclassified' }
TRotTexture >> start [

	self spinTexture.
]
