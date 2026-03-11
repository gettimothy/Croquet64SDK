"
TWaves illustrates a simple cellular based wave function to simulate water. It also uses environment mapping. The #texture: message sets the base texture - what shows up under the water, and the #envTexture: message sets the environment map texture.
"
Class {
	#name : #TWaves,
	#superclass : #TRectangle,
	#instVars : [
		'size',
		'surface',
		'force',
		'velocity',
		'fVert',
		'fHorz',
		'fDiag1',
		'fDiag2',
		'normals',
		'textureUV',
		'oneOverSqrtTwo',
		'envTexture',
		'matWater',
		'countDown',
		'nSteps',
		'stepping'
	],
	#category : #'Croquet-Demo'
}

{ #category : #'instance creation' }
TWaves class >> initializeWithSize: sz [

^ self new initializeWithSize: sz
]

{ #category : #accessing }
TWaves >> envTexture: et [
	
	envTexture := et.
]

{ #category : #events }
TWaves >> eventMask [
"random comment to test Git picking it up via squot"
	^ EventPointerOver bitOr: EventPointerDown. 

]

{ #category : #actions }
TWaves >> impulse: index [
	(index >=1 and:[index <= (surface size - (size x+1))]) ifTrue:[
			surface at: index put: 2.0.
			surface at: index+1 put: 2.0.
			surface at: index + size x put: 2.0.
			surface at: index + size x + 1 put: 2.0. ].
	countDown := 300.
	stepping ifFalse:[
		stepping := true.
		self step].
]

{ #category : #initialize }
TWaves >> initialize [
	super initialize.
	stepping := false.
]

{ #category : #initialize }
TWaves >> initializeWithSize: sz [

	| nCell |
	size := sz.
	nCell := size x * size y.

	surface := FloatArray ofSize: nCell.
	force := FloatArray ofSize: nCell.
	velocity := FloatArray ofSize: nCell.
	fVert := FloatArray ofSize: nCell.
	fHorz := FloatArray ofSize: nCell.
	fDiag1 := FloatArray ofSize: nCell.
	fDiag2 := FloatArray ofSize: nCell.
	normals := Vector3Array ofSize: nCell.
	textureUV := Vector2Array ofSize: nCell.
	oneOverSqrtTwo := 1.0/(2.0 sqrt).
	
	matWater := TMaterial new.
	matWater ambientColor: #(0.8 0.9 0.9 0.9).
	matWater diffuseColor: #(0.8 0.9 0.9 0.9).

	aspectFixed := true.
	countDown := 0.
	nSteps := 0.0.
	^self

]

{ #category : #events }
TWaves >> pointerDown: event [
	"the work is done in #pointerMove:"
	self pointerMove: event.

	
]

{ #category : #events }
TWaves >> pointerMove: event [
	" #pointerMove: determines which cell we have clicked inside of and after proper bounds checking, it adds a spring force to that cell and a few surrounding it. The #step routine then calculates the wave functions based upon this disturbance."
	| loc dx dy index |

	dx := self extent x/2.
	dy := self extent y/2.
	(loc := event selection point) ifNil:[^nil].
	loc := loc - location.

	dx := (0.5+(loc x/extent x) * size x) asInteger.
	dx = size x ifTrue:[dx := dx-1.].
	dy := (0.5+(loc y/extent y)* size y) asInteger.
	dy = size y ifTrue:[dy := dy -1].
	index := (dy*size x + dx).
	self impulse: index.
]

{ #category : #render }
TWaves >> renderAlpha: ogl [

	| tx ty ttx tty vx vy vvx vvvx vvy tcount bcount |

" This first renders the base texture, then it renders the environment map on the disturbed surface. If the surface has not been touched in 300 cycles, we can assume that it has calmed sufficiently so that we can just re-render the rectangle with the environment map on it instead of the entire grid."
(countDown ~= 0) ifTrue:[
	envTexture ifNotNil:[envTexture enable: ogl.].
	matWater enable: ogl.
	ogl glPushAttrib: GLTextureBit;
		glTexEnvf: GLTextureEnv with: GLTextureEnvMode with: GLDecal;
		glTexGeni: GLS with: GLTextureGenMode with: GLSphereMap;
		glTexGeni: GLT with: GLTextureGenMode with: GLSphereMap;
		glEnable: GLTextureGenS;
		glEnable: GLTextureGenT.
	tx := 1.0/(size x - 1).
	ty := -1.0/(size y - 1).
	vvvx := location x - (self extent x/2.0).
	vvy := location y - (self extent y/2.0).
	vx := self extent x/(size x -1)asFloat.
	vy := self extent y/(size y -1)asFloat.
	tty := 0.0.
	tcount := 1.
	bcount := tcount+size x.
	ogl glEnable: GLNormalize.
	size y -1 timesRepeat:[
		ogl glBegin: GLTriangleStrip.
		ttx := 0.0.
		vvx := vvvx.
		size x timesRepeat:[
			ogl glTexCoord2f: ttx with: tty+ty;
				glNormal3f: (fVert at: bcount) with: (fHorz at: bcount) with: 1.0;
				glVertex3f: vvx with: vvy + vy with: (surface at: bcount);

				glTexCoord2f: ttx with: tty;
				glNormal3f: (fVert at: tcount) with: (fHorz at: tcount) with: 1.0;
				glVertex3f: vvx with: vvy with: (surface at: tcount).

			ttx := ttx + tx.
			vvx := vvx + vx.
			tcount := tcount+1.
			bcount := bcount+1.
			].
		ogl glEnd.
		tty := tty + ty.
		vvy := vvy + vy.
		].
	ogl glDisable: GLNormalize.
	matWater disable: ogl.
	ogl glPopAttrib. 
	envTexture ifNotNil:[envTexture disable: ogl.].
]ifFalse:[super renderAlpha: ogl.].

]

{ #category : #stepping }
TWaves >> step [
	"Calculates the wave function for the surface if countDown is non-zero. It is a simple cellular based spring function. We assume that the restoring force is based only on the difference of the z-values. Given that every action has a corresponding reaction, we need only test for delta z in three directions - down, to the right, and diagonal down and to the right. The resulting difference is added to the current cell and subtracted from the adjacent cell."

	countDown = 0 ifTrue:[
		 "stop stepping"
		stepping := false.
		^self].

	countDown := countDown-1.
	fVert replaceFrom: (size x+1) to: (fVert size) with: surface startingAt: 1.
	fVert replaceFrom: 1 to: size x with: surface startingAt: 1.
	fVert -= surface.
	fHorz replaceFrom: 2 to: (fHorz size) with: surface startingAt: 1.
	1 to: size y do:[:i | | dy |
		dy := (i-1) * size x + 1.
		fHorz at: dy put: (surface at: dy).].

	fHorz -= surface.

	fDiag1 replaceFrom: (size x + 2) to: (fDiag1 size) with: surface startingAt:1.
	fDiag1 -= surface.
	fDiag2 replaceFrom: (size x -1) to: (fDiag2 size) with: surface startingAt: 1.
	fDiag2 -= surface.

	force replaceFrom: 1 to: force size with: fVert.
	fVert replaceFrom: 1 to: (fVert size - size x) with: fVert startingAt:(size x + 1).
	force -=fVert.

	force +=fHorz.
	fHorz replaceFrom: 1 to: (fHorz size - 1) with: fHorz startingAt: 2.
	force -=fHorz.

	fDiag1 *= oneOverSqrtTwo.
	force += fDiag1.
	fDiag1 replaceFrom: 1 to: (fDiag1 size - (size x +2)) with: fDiag1 startingAt: (size x + 2).
	force -= fDiag1.

	fDiag2 *= oneOverSqrtTwo.
	force += fDiag2.
	fDiag2 replaceFrom: 1 to: (fDiag2 size - (size x -1)) with: fDiag2 startingAt: (size x - 1).
	force -= fDiag2.

	force *= 0.02.
	velocity += force.
	surface += velocity.
	surface *= 0.97.

	(self future: 40) step
]

{ #category : #accessing }
TWaves >> texture: txtr [
	super texture: txtr.
	aspect := txtr aspect.
]
