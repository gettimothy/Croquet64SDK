"
This class is used to render the alpha (transparent) objects. As an alpha object is found, a TRenderAlpha object is created that includes:
tObject - the object
transform - the object's OpenGL global transform
distance - the distance from the TCamera used for sorting
parent - its parent frame (if needed - until we remove multiple parents from the system)

DAS
"
Class {
	#name : #TRenderAlpha,
	#superclass : #Object,
	#instVars : [
		'tObject',
		'transform',
		'distance',
		'parent',
		'transparency'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'instance creation' }
TRenderAlpha class >> object: obj transform: trans distance: dist parent: par transparency: tr [

	^ self new object: obj transform: trans distance: dist parent: par transparency: tr.
]

{ #category : #accessing }
TRenderAlpha >> distance [

	^ distance.
]

{ #category : #accessing }
TRenderAlpha >> object: obj transform: trans distance: dist parent: par [

	tObject := obj.
	transform := trans.
	distance := dist.
	parent := par.
	^ self.
]

{ #category : #accessing }
TRenderAlpha >> object: obj transform: trans distance: dist parent: par transparency: transp [

	tObject := obj.
	transform := trans.
	distance := dist.
	parent := par.
	transparency := transp.
	^ self.
]

{ #category : #accessing }
TRenderAlpha >> parent [

	^ parent.
]

{ #category : #accessing }
TRenderAlpha >> tObject [

	^ tObject.
]

{ #category : #accessing }
TRenderAlpha >> transform [

	^ transform.
]

{ #category : #accessing }
TRenderAlpha >> transparency [

	^ transparency.
]
