"
TLight

- Spaces. Each space can contain any number of lights, but only the closest eight are actually enabled, with the furthest two linearly fading depending upon distance ratios. The limit of eight lights is a hard coded issue with OpenGL. The lights and their frames are stored in an array in the TSpace object. When a TSpace is rendered, it activates the lights first.

- Visibility. Lights are render objects that can be visible or not. This is to help in placing them. A visible light is represented either with a TSphere for positional, a TCylinder for spot, or two TCylinders for directional. These objects are rendered with an alpha value in the color of the light. 

- Locality. A light can be applied only to a frame and its children by setting local to true. Otherwise, it is global to the containing space.

- Attenuation. This assumes constant attenuation for performance reasons.


Things to do:

	- Need to utilize material types for rendering light objects.

type - the kind of light this is.
	#directional - light is positioned at infinity, rays are parallel.
	#point - light is positioned at a specific point location and radiating from this.
	#spot - point light with a focus in a specific direction - a spot light
local - (I don't remember what this is for)
position - OpenGL position flag.
ambientColor - 
diffuseColor - 
specularColor -		light type
spotDirection - 
spotExponent -
spotCutoff -
renderObject - object to use when we render the light. The actual object is determined by the light type.
distance - used to determine the distance from the camera for sorting.

DAS
"
Class {
	#name : #TLight,
	#superclass : #TGroup,
	#instVars : [
		'type',
		'local',
		'position',
		'ambientColor',
		'diffuseColor',
		'specularColor',
		'spotDirection',
		'spotExponent',
		'spotCutoff',
		'renderObject',
		'distance'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'as yet unclassified' }
TLight class >> makeLights: space [

	| light |

"warm light in northwest corner."
	light := TLight new.
	light ambientColor: #(0.3 0.4 0.5 0.6).
	light diffuseColor: #(0.48 0.35 0.4 0.6).
	light specularColor: #(0.3 0.23 0.2 0.5).
	light rotationAroundY: -130.
	light addRotationAroundX: 120.
	space addChild: light.

"cool light diagonally opposite."
	light := TLight new.
	light ambientColor: #(0.1 0.1 0.1 0.1).
	light diffuseColor: #(0.4 0.35 0.48 0.6).
	light specularColor: #(0.2 0.23 0.3 0.5).
	light rotationAroundY: 132.
	light addRotationAroundX: 120.
	space addChild: light.

" fainter green light in third corner."
	light := TLight new.
	light ambientColor: #(0.1 0.1 0.1 0.1).
	light diffuseColor: #(0.1 0.23 0.1 0.4).
	light specularColor: #(0.3 0.2 0.3 0.3).
	light rotationAroundY: 42.
	light addRotationAroundX: 120.
	space addChild: light.

"and another opposite it"
	light := TLight new.
	light ambientColor: #(0.1 0.1 0.1 0.1).
	light diffuseColor: #(0.1 0.23 0.1 0.4).
	light specularColor: #(0.4 0.3 0.2 0.2).
	light rotationAroundY: -42.
	light addRotationAroundX: 120.
	space addChild: light.

]

{ #category : #accessing }
TLight >> ambientColor [

	^ ambientColor.
]

{ #category : #accessing }
TLight >> ambientColor: color [

	ambientColor := color asVectorColor.
]

{ #category : #accessing }
TLight >> diffuseColor [

	^ diffuseColor.
]

{ #category : #accessing }
TLight >> diffuseColor: color [

	diffuseColor := color asVectorColor.
]

{ #category : #accessing }
TLight >> distance [

	^ distance.
]

{ #category : #accessing }
TLight >> distance: dist [

	distance := dist.
]

{ #category : #render }
TLight >> enable: ogl index: lNum [

" lNum initial value must be 1."
	| glLight |

	glLight := GLLight0 + lNum - 1.
	ogl glPushMatrix;

		glMultMatrixf: self globalTransform transposed;
		glLightfv: glLight with: GLPosition with: position.
	type = #spot ifTrue:[ 
		ogl glLightfv: glLight with: GLSpotDirection with: spotDirection;
			glLightf: glLight with: GLSpotExponent with: spotExponent;
			glLightf: glLight with: GLSpotCutoff with: spotCutoff.
		] ifFalse:[
		ogl glLightf: glLight with: GLSpotCutoff with: 180.0.
		"ogl glLightfv: glLight with: GLSpotDirection with: #(0 0 0)asFloatArray;
			glLight: glLight with: GLSpotExponent with: 0.0."
		].
	ogl glLightfv: glLight with: GLAmbient with: ambientColor;
		glLightfv: glLight with: GLDiffuse with: diffuseColor;
		glLightfv: glLight with: GLSpecular with: specularColor;
		glEnable: glLight;
		glPopMatrix.


]

{ #category : #render }
TLight >> enable: ogl index: lNum scaled: scale [

" lNum initial value must be 1."
	| glLight |

	glLight := GLLight0 + lNum - 1.
	ogl glPushMatrix;
		glMultMatrixf: self globalTransform transposed;
		glLightfv: glLight with: GLPosition with: position;
		glLightfv: glLight with: GLAmbient with: (ambientColor*scale);
		glLightfv: glLight with: GLDiffuse with: (diffuseColor*scale);
		glLightfv: glLight with: GLSpecular with: (specularColor*scale);
		glEnable: glLight;
		glPopMatrix.


]

{ #category : #accessing }
TLight >> global [
	^ local not.
]

{ #category : #accessing }
TLight >> global: boolGlobal [
	local := boolGlobal not.
]

{ #category : #events }
TLight >> handlesKeyboard: ptr [

	^true.
]

{ #category : #initialize }
TLight >> initialize [
	"default is a directional light - if w is non-zero then it is a positional"
	super initialize.	
	position      := #(0.0 -1.0  0.0  0.0) asFloatArray.
	ambientColor  := #(1.0  1.0  1.0  1.0)  asVectorColor.
	diffuseColor  := #(1.0  1.0  1.0  1.0)  asVectorColor.
	specularColor := #(1.0  1.0  1.0  1.0)  asVectorColor.
	spotDirection := #(0.0  0.0 -1.0) asFloatArray.
	spotExponent  := 1.0.
	spotCutoff    := 22.5.
	type := #directional.
	local := false.
	^self

]

{ #category : #accessing }
TLight >> initializeRenderObjectIfNeeded [
	visible ifTrue: [self renderObject].
]

{ #category : #testing }
TLight >> isLight [

	^ true.
]

{ #category : #events }
TLight >> keyDown: evt [

	| c |
	c := evt keyValue asCharacter.
	c = $p ifTrue:[ self type: #point.].
	c = $d ifTrue:[ self type: #directional.].
	c = $s ifTrue:[ self type: #spot.].

]

{ #category : #events }
TLight >> keyStroke: evt [

	| c |
	c := evt keyValue asCharacter.
	c = $p ifTrue:[ self type: #point.].
	c = $d ifTrue:[ self type: #directional.].
	c = $s ifTrue:[ self type: #spot.].

]

{ #category : #accessing }
TLight >> local [
	^ local
]

{ #category : #accessing }
TLight >> local: boolLocal [
	local := boolLocal.
]

{ #category : #render }
TLight >> render: ogl [

	ogl glPushMatrix.

	ogl 
		glRotatef: 270.0 
		with: 1.0
		with: 0.0
		with: 0.0.	

"	local ifTrue:[]."

	ogl glPopMatrix.
]

{ #category : #render }
TLight >> renderAlpha: ogl [

	"self render: space."

]

{ #category : #render }
TLight >> renderDirectional [

	| part |

	" This renders a visual representation of a directional light. This is used to orient the light."

	renderObject := TGroup new.

	part := TCylinder new.
	part topRadius: 0.0.
	part baseRadius: 0.5.
	part height: 0.5.	
	renderObject addChild: part.

	part := TCylinder new.
	part baseRadius: 0.25.
	part topRadius: 0.25.
	part height: 0.5.
	part translationX: 0.0 y: -0.5 z:0.0.
	renderObject addChild: part.

	self addChild: renderObject.
]

{ #category : #accessing }
TLight >> renderObject [
	^renderObject ifNil:[
		type = #point ifTrue:[ self renderPoint].	
		type = #directional ifTrue:[ self renderDirectional].
		type = #spot ifTrue:[ self renderSpot].
		renderObject.
		]. 
]

{ #category : #render }
TLight >> renderPoint [

	" This renders a visual representation of a point light source. This is used to orient the light."

	renderObject := TSphere new.
	renderObject radius: 0.5.
	self addChild: renderObject.


]

{ #category : #render }
TLight >> renderSpot [

	| part |

	" This renders a visual representation of a spot light. This is used to orient the light."

	renderObject := TGroup new.

	part := TCylinder new.
	part topRadius: 0.5.
	part baseRadius: 0.25.
	part height: 0.75.		
	renderObject addChild: part.

	part := TCylinder new.
	part baseRadius: 0.25.
	part topRadius: 0.25.
	part height: 0.5.
	part translationX: 0.0 y: -0.5 z:0.0.
	renderObject addChild: part.

	self addChild: renderObject.

]

{ #category : #accessing }
TLight >> specularColor [

	^ specularColor.
]

{ #category : #accessing }
TLight >> specularColor: color [

	specularColor := color asVectorColor.
]

{ #category : #accessing }
TLight >> spotCutoff [
	^ spotCutoff asFloat.
]

{ #category : #accessing }
TLight >> spotCutoff: sc [
	spotCutoff := sc asFloat.
]

{ #category : #accessing }
TLight >> spotDirection [

	^ spotDirection.
]

{ #category : #accessing }
TLight >> spotDirection: sd [

	spotDirection := sd.
]

{ #category : #accessing }
TLight >> spotExponent [
	^ spotExponent.
]

{ #category : #accessing }
TLight >> spotExponent: se [
	spotExponent := se asFloat.
]

{ #category : #accessing }
TLight >> type [

	^ type.
]

{ #category : #accessing }
TLight >> type: tp [

	| |
	
	tp = type ifTrue:[ ^ self ].
	type := tp.
"	pos := self positionV."

	tp = #directional ifTrue:[
		position := #(0 -1.0 0 0) asFloatArray.
		] 
		ifFalse:[
	tp = #point ifTrue:[
		position := #(0 0 0 1) asFloatArray.
		] ifFalse:[
	tp = #spot ifTrue:[
		position := #(0 -1.0 0 1) asFloatArray.
	]]].

"	self positionV: pos."
	self removeAll.
	renderObject := nil.
	self initializeRenderObjectIfNeeded.
	
]

{ #category : #accessing }
TLight >> visible: aBoolean [
	super visible: aBoolean.
	self initializeRenderObjectIfNeeded.

]
