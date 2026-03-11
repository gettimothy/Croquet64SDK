"
SimpleWorld is used to illustrate the construction and population of a new Island. It is designed to be linked with the RecurseWorld Island.
"
Class {
	#name : #SimpleWorld,
	#superclass : #Object,
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Islands'
}

{ #category : #'instance creation' }
SimpleWorld class >> islandID [
	^TObjectID readHexFrom: '571ba0e67028545ff46eb6989cc43ebc'
]

{ #category : #initialize }
SimpleWorld >> initialize [

	| space portal sky win p3 pic |

	space := TSpace new.
	space registerGlobal:#masterSpace.
	self makeLights: space.
	self makeFloor:space fileName:'lawn.bmp'.
	self makeKay: space.
	self makePyramid: space.

	win := TWindow new.
	win translation: 0@0@(-20).
	space addChild: win.

	portal := TPortal new.
	portal registerGlobal:#portal1.
	portal extent:5@5.
	win contents: portal.

	sky := TSkyBox new initializeWithFileName: 'JUL'.
	space addChild: sky.
	sky step. 
	"get going"

	p3 := TPortal3D new.
	p3 translation: 10@(-1)@10.
	space addChild: p3.
	p3 registerGlobal:#portal3D.

	TScrollBox3D new initializeWithContents: p3.

	pic := TRotTexture
				new initializeWithFileName: 'KAY.bmp'
				mipmap: true
				shrinkFit: false.
	pic translation:0@0@(-2).
	space addChild: pic.
]

{ #category : #initialize }
SimpleWorld >> makeFloor: space fileName: txtrName [

	| floor txtr |

	txtr := TTexture new initializeWithFileName: txtrName
				mipmap: true
				shrinkFit: false.
	txtr uvScale: 8.0@8.0.

	floor := TCube new.
	floor extentX:80 y:0.5 z: 80.
	floor translationX: 0 y: -6.0 z: 0.0.
	floor texture: txtr.
	floor objectName: 'floor' copy.
	space addChild: floor.


]

{ #category : #initialize }
SimpleWorld >> makeKay: sp [
	| env pic win tframe |
	pic := TTexture
				new initializeWithFileName: 'KAY.bmp'
				mipmap: true
				shrinkFit: false.

	env := TTexture
				new initializeWithFileName: 'SkyBoxJULRT.bmp' 
				mipmap: true
				shrinkFit: false.

	tframe := TWaves initializeWithSize: 20@20.
	tframe texture: pic.
	tframe envTexture: env.
	tframe divisions:3@3.
	win := TWindow new.
	win contents: tframe.
	win translationX: 7 y: 0.0 z: -10.0.
	sp addChild: win.


]

{ #category : #initialize }
SimpleWorld >> makeLights: space [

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

{ #category : #initialize }
SimpleWorld >> makePyramid: sp [
	| pyr matNorm spinner |
	pyr := TSierpinski new.
	matNorm := TMaterial new.
	matNorm ambientColor: #(0.9 0.6 0.5 0.5).
	matNorm diffuseColor: #(0.9 0.6 0.5 0.5).
	pyr material: matNorm.
	pyr scale: 5.0.
	pyr depth: 3.

	spinner := TSpinner new.
	spinner translationX: -10 y:0 z: -10.
	spinner contents: pyr.
	sp addChild: spinner.

]

{ #category : #windows }
SimpleWorld >> makeWidget: uri scale: scl [

	| frame fileName |
	fileName := FileDirectory pathFromURI: uri.
	frame := (TLoad3DSMax new initializeWithFileName: fileName scale: scl) frame.
	frame boundsDepth: 1.
	frame initBounds.
	frame do:[ :tf |
		tf isMesh ifTrue:[ tf materialList do:[ :ml |
			ml ambientColor: #(0.2 0.5 1.0 0.8).
			ml diffuseColor:#(0.2 0.5 1.0 0.8).
			ml textureMode: GLModulate.
		]].
		tf checkAlpha.
	].
	^frame
]
