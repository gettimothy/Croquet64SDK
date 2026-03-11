Class {
	#name : #TRandTest,
	#superclass : #TGroup,
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TRandTest >> initialize [
	super initialize.
	(self future: 1000)step.

]

{ #category : #step }
TRandTest >> step [

"	Transcript show: 100 atRandom; show: ' - '; show: Processor activeIsland random count; cr.
"	(self future: 1000)step.
]
