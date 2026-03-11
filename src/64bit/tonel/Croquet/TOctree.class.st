Class {
	#name : #TOctree,
	#superclass : #TFrame,
	#instVars : [
		'subTrees'
	],
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TOctree >> vertices: verts faces: faces [

	| box |
	box := TBox new.
	verts do:[:v | box growVertex:v].
]

{ #category : #initialize }
TOctree >> vertices: verts faces: faces depth: d [

	| box |
	box := TBox new.
	verts do:[:v | box growVertex:v].
	1 to: faces size by:3 do:[: findex |
		
	].
	
	
]
