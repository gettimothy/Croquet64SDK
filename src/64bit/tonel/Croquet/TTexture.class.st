"
This is used to create a GL texture from a form, either directly or from a file.

This is dependent upon the TForm class, which handles the actual bits.

tform - this hold both a Squeak Form and the OpenGL GLID for the texture in OpenGL memory.
baseScale - 
uvScale - the uv values can be modified for certain objects like the TPrimitives and the TMesh/TLoad3DSMax. Do that here.
uvOffset - this is used by the TMesh and TLoad3DSMax objects.
mode - used when we render the texture by itself, though it can be used by anything.
uvAngle - again used by the 3DSMax importer for the TMesh objects.

isPremultiplied: if true, indicates that the texture data has premultiplied alpha,
so rendering is done with GLBlendFunc GLOne with: GLOneMinusSrcAlpha.

DAS

"
Class {
	#name : #TTexture,
	#superclass : #TRectangle,
	#instVars : [
		'tform',
		'baseScale',
		'isPremultiplied',
		'textureMode',
		'uvScale',
		'uvOffset',
		'uvAngle',
		'textureMatrix'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TTexture >> bMipmap [

	^ tform bMipmap.
]

{ #category : #accessing }
TTexture >> computeTextureMatrix [
	(uvAngle = 0.0 and:[uvOffset = 0.0 and:[uvScale x = 1.0 and:[uvScale y = 1.0]]])
		ifTrue:[^textureMatrix := nil].
	textureMatrix := Matrix4x4 identity.
	textureMatrix rotationAroundZ: uvAngle.
	textureMatrix scaling: (Vector3 x: uvScale x y: uvScale y z: 1.0).
	textureMatrix translation: (Vector3 x: uvOffset x y: uvOffset y z: 0.0).
	^textureMatrix
]

{ #category : #copying }
TTexture >> copy [

	^ self shallowCopy.
]

{ #category : #render }
TTexture >> disable: ogl [
	"TTexture overrides parent implementation (since this is a port of old code to a new framework), but eventually should work within the framework."

	(tform notNil & ogl changeTexture) ifFalse:[^false].
	isPremultiplied ifTrue: [
		ogl glPopAttrib.
	].
	textureMatrix ifNotNil: [
		ogl glTexEnvi: GLTextureEnv with: GLTextureEnvMode with: GLModulate;
			glMatrixMode:GLTexture;
			glPopMatrix;
			glMatrixMode: GLModelview.
	].
	ogl glDisable: GLTexture2d.

]

{ #category : #render }
TTexture >> enable: ogl [
	"TTexture overrides parent implementation (since this is a port of old code to a new framework), but eventually should work within the framework."

	(tform notNil and: [ogl installTexture: tform]) ifTrue:[
		ogl glEnable: GLTexture2d.
	
		isPremultiplied ifTrue: [
			ogl glPushAttrib: GLColorBufferBit.
			ogl glBlendFunc: GLOne with: GLOneMinusSrcAlpha.
		].
		ogl glTexParameteri: GLTexture2d with: GLTextureWrapS with:GLRepeat;
			glTexParameteri: GLTexture2d with: GLTextureWrapT with:GLRepeat.

		ogl glTexEnvi: GLTextureEnv with: GLTextureEnvMode with: textureMode.

		textureMatrix ifNotNil:[
			ogl glMatrixMode:GLTexture;
				glPushMatrix;
				glLoadTransposeMatrixf: textureMatrix;
				glMatrixMode: GLModelview.
		].
	].

]

{ #category : #accessing }
TTexture >> extension [
	
	^ tform extension.
]

{ #category : #accessing }
TTexture >> extent: ext [

	super extent: ext.
	baseScale := (extent x/tform extent x) asFloat.
]

{ #category : #accessing }
TTexture >> fileName [

	^ tform fileName.
]

{ #category : #initialize }
TTexture >> flipVertically [
	"Flip the texture vertically"
	tform form flipVertically.
	tform updateAll.

]

{ #category : #initialize }
TTexture >> initialize [
	super initialize.
	textureMode := GLModulate.
	uvScale := 1@1.
	uvAngle := 0.
	uvOffset := 0@0.
	textureMatrix := nil.

]

{ #category : #initialize }
TTexture >> initializeOpaque: aBool extent: targetExtent [
| mat |
	self 
		initializeWithForm: (Form extent: targetExtent depth: 32) 
		mipmap: false "aCroquetWorld ogl autoMipmap"
		shrinkFit: false. "the form needs to grow"
	self uvScale: (tform extent/tform extent) asFloatPoint.
	mat := TMaterial new.
	aBool ifTrue:[
		mat ambientColor: #(1.0 1.0 1.0 1).
		mat diffuseColor: #(1.0 1.0 1.0 1).
	] ifFalse:[
		mat ambientColor: #(1.0 1.0 1.0 0.9).
		mat diffuseColor: #(1.0 1.0 1.0 0.9).
	].
	mat emissiveColor: #(1.0 1.0 1.0 1.0).
	super material: mat.
	^self.
]

{ #category : #initialize }
TTexture >> initializeWithFileName: fName [

	^self initializeWithFileName: fName mipmap: true shrinkFit: false.

]

{ #category : #initialize }
TTexture >> initializeWithFileName: fName mipmap: bMM [

	^self initializeWithFileName: fName mipmap: bMM shrinkFit: false.


]

{ #category : #initialize }
TTexture >> initializeWithFileName: fName mipmap: bMM shrinkFit: bSF [ 

	^self initializeWithFileName: fName mipmap: bMM shrinkFit: bSF extension: nil.


]

{ #category : #initialize }
TTexture >> initializeWithFileName: fName mipmap: bMM shrinkFit: bSF extension: ext [

	tform := TFormManager default addFileNamed: fName mipmap: bMM shrinkFit: bSF extension: ext.
	tform ifNil:[tform := TForm defaultTForm thumb. Transcript cr; show:'TForm File: <'; show: fName; show:'> was not found. Using default texture.' ]. 
	
	self setup.

]

{ #category : #initialize }
TTexture >> initializeWithForm: baseForm mipmap: bMM shrinkFit: bSF [ 

	self initializeWithForm: baseForm mipmap: bMM shrinkFit: bSF extension: nil.

]

{ #category : #initialize }
TTexture >> initializeWithForm: baseForm mipmap: bMM shrinkFit: bSF extension: ext [

	tform := TForm fromForm: baseForm mipmap: bMM shrinkFit: bSF extension: ext.
	self setup.
]

{ #category : #initialize }
TTexture >> initializeWithTForm: tf [

	tform := tf.
	self setup.
]

{ #category : #accessing }
TTexture >> invalidate: aRect [

	tform invalidate: aRect.
]

{ #category : #accessing }
TTexture >> isPremultiplied [

	"Is this texture deemed to contain premultiplied color values
	 (usually as a result of supersampling without normalization,
      such as in a dynamically generated image) ?

	(The value is specified via #isPremultiplied:flag,
	it is not computed automatically.)."

	^ isPremultiplied
]

{ #category : #accessing }
TTexture >> isPremultiplied: bFlag [

	"Specify whether this texture contains premultiplied color values
	 (usually as a result of supersampling without normalization,
      such as in a dynamically generated image). 

	 Default is false."

	isPremultiplied := bFlag
]

{ #category : #accessing }
TTexture >> isStatic [
	^ tform isStatic.
]

{ #category : #testing }
TTexture >> isTexture [

	^ true.
]

{ #category : #accessing }
TTexture >> magFilter [
	^ tform magFilter.
]

{ #category : #accessing }
TTexture >> minFilter [
	^ tform minFilter.
]

{ #category : #accessing }
TTexture >> originalAspect [
	"The aspect ratio of the image material or other form content
	before being transformed into powers of two."

	^ tform extent y / tform extent x asFloat 
]

{ #category : #accessing }
TTexture >> originalExtent [
	"The extent of the image material or other form content
	before being transformed into powers of two."

	^ tform extent
]

{ #category : #'fileIn/Out' }
TTexture >> postImportFromIslandCopier: importer [
	super postImportFromIslandCopier: importer.
	tform ifNotNil:[
		"Ensure that we only have one copy of the target tform in the current island"
		| formKey existing |
		formKey := tform sha asSymbol.
		existing := self island at: formKey.
		existing ifNil:[self island at: formKey put: (existing := tform)].
		tform := existing.
	].
]

{ #category : #accessing }
TTexture >> scale [

	^ baseScale.
]

{ #category : #accessing }
TTexture >> scale: sc [

	baseScale := baseScale * sc.
	self translation: (self translation * sc).
	extent := tform extent * baseScale. 	"save the original value if we have to render this object."
	self boundsChanged.

]

{ #category : #initialize }
TTexture >> setup [

	isPremultiplied := false.
	baseScale := 0.02.
	extent := tform extent * baseScale.
	self aspectFixed: true.
	self aspect: (extent y/extent x) asFloat.
	self texture: self.
"	extent := extent * baseScale." 	"save the original value if we have to render this object."
	self objectName: tform url copy.

]

{ #category : #accessing }
TTexture >> shrinkFit [

^ tform bShrinkFit.
]

{ #category : #accessing }
TTexture >> shrinkFit: bSF [

 tform shrinkFit: bSF.
]

{ #category : #accessing }
TTexture >> target [

	^ tform target.
]

{ #category : #accessing }
TTexture >> targetExtent [

	^ tform extent.
]

{ #category : #accessing }
TTexture >> targetForm [
	^tform form.
]

{ #category : #accessing }
TTexture >> textureForm [
	^tform form.
]

{ #category : #accessing }
TTexture >> textureMatrix [
	"Answer the OpenGL texture matrix (derived from the uv* set of attributes)"
	^textureMatrix
]

{ #category : #accessing }
TTexture >> textureMatrix: aMatrix4x4 [
	"Set the OpenGL texture matrix (derived from the uv* set of attributes)"
	textureMatrix := aMatrix4x4
]

{ #category : #accessing }
TTexture >> textureMode [
	"Answer the OpenGL blend mode used for this texture"
	^textureMode
]

{ #category : #accessing }
TTexture >> textureMode: aBlendMode [
	"Set the OpenGL blend mode used for this texture"
	textureMode := aBlendMode
]

{ #category : #accessing }
TTexture >> tform [
	^tform
]

{ #category : #render }
TTexture >> upload [

	tform updateAll.
]

{ #category : #accessing }
TTexture >> uvAngle [
	"Answer the angle of u,v coordinates"
	^uvAngle
]

{ #category : #accessing }
TTexture >> uvAngle: degrees [
	"Set the angle of u,v coordinates"
	uvAngle := degrees.
	self computeTextureMatrix.
]

{ #category : #accessing }
TTexture >> uvOffset [
	"Answer the offset for u,v coordinates."
	^uvOffset
]

{ #category : #accessing }
TTexture >> uvOffset: aPoint [
	"Set the offset for u,v coordinates."
	uvOffset := aPoint asPoint.
	self computeTextureMatrix.
]

{ #category : #accessing }
TTexture >> uvScale [
	"Answer the scale for texture coordinates"
	^uvScale
]

{ #category : #accessing }
TTexture >> uvScale: aPoint [
	"Set the scale for texture coordinates"
	uvScale := aPoint asPoint.
	self computeTextureMatrix.
]
