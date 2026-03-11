"
TLogoBug is a texture that is placed into one of the corners:
#topLeft
#topRight
#bottomLeft
#bottomRight

I still need to complete this.
"
Class {
	#name : #TLogoBug,
	#superclass : #TTexture,
	#instVars : [
		'corner'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TLogoBug >> corner: crnr [

	corner := crnr.
]

{ #category : #initialize }
TLogoBug >> initialize [

	super initialize.
	corner := #topRight. "default corner"
	self material color:(VectorColor r:1 g:1 b:1 a:0.99).
	self material fullBright: true.
	self checkAlpha.
]

{ #category : #initialize }
TLogoBug >> rearrange: ogl [

	| cornerVector width |
	
	cornerVector := ogl camera cornerVector.
	width := cornerVector x/2.
	self extent:width@width.
	self translation: cornerVector-(width/1.8@(width/2.8) @0).

]
