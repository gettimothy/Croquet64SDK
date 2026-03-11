Class {
	#name : #TOBJFace,
	#superclass : #Object,
	#instVars : [
		'vertexIndices',
		'normalIndices',
		'textureUVIndices',
		'materialName'
	],
	#category : #'Croquet-Import'
}

{ #category : #accessing }
TOBJFace >> addVertex: vtx texture: txt normal: nrml [
	vertexIndices add: vtx asNumber.
	txt ifNotNil: [ textureUVIndices add: txt asNumber ].
	nrml ifNotNil: [ normalIndices add: nrml asNumber ].
]

{ #category : #initialize }
TOBJFace >> initialize [
	vertexIndices := OrderedCollection new.
	normalIndices := OrderedCollection new.
	textureUVIndices := OrderedCollection new.
]

{ #category : #accessing }
TOBJFace >> materialName [
	^ materialName
]

{ #category : #accessing }
TOBJFace >> materialName: matName [
	materialName := matName.
]

{ #category : #accessing }
TOBJFace >> normalIndices [
	^ normalIndices
]

{ #category : #accessing }
TOBJFace >> size [
	^ vertexIndices size
]

{ #category : #accessing }
TOBJFace >> textureUVIndices [
	^ textureUVIndices
]

{ #category : #accessing }
TOBJFace >> triangulate [
	| newFaces newFace |

	"Returns a new collection of triangular faces if this face has > 3 vertices."
	newFaces := OrderedCollection new.
	vertexIndices size = 3 
		ifTrue: [ newFaces add: self ]
		ifFalse: [
	 		3 to: vertexIndices size do: [:i |
				newFace := self class new.
				newFace materialName: materialName.

				{1. i-1. i} do: [:j |
					newFace vertexIndices add: (vertexIndices at: j).
					textureUVIndices size > 0 ifTrue: [
						newFace textureUVIndices add: (textureUVIndices at: j).
					].
					normalIndices size > 0 ifTrue: [
						newFace normalIndices add: (normalIndices at: j).
					].
				].
			
				newFaces add: newFace.
			].
		].

	^ newFaces

]

{ #category : #accessing }
TOBJFace >> vertexIndices [
	^ vertexIndices
]
