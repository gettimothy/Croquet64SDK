"
TPrimitive is the base class of a lot of the simple classes such as TCube, TSphere, TRectangle. It is primarily used to help manage graphics caching.

texture - texture applied to the opaque object
textureAlpha - texture applied to the translucent object
material - material applied to the opaque object
materialAlpha - material applied to the alpha object
boundsChanged - if the boundSphere needs to be recomputed
boundSphere - minimal sphere that contains the entire object
glListID - OpenGL ID of the cached display list
oglInstance - the OpenGL instance value
cachingEnabled - flag indicating same

DAS

"
Class {
	#name : #TPrimitive,
	#superclass : #TFrame,
	#instVars : [
		'texture',
		'material',
		'boundsChanged',
		'boundSphere'
	],
	#category : #'Croquet-Objects'
}

{ #category : #render }
TPrimitive >> boundSphere [
	| |
	boundsChanged ifTrue:[
		self initBounds. 
		boundsChanged := false.
	"	ts := TSphere initialize: ogl.
		ts translation: boundSphere localPosition.
		ts radius: boundSphere radius.
		ts material: (TMaterial initialize: ogl).
		ts boundSphere frame: nil.
		ts segments: 4.
		self removeAll.
		self addChild: ts."
		].
	^ boundSphere.
]

{ #category : #accessing }
TPrimitive >> boundsChanged [

	boundsChanged := true.
	frameChanged := true.

]

{ #category : #accessing }
TPrimitive >> colorize: col [

	| mat |
	mat := TMaterial new.
	mat ambientColor: col.
	mat diffuseColor: col.
	mat textureMode: GLModulate.

	material ifNotNil:[
		mat emissiveColor: material emissiveColor.
		mat specularColor: material specularColor.
		mat shininess: material shininess asFloatArray.
		mat texture: material texture.
		].
	self material: mat.

]

{ #category : #copying }
TPrimitive >> copy [

	| c |
	c := super copy.
	c boundsChanged.
	^ c.
]

{ #category : #render }
TPrimitive >> hasAlpha [
	" Does this object have an alpha channel to render? Return true if it does."
	material ifNil:[^false].
	^material hasAlpha
]

{ #category : #render }
TPrimitive >> hasOpaque [
	" Does this object have an opaque channel to render? Return true if it does."
	material ifNil:[^true].
	^material hasAlpha not
]

{ #category : #initialize }
TPrimitive >> initBounds [
]

{ #category : #initialize }
TPrimitive >> initialize [
	super initialize.
	boundsChanged := true.
	^self

]

{ #category : #accessing }
TPrimitive >> material [
	^ material
]

{ #category : #accessing }
TPrimitive >> material: mat [
	material := mat.

]

{ #category : #render }
TPrimitive >> render: ogl [

	material ifNotNil:[material enable: ogl]
		ifNil:[self root defaultMaterial enable:ogl.].
	texture ifNotNil:[texture enable: ogl].
	self renderPrimitive: ogl.
	texture ifNotNil:[texture disable: ogl].
	material ifNotNil:[material disable: ogl]
		ifNil:[self root defaultMaterial disable: ogl].
	

]

{ #category : #render }
TPrimitive >> renderAlpha: ogl [

	material ifNotNil:[material enable: ogl. ].
	texture ifNotNil:[texture enable: ogl].
	self renderPrimitive: ogl.
	texture ifNotNil:[texture disable: ogl.].
	material ifNotNil:[material disable: ogl.].

]

{ #category : #render }
TPrimitive >> renderPrimitive: ogl [

	super render: ogl
]

{ #category : #accessing }
TPrimitive >> texture [

	^ texture ifNil:[material ifNotNil:[material texture]].
]

{ #category : #accessing }
TPrimitive >> texture: txtr [
	texture := txtr.

]

{ #category : #accessing }
TPrimitive >> transparency: trans [
	super transparency: trans.
	material ifNotNil:[material transparency: trans].

]

{ #category : #accessing }
TPrimitive >> uvAngle [

	material ifNotNil:[^ material uvAngle].
	texture ifNotNil:[^ texture uvAngle].
	^ 0.
]

{ #category : #accessing }
TPrimitive >> uvOffset [

	material ifNotNil:[^ material uvOffset].
	texture ifNotNil:[^ texture uvOffset].
	^ 0@0.
]

{ #category : #accessing }
TPrimitive >> uvScale [
	texture ifNotNil:[^ texture uvScale].
	material ifNotNil:[^ material uvScale].
	^ 1.0@1.0.
]
