"
This is a mesh that updates itself updates its vertices, etc. in response to various events.  Each subclass provides a different method for generating its geometry.
"
Class {
	#name : #TUpdatingMesh,
	#superclass : #TMesh,
	#instVars : [
		'changed'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TUpdatingMesh >> boundSphere [
	changed ifTrue: [self updateMesh].
	^ super boundSphere.
]

{ #category : #accessing }
TUpdatingMesh >> boundsChanged [
	super boundsChanged.

	"I'm not sure of the intended semantics of 'frameChanged'... TPrimitive set it in #boundsChanged, and I've decided to do the same here (it fixes a bug)."
	self flag: #jcg.
	frameChanged := true.

	changed := true.
]

{ #category : #initialize }
TUpdatingMesh >> checkAlpha [
	changed ifTrue: [self updateMesh].	"ensure that we have 'faceGroups' to check"
	super checkAlpha.
]

{ #category : #accessing }
TUpdatingMesh >> collapse [
	changed ifTrue: [self updateMesh].
	super collapse
]

{ #category : #accessing }
TUpdatingMesh >> faceGroupsDo: aBlock [
	changed ifTrue: [self updateMesh].
	super faceGroupsDo: aBlock

]

{ #category : #accessing }
TUpdatingMesh >> frameBox [
	changed ifTrue: [self updateMesh].
	^ super frameBox.
]

{ #category : #initialize }
TUpdatingMesh >> initialize [
	changed := false.
	super initialize.
	changed := true.
	boundsChanged := true.

]

{ #category : #initialize }
TUpdatingMesh >> initializeWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml mode: md [ 
	"Basically ignores the superclass implementation, since #update recomputes geometry."
	super 
		initializeWithVertices: v 
		alias: a 
		norms: n 
		textureUV: tuv 
		faceGroups: fg 
		material: ml 
		mode: md..
	self updateMesh.
	
]

{ #category : #accessing }
TUpdatingMesh >> material: mat [

	"Assign my material.    If the incoming material has a texture,
       use that as my texture.  Otherwise, if I already had a texture,
       use my old texture. "

	| txtr |

	"Hang on to the texture of my old material."
	txtr :=  (materialList at:1)texture.
	super material: mat copy.

	"If the new material didn't come with a texture, use the old one."
	(materialList at: 1) texture ifNil: [
		(materialList at: 1)texture: txtr.
	].
	self checkAlpha.
]

{ #category : #accessing }
TUpdatingMesh >> materialAndTexture: mat [

	super material: mat copy.
	self checkAlpha.

]

{ #category : #accessing }
TUpdatingMesh >> normals [
	changed ifTrue: [self updateMesh].
	^ super normals.
]

{ #category : #accessing }
TUpdatingMesh >> renderPrimitive: ogl alpha: alphaPass [
	changed ifTrue: [self updateMesh].
	super renderPrimitive: ogl alpha: alphaPass
]

{ #category : #accessing }
TUpdatingMesh >> scale: scale [

	super scale: scale.
	changed ifTrue: [self updateMesh].

]

{ #category : #accessing }
TUpdatingMesh >> texCoords [
	changed ifTrue: [self updateMesh.].
	^ super texCoords.
]

{ #category : #accessing }
TUpdatingMesh >> texture [

	^ (materialList at:1)texture.

]

{ #category : #accessing }
TUpdatingMesh >> texture: txtr [

	(materialList at:1)texture: txtr.

]

{ #category : #initialize }
TUpdatingMesh >> updateMesh [
	"Subclass should override this.  Make sure that the statement 'changed := false' appears at the end of the update."
	self subclassResponsibility.
]

{ #category : #initialize }
TUpdatingMesh >> validateFaceGroups [
	changed ifTrue: [self updateMesh].
	super validateFaceGroups.
]

{ #category : #accessing }
TUpdatingMesh >> vertices [
	changed ifTrue: [self updateMesh].
	^ super vertices.
]
