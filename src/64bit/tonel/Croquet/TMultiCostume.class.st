Class {
	#name : #TMultiCostume,
	#superclass : #TGroup,
	#instVars : [
		'costumes',
		'costume'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TMultiCostume >> addCostume: cstm [

	costumes ifNil:[costumes:= OrderedCollection new. ].
	costumes add: cstm.
	cstm solidTree: false.
	costume ifNil:[self selectCostume: 1].
	
]

{ #category : #accessing }
TMultiCostume >> colorize: col [

	costumes do:[:cos | cos colorize:col.].
]

{ #category : #accessing }
TMultiCostume >> selectCostume: index [

	costumes ifNotNil:[
		costumes size >= index ifTrue:[
			costume ~= (costumes at: index) ifTrue:[
				costume ifNotNil:[self removeChild: costume.].
				costume := costumes at: index.
				self addChild: costume.
			].
		].
	].
]

{ #category : #accessing }
TMultiCostume >> spin360 [
	
	self spin360:360.
]

{ #category : #accessing }
TMultiCostume >> spin360: angle [

	angle <= 0 ifTrue:[^self].
	self addRotationAroundY:5.
	(self future:100)spin360:angle-5.
]

{ #category : #accessing }
TMultiCostume >> visibleTree: bool [

	costumes do:[:cs | cs visibleTree: bool].
]
