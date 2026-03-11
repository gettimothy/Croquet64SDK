"
TParticleTxtr is a textured particle.

DAS
"
Class {
	#name : #TParticleTxtr,
	#superclass : #TParticle,
	#instVars : [
		'textures',
		'texture',
		'pTexture',
		'rectangle'
	],
	#category : #'Croquet-Objects'
}

{ #category : #initialize }
TParticleTxtr >> addTexture: txtr [

	texture := txtr.
	rectangle := TRectangle new extent: txtr extent.
"	pTexture ifNil:[ textures := OrderedCollection new.
					pTexture := OrderedCollection ofSize: size.
					1 to: size do:[:index | pTexture at: index put: txtr.].
					].
	textures add: txtr."
]

{ #category : #render }
TParticleTxtr >> doRenderColor: ogl [
	| mat yaw |

	ogl glMultMatrixf: self globalTransform orthoNormInverse transposed.
	mat := Matrix4x4 identity.
	material enable: ogl.
	texture enable: ogl.
	billBoard ifTrue:[
		yaw := ogl camera globalYaw.
		mat rotationAroundY: yaw.
		].
	1 to: size do:[:index |
"		pt := pTexture at: index."
		mat translation: (pPosition at: index).
		ogl glPushMatrix. 
		ogl glMultMatrixf: mat transposed. 
		ogl glColor4fv: (pColor at: index).
		rectangle render: ogl.
		ogl glPopMatrix.
	].
	texture disable: ogl.
	material disable: ogl.

]

{ #category : #render }
TParticleTxtr >> doRenderColorX: ogl [
	| mat yaw |

	mat := Matrix4x4 identity.
	material enable: ogl.
	texture enable: ogl.
	billBoard ifTrue:[
		yaw := self globalYaw - ogl camera globalYaw.
		mat rotationAroundY: yaw negated.
		].
	1 to: size do:[:index |
"		pt := pTexture at: index."
		mat translation: (pPosition at: index).
		ogl glPushMatrix. 
		ogl glMultMatrixf: mat transposed. 
		ogl glColor4fv: (pColor at: index).

		rectangle render: ogl.
		ogl glPopMatrix.
	].
	texture disable: ogl.
	material disable: ogl.

]

{ #category : #render }
TParticleTxtr >> doRenderMonochrome: ogl [
	| pt mat yaw  |

	endColor ifNotNil:[^ self doRenderColor: ogl].

	mat := Matrix4x4 identity.
	material enable: ogl.
	billBoard ifTrue:[
		yaw := self globalYaw - ogl camera globalYaw.
		mat rotationAroundY: yaw negated.
		].
	1 to: size do:[:index |
		pt := pTexture at: index.

		mat translation: (pPosition at: index).
		ogl glPushMatrix; 
			glMultMatrixf: mat transposed. 
		pt renderPrimitive: ogl.
		ogl glPopMatrix.
		].
	material disable: ogl.

]

{ #category : #render }
TParticleTxtr >> hasAlpha [

	^ true.
]
