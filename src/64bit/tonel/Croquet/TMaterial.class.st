"
TMaterial is used to maintain and set material properties of objects. It can also be rendered itself to aid the design of the material. It displays the canonical teapot when used this way.

ambientColor - 
diffuseColor -
specularColor -
emissiveColor -
shininess - 
transparency -
renderObject - object to use if we use the TMaterial in a render hierarchy
cullFace - determine if we should cull the back faces of the object being rendered.
flipFace - determine if we should just render the back faces or not
fullBright - ignore lighting, just use full bright lighting
texture - texture to be used as part of the material
textureMode - the OpenGL GlTexture mode.
subMaterialList - list of materials, typically used by the TMeshes.
uvScale - scaling of the TTexture
scale - scale of the material when used as a rendered object
boundSphere - bound of the rendered object

DAS

"
Class {
	#name : #TMaterial,
	#superclass : #TFrame,
	#instVars : [
		'ambientColor',
		'diffuseColor',
		'specularColor',
		'emissiveColor',
		'shininess',
		'transparency',
		'renderObject',
		'cullFace',
		'flipFace',
		'fullBright',
		'texture',
		'allowWireFrame',
		'saveWire',
		'subMaterialList',
		'scale',
		'boundSphere'
	],
	#classVars : [
		'DefaultAmbient',
		'DefaultDiffuse',
		'DefaultEmissive',
		'DefaultShininess',
		'DefaultSpecular',
		'DefaultWhite',
		'OGLDefaultAmbient',
		'OGLDefaultDiffuse',
		'OGLDefaultEmissive',
		'OGLDefaultShininess',
		'OGLDefaultSpecular'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'class initialization' }
TMaterial class >> defaultAmbientColor [

	^ DefaultAmbient copy.
]

{ #category : #'class initialization' }
TMaterial class >> defaultDiffuseColor [

	^ DefaultDiffuse copy.
]

{ #category : #'class initialization' }
TMaterial class >> defaultEmissiveColor [

	^ DefaultEmissive copy.
]

{ #category : #'class initialization' }
TMaterial class >> defaultOGLAmbientColor [

	^ OGLDefaultAmbient copy.
]

{ #category : #'class initialization' }
TMaterial class >> defaultOGLDiffuseColor [

	^ OGLDefaultDiffuse copy.
]

{ #category : #'class initialization' }
TMaterial class >> defaultOGLEmissiveColor [

	^ OGLDefaultEmissive copy.
]

{ #category : #'class initialization' }
TMaterial class >> defaultOGLShininess [

	^ OGLDefaultShininess.
]

{ #category : #'class initialization' }
TMaterial class >> defaultOGLSpecularColor [

	^ OGLDefaultSpecular copy.
]

{ #category : #'class initialization' }
TMaterial class >> defaultShininess [

	^ DefaultShininess.
]

{ #category : #'class initialization' }
TMaterial class >> defaultSpecularColor [

	^ DefaultSpecular copy.
]

{ #category : #'class initialization' }
TMaterial class >> enableDefault:ogl [

	| trans |
	ogl transparency = 1.0 ifTrue:[
		ogl glMaterialfv: GLFront with: GLSpecular with: DefaultSpecular;
			glMaterialfv: GLFront with: GLDiffuse with: DefaultDiffuse;
			glMaterialfv: GLFront with: GLAmbient with: DefaultAmbient;
			glMaterialfv: GLFront with: GLEmission with: DefaultEmissive;
			glMaterialfv: GLFront with: GLShininess with: DefaultShininess.
	]ifFalse:[
		trans := #(1 1 1 1)  asFloatArray.
		trans at: 4 put: ogl transparency.
		ogl glMaterialfv: GLFront with: GLSpecular with: DefaultSpecular*trans;
			glMaterialfv: GLFront with: GLDiffuse with: DefaultDiffuse*trans;
			glMaterialfv: GLFront with: GLAmbient with: DefaultAmbient*trans;
			glMaterialfv: GLFront with: GLEmission with: DefaultEmissive*trans;
			glMaterialfv: GLFront with: GLShininess with: DefaultShininess.
	].

]

{ #category : #'class initialization' }
TMaterial class >> enableOGLDefault:ogl [

	| trans |
	ogl transparency = 1.0 ifTrue:[
		ogl glMaterialfv: GLFront with: GLSpecular with: OGLDefaultSpecular;
			glMaterialfv: GLFront with: GLDiffuse with: OGLDefaultDiffuse;
			glMaterialfv: GLFront with: GLAmbient with: OGLDefaultAmbient;
			glMaterialfv: GLFront with: GLEmission with: OGLDefaultEmissive;
			glMaterialf: GLFront with: GLShininess with: OGLDefaultShininess.
	]ifFalse:[
		trans := #(1 1 1 1)  asFloatArray.
		trans at: 4 put: ogl transparency.
		ogl glMaterialfv: GLFront with: GLSpecular with: OGLDefaultSpecular*trans;
			glMaterialfv: GLFront with: GLDiffuse with: OGLDefaultDiffuse*trans;
			glMaterialfv: GLFront with: GLAmbient with: OGLDefaultAmbient*trans;
			glMaterialfv: GLFront with: GLEmission with: OGLDefaultEmissive*trans;
			glMaterialf: GLFront with: GLShininess with: OGLDefaultShininess.
	].

]

{ #category : #'class initialization' }
TMaterial class >> initialize [
	"TMaterial initialize"
	DefaultAmbient := #(0.5 0.5 0.5 1.0) asVectorColor.
	DefaultDiffuse := #(0.5 0.5 0.5 1.0) asVectorColor.
	DefaultSpecular := #(0.0 0.0 0.0 1.0) asVectorColor.
	DefaultEmissive :=  #(0.0 0.0 0.0 1.0) asVectorColor.
	DefaultShininess := #(0.0 0.0 0.0 0.0) asVectorColor.
	DefaultWhite := #(1 1 1)  asVectorColor.

	OGLDefaultAmbient := #(0.2 0.2 0.2 1.0) asVectorColor.
	OGLDefaultDiffuse := #(0.8 0.8 0.8 1.0) asVectorColor.
	OGLDefaultSpecular := #(0.0 0.0 0.0 1.0) asVectorColor.
	OGLDefaultEmissive :=  #(0.0 0.0 0.0 1.0) asVectorColor.
	OGLDefaultShininess := #(0.0 0.0 0.0 0.0) asVectorColor.

]

{ #category : #accessing }
TMaterial >> allowWireFrame: bool [

	allowWireFrame := bool.
]

{ #category : #accessing }
TMaterial >> ambientColor [

	^ ambientColor.
]

{ #category : #accessing }
TMaterial >> ambientColor: ac [

	| acol |
	acol := ac.
	acol class = Color ifTrue:[acol := acol asVectorColor].
	acol class = TranslucentColor ifTrue:[ acol := acol asVectorColor].
	acol size = 3 ifTrue:[acol := acol@ambientColor alpha].
	ambientColor := acol asVectorColor.	
]

{ #category : #accessing }
TMaterial >> boundSphere [

	boundSphere ifNil:[
		boundSphere := TBoundSphere localPosition: 0@0@0 radius: scale.
		boundSphere frame: self.
	].
	^ boundSphere.
]

{ #category : #accessing }
TMaterial >> color: aColor [
	ambientColor := aColor  asVectorColor.
	diffuseColor := ambientColor copy.

]

{ #category : #accessing }
TMaterial >> colorize: col [
	"Preserve alpha when colorizing material"
	| ac dc |
	ac := col asVectorColor copy.
	ac alpha: ambientColor alpha.
	dc := col asVectorColor copy.
	dc alpha: diffuseColor alpha.
	self ambientColor: ac.
	self diffuseColor: dc.

]

{ #category : #accessing }
TMaterial >> cullFace [

	^ cullFace.
]

{ #category : #accessing }
TMaterial >> cullFace: bool [

	cullFace := bool.
]

{ #category : #accessing }
TMaterial >> diffuseColor [

	^ diffuseColor.
]

{ #category : #accessing }
TMaterial >> diffuseColor: dc [

	| dcol |
	dcol := dc.
	dcol class = Color ifTrue:[ dcol := dcol asVectorColor].
	dcol class = TranslucentColor ifTrue:[ dcol := dcol asVectorColor].
	dcol size = 3 ifTrue:[dcol := dcol@diffuseColor alpha].
	diffuseColor := dcol asVectorColor.
]

{ #category : #render }
TMaterial >> disable: ogl [

	ogl forceHilite ifNotNil: [
		ogl glMaterialfv: GLFront with: GLAmbient with: DefaultAmbient.
		ogl glMaterialfv: GLFront with: GLDiffuse with: DefaultDiffuse.
		ogl glMaterialfv: GLFront with: GLEmission with:  DefaultEmissive.
		"(Specular was already cleared to default, by the enable: path.)"
	] ifNil: [
		fullBright ifTrue:[
			ogl glEnable: GLLighting.
			ogl popFog.
		] ifFalse:[
		"	ogl glPopAttrib."
			ogl glMaterialfv: GLFront with: GLSpecular with: DefaultSpecular.
			ogl glMaterialfv: GLFront with: GLDiffuse with: DefaultDiffuse.
			ogl glMaterialfv: GLFront with: GLAmbient with: DefaultAmbient.
			ogl glMaterialfv: GLFront with: GLEmission with:  DefaultEmissive.
			ogl glMaterialfv: GLFront with: GLShininess with: DefaultShininess.
		].
	].

	texture ifNotNil:[texture disable: ogl].

	flipFace ifTrue:[ ogl flipFace.].
	ogl setCull.
	allowWireFrame ifFalse:[
		ogl forceWire: saveWire.
	].

]

{ #category : #accessing }
TMaterial >> emissiveColor [

	^ emissiveColor.
]

{ #category : #accessing }
TMaterial >> emissiveColor: ec [

	emissiveColor := ec asVectorColor.
]

{ #category : #render }
TMaterial >> enable: ogl [

	| trans transx hilite |

	hilite := ogl forceHilite.
	hilite ifNotNil: [
		"This is not a 'hot' code path since highlighting is a special situation,
	       so we can take enough care to create a nice appearance."
		transx := transparency * ogl transparency.
		ogl glMaterialfv: GLFront with: GLDiffuse with: ((diffuseColor+hilite)/2 alpha:transx).
		ogl glMaterialfv: GLFront with: GLAmbient with: ((ambientColor+hilite)/2 alpha:transx).
		ogl glMaterialfv: GLFront with: GLEmission with: ((diffuseColor+hilite)/2 alpha:transx).  "Glow."
		ogl glMaterialfv: GLFront with: GLSpecular with: DefaultSpecular. "No need to clear this after."
	] ifNil: [
		fullBright ifTrue:[
			ogl glDisable: GLLighting.
			ogl glColor4fv: diffuseColor.
			ogl pushFog.
			"ogl glColor3fv: DefaultWhite."
		] ifFalse:[
			transx := transparency * ogl transparency.
		"	ogl glPushAttrib: GLCurrentBit."
			transx = 1.0 ifTrue:[
				ogl glMaterialfv: GLFront with: GLSpecular with: specularColor;
					glMaterialfv: GLFront with: GLDiffuse with: diffuseColor;
					glMaterialfv: GLFront with: GLAmbient with: ambientColor;
					glMaterialfv: GLFront with: GLEmission with: emissiveColor;
					glMaterialfv: GLFront with: GLShininess with: shininess.
			] ifFalse:[
				trans := #(1 1 1 1)  asFloatArray.
				trans at: 4 put: transx.
				ogl glMaterialfv: GLFront with: GLSpecular with: specularColor*trans;
					glMaterialfv: GLFront with: GLDiffuse with: diffuseColor*trans;
					glMaterialfv: GLFront with: GLAmbient with: ambientColor*trans;
					glMaterialfv: GLFront with: GLEmission with: emissiveColor*trans;
					glMaterialfv: GLFront with: GLShininess with: shininess.
			].
		].
	].
	texture ifNotNil:[texture enable: ogl].
	cullFace ifFalse:[ ogl glDisable: GLCullFace.].
	flipFace ifTrue:[ ogl flipFace. ].
	allowWireFrame ifFalse:[
		saveWire := ogl forceWire.
		ogl forceWire: false.
	].
]

{ #category : #accessing }
TMaterial >> flipFace [

	^ flipFace.
]

{ #category : #accessing }
TMaterial >> flipFace: bool [

	flipFace := bool.
]

{ #category : #accessing }
TMaterial >> fullBright [

	^ fullBright.
]

{ #category : #accessing }
TMaterial >> fullBright: bool [

	fullBright := bool.
]

{ #category : #accessing }
TMaterial >> hasAlpha [

	(diffuseColor at: 4) < 1.0 ifTrue: [^ true].
	transparency < 1.0 ifTrue:[^ true].
	^ false.
]

{ #category : #initialize }
TMaterial >> initialize [
	super initialize.	
	self ambientColor:  DefaultAmbient copy.
	self diffuseColor:  DefaultDiffuse copy.
	self specularColor: DefaultSpecular copy.
	self emissiveColor: DefaultEmissive copy.
	shininess := DefaultShininess.
	cullFace := true.
	flipFace := false.
	fullBright := false.
	visible := true.
	scale := 1.0.
	transparency := 1.0.
	allowWireFrame := true.
	^self

]

{ #category : #initialize }
TMaterial >> oglDefault [

	self ambientColor:  OGLDefaultAmbient copy.
	self diffuseColor:  OGLDefaultDiffuse copy.
	self specularColor: OGLDefaultSpecular copy.
	self emissiveColor: OGLDefaultEmissive copy.
	shininess := OGLDefaultShininess.

]

{ #category : #copying }
TMaterial >> postCopy [

	super postCopy.
	ambientColor := ambientColor copy.
	diffuseColor := diffuseColor copy.
	specularColor := specularColor copy.
	emissiveColor := emissiveColor copy.
	subMaterialList ifNotNil:[
		subMaterialList := subMaterialList collect:[:mat| mat copy].
	].
	^self
]

{ #category : #printing }
TMaterial >> printOn: aStream [ 

	super printOn: aStream. 
	texture ifNotNil:[
		aStream nextPut: $[. 
		texture printOn: aStream.
		aStream nextPut: $].
	].
	subMaterialList ifNotNil:[ 
		aStream nextPut:$[.
		subMaterialList printOn: aStream.
		aStream nextPut: $].
	].

]

{ #category : #initialize }
TMaterial >> randomNice [

	self randomNiceWithFloor: 0.5.
]

{ #category : #initialize }
TMaterial >> randomNiceWithFloor: floor [

	| prg r g b |
	prg := Random new.

#( 1000000.0 0.0 0.0 0.0)asFloatArray.
	self shininess: #( 1000000.0 0.0 0.0 0.0)asFloatArray.
	self ambientColor:  #(0.1 0.1 0.1 1.0).
	self emissiveColor: #(0.0 0.0 0.0 1.0).

	r := prg next * (1.0 - floor) + floor.
	g := prg next * (1.0 - floor) + floor.
	b := prg next * (1.0 - floor) + floor.
	self diffuseColor:  {r.   g.   b.   1.0}.

	r := 1.0 - r.
	g := 1.0 - g.
	b := 1.0 - b.
	self specularColor: {r.   g.   b.   1.0}.

]

{ #category : #render }
TMaterial >> render: ogl [

	self hasAlpha ifFalse:[
		ogl glPushMatrix.

		renderObject ifNil: [ renderObject := TCube new. renderObject scale: scale.].
		self enable: ogl.
		renderObject render: ogl.
		ogl glPopMatrix.].
]

{ #category : #render }
TMaterial >> renderAlpha: ogl [

	ogl glPushMatrix.

	renderObject ifNil: [ renderObject := TCube new. ].
	self enable: ogl.
	renderObject render: ogl.
	self disable: ogl.
	ogl glPopMatrix.
]

{ #category : #accessing }
TMaterial >> scale: scl [

	super scale: scl.
	scale := scl.
	boundSphere ifNotNil:[
		boundSphere := TBoundSphere localPosition:0@0@0 radius: scale.
	].
]

{ #category : #accessing }
TMaterial >> shininess [
	
	^ shininess.
]

{ #category : #accessing }
TMaterial >> shininess: s [

	shininess := s.
]

{ #category : #accessing }
TMaterial >> specularColor [

	^ specularColor.
]

{ #category : #accessing }
TMaterial >> specularColor: sc [

	specularColor := sc asVectorColor.
]

{ #category : #accessing }
TMaterial >> subMaterialList [

	^ subMaterialList.
]

{ #category : #accessing }
TMaterial >> subMaterialList: sml [

	subMaterialList := sml.
]

{ #category : #accessing }
TMaterial >> texture [

	^ texture.
]

{ #category : #accessing }
TMaterial >> texture: txtr [

	texture := txtr.
]

{ #category : #accessing }
TMaterial >> textureMode [
	"OBSOLETE. Remove this."
	^texture ifNil:[GLModulate] ifNotNil:[texture textureMode].
]

{ #category : #accessing }
TMaterial >> textureMode: tm [
	texture ifNotNil:[texture textureMode: tm]
]

{ #category : #accessing }
TMaterial >> transparency [

	^ transparency.
]

{ #category : #accessing }
TMaterial >> transparency: trans [

	transparency := trans.
]

{ #category : #accessing }
TMaterial >> uvAngle [
	"OBSOLETE. Remove this."
	^texture ifNil:[0.0] ifNotNil:[texture uvAngle]
]

{ #category : #accessing }
TMaterial >> uvAngle: uva [
	"OBSOLETE. Remove this."
	texture ifNotNil:[texture uvAngle: uva]
]

{ #category : #accessing }
TMaterial >> uvOffset [
	"OBSOLETE. Remove this."
	^texture ifNil:[0.0@0.0] ifNotNil:[texture uvOffset]
]

{ #category : #accessing }
TMaterial >> uvOffset: uvo [
	"OBSOLETE. Remove this."
	texture ifNotNil:[texture uvOffset: uvo].
]

{ #category : #accessing }
TMaterial >> uvScale [ 
	"OBSOLETE. Remove this."
	^texture ifNil:[1.0@1.0] ifNotNil:[texture uvScale]
]

{ #category : #accessing }
TMaterial >> uvScale: uvs [
	"OBSOLETE. Remove this."
	texture ifNotNil:[texture uvScale: uvs]
]
