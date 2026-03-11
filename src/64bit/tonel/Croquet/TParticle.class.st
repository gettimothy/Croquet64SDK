"
TParticle

This is a very simple particle system.

size - the length or the particle array, determines max number of particles.
pPosition - B3DVector3Array of particle positions
pVelocity - B3DVector3Array of particle velocities
pAcceleration - B3DVector3Array of particle accelerations
pLifetime - number of seconds (floating point) of life that each particle has left
positionRange - the TBox within which new particles get created (see TBox >> #atRandom:)
velocityRange - the 3D velocity range within which the new particles start life.
accelerationRange - the 3D acceleration range applied to each particle on creation.
lifetimeRange - the lifespan range of each particle.
lastTime - for #the stepAt: method, used to determine time between this and the last cycle.
material - what color are the particles.

To use the particle system you do the following:

	ps _ TParticle initialize: ogl size: 1000
	ps setPositionRangeMin:(-0.1@-0.1@-0.1) max: (0.1@0.1@0.1).
	ps setVelocityRangeMin:(-1.2@6.4@-1.2) max:(1.2@9.6@1.2).
	ps setAccelerationRangeMin:(0@-10@0) max:(0@-8@0).
	ps setLifetimeRange: (1500 to: 2000).

These values are called inside of the initialize method, but this is how you would set your one.

If you want the particle system to move, call  self startStepping.

DAS
"
Class {
	#name : #TParticle,
	#superclass : #TFrame,
	#instVars : [
		'size',
		'pPosition',
		'pVelocity',
		'pAcceleration',
		'pLifetime',
		'pColor',
		'pDeltaColor',
		'positionRange',
		'velocityRange',
		'accelerationRange',
		'lifetimeRange',
		'maxTime',
		'lastStepTime',
		'material',
		'boundsChanged',
		'boundSphere',
		'boundBox',
		'deltaTime',
		'billBoard',
		'startColor',
		'endColor',
		'tar',
		'tvr',
		'lengthArray',
		'lastGlobalPosition',
		'attrArray',
		'tpr',
		'pLastPosition',
		'globalVelocity',
		'attractors',
		'doStep'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'instance creation' }
TParticle class >> initializeWithSize: sz [
	^ self new initializeWithSize: sz
]

{ #category : #accessing }
TParticle >> addAttractor: attr [

	attractors add: attr.	
	attrArray ifNil:[
		attrArray := Vector3Array new: size.
		lengthArray := FloatArray new: size.
		].

]

{ #category : #accessing }
TParticle >> billBoard: bool [

	billBoard := bool.
]

{ #category : #initialize }
TParticle >> boundSphere [
	| vbox bb |
	boundsChanged ifTrue:[
		boundBox := positionRange copy.
		vbox := velocityRange copy.
		lifetimeRange max timesRepeat:[
			bb := boundBox addBox: (vbox * 0.001).
			boundBox := boundBox unionBox: bb.
			vbox := vbox addBox: (accelerationRange * 0.001).
			].
		boundSphere := TBoundSphere localPosition: boundBox center radius: (boundBox diagonal/2.0).
		boundSphere frame: self.
		boundsChanged := false.
		].
	^ boundSphere.
]

{ #category : #initialize }
TParticle >> boundsChanged [

	boundsChanged := true.
]

{ #category : #render }
TParticle >> determinePosition [
	| msecs tt |
	msecs := (tt := self now asFloat) - (lastStepTime asFloat).
	msecs = 0 ifTrue: [^self].
	deltaTime := msecs.
	lastStepTime := tt.
	lastGlobalPosition ifNotNil:[
		globalVelocity := (self globalPosition - lastGlobalPosition)/msecs * 1000.0.
		].
	lastGlobalPosition := self globalPosition.

]

{ #category : #stepping }
TParticle >> doAttractors: secs [

	| loc v n |

	attractors do:[:attr |  
		attr hard ifTrue:[
			loc:=attr globalPosition.
			1 to: size do:[:index | attrArray at: index put: loc.].
			attrArray -= pLastPosition.
			attrArray squaredLengthInto: lengthArray.
			attrArray divideByArray: (lengthArray sqrted).
			1 to: size do:[:index | 
				(lengthArray at: index)<attr radiusSquared ifTrue:[ 
					v := pVelocity at: index.			
					n := attrArray at: index.
					pVelocity at:index put: v-(2*n*(v dot: n)).
					attrArray at: index put: (0.0@0.0@0.0). "This sets force inside sphere to 0"
				].
			].
			attrArray divideByArray: lengthArray.
			attrArray *= (attr mass*secs).
			pVelocity += attrArray.
		]ifFalse:[
			loc:=attr globalPosition.
			1 to: size do:[:index | attrArray at: index put: loc.].
			attrArray -= pLastPosition.
			attrArray squaredLengthInto: lengthArray.
			attrArray divideByArray: (lengthArray sqrted).
			1 to: size do:[:index | 
				(lengthArray at: index)<attr radiusSquared ifTrue:[ 
				((lengthArray at: index))<(attr radiusSquared) ifTrue:[pLifetime at: index put:-1.]
				ifFalse:[
					v := pVelocity at: index.			
					n := attrArray at: index.
					pLastPosition at:index put: loc-(n*attr radius).
					attrArray at: index put: (0.0@0.0@0.0). 
				].
				].
			].
			attrArray divideByArray: lengthArray.
			attrArray *= (attr mass*secs).
			pVelocity += attrArray.
		].
	].

]

{ #category : #render }
TParticle >> doRenderColor: ogl [
	
	| secs transfer go |

	doStep ifFalse:[^ self].

	material enable: ogl.

	ogl glPointSize: 2.0. 
	ogl glPushMatrix.
	ogl glMultMatrixf: self globalTransform orthoNormInverse transposed.
	pLifetime -= deltaTime.
	secs := deltaTime/1000.0.
	secs := secs min: 0.1.
	attractors size > 0 ifTrue:[self doAttractors: secs].
	pPosition replaceFrom: 1 to: pPosition size with: pLastPosition startingAt: 1.
	pPosition += (pVelocity * secs).
	pVelocity += (pAcceleration * secs).
	go := self globalOrientation.
	tpr := go localBoxToGlobal: positionRange.
	tvr := go localBoxToGlobal: velocityRange.
	tar := go localBoxToGlobal: accelerationRange.
	pColor -= pDeltaColor*deltaTime.
	ogl glLineWidth: 2.0.
	ogl glBegin: GLLines.
	1 to: size do:[:index |
		ogl	glColor3fv: (pColor at: index);
			glVertex3fv: (pPosition at: index);
			glVertex3fv:(pLastPosition at: index).
		].
	ogl glEnd.
"Transcript show: (self globalOrientation orthoNormInverse localPointToGlobal:globalVelocity); cr.
"	ogl glLineWidth: 2.0.
	material disable: ogl.
	transfer := pPosition.
	pPosition := pLastPosition.
	pLastPosition := transfer.
	ogl glPopMatrix.

]

{ #category : #render }
TParticle >> doRenderMonochrome: ogl [
	
	doStep ifFalse:[^ self].

	material enable: ogl.

"	ogl glPointSize: 2.0. "
"	ogl	glBegin: GLPoints."
	ogl glPushMatrix.
	ogl glMultMatrixf: self globalTransform orthoNormInverse transposed.
"	ogl glLineWidth: 2.0."
	material enable: ogl.
	ogl glColor3fv: material ambientColor.
ogl glBegin: GLLines.
	1 to: size do:[:index |
		ogl	
			glVertex3fv: (pPosition at: index);
			glVertex3fv:(pLastPosition at: index).
		].
ogl glEnd.
	material disable: ogl.
	ogl glPopMatrix.

]

{ #category : #accessing }
TParticle >> doStep [

	^ doStep.
]

{ #category : #accessing }
TParticle >> endColor [

	^ endColor.
]

{ #category : #accessing }
TParticle >> endColor: col [

"This requires either a Vector4 or a Color4 "
	endColor := col asVectorColor.
	self updateVars.
]

{ #category : #render }
TParticle >> hasAlpha [

	^ true.
]

{ #category : #accessing }
TParticle >> hasAttractor: attr [

	attractors do:[:a | a = attr ifTrue:[^ true]].	
	^ false.
]

{ #category : #initialize }
TParticle >> initialize [

	super initialize.
	doStep := false.
]

{ #category : #initialize }
TParticle >> initializeWithSize: sz [

	size := sz.
	pPosition := Vector3Array new: sz.
	pLastPosition := Vector3Array new: sz.
	pVelocity := Vector3Array new: sz.
	pAcceleration := Vector3Array new: sz.
	pLifetime := FloatArray new: sz.
	pColor := nil.
	pDeltaColor := nil.
	startColor := VectorColor r:1.0  g:1.0 b:1.0 a:0.9.
	endColor := nil. "default is to not change the color of particles over their lifetimes."
	material := TMaterial new.
	material ambientColor: startColor.
	material diffuseColor: startColor.
	material fullBright: true.

	self setPositionRangeMin:(-0.1@-0.1@-0.1) max: (0.1@0.1@0.1).
	self setVelocityRangeMin:(-1.2@6.4@-1.2) max:(1.2@9.6@1.2).
	self setAccelerationRangeMin:(0@-10@0) max:(0@-8@0).
	self setLifetimeRange: (1000 to: 1500).
	maxTime := lifetimeRange max.

	deltaTime := 0.
	billBoard := true.
	self updateVars.
	self boundsChanged.
	globalVelocity := 0@0@0.
	lastStepTime := 0.0.
	lastGlobalPosition := nil.
	attractors := OrderedCollection new.
	^self

]

{ #category : #accessing }
TParticle >> material [

	^ material.
]

{ #category : #accessing }
TParticle >> material: mat [

	material := mat.
]

{ #category : #render }
TParticle >> regenerate: index [

	| lt |
	lt := lifetimeRange atRandom asFloat.
	pLifetime at: index put: lt.
	pPosition at: index put: (tpr atRandom: 1000)+self globalPosition.
	pLastPosition at: index put: (pPosition at: index).
	pVelocity at: index put: (tvr atRandom: 1000)+globalVelocity.
	pAcceleration at: index put: (tar atRandom: 1000).
	pColor ifNotNil:[
		pColor at: index put: startColor.
		pDeltaColor at: index put: (startColor - endColor)/lt.
		].

"
	a := Float pi*(500-(1000 atRandom))/500.0.

	x := a cos.
	z := a sin.

	a := Float pi*(500-(1000 atRandom))/1000.0.
	x2 := a cos.
	gp := (attractors at: 1) globalPosition.
	r:=1.0+(attractors at:1)radius.
	x:= x*x2*r.
	y := a sin*r.
	z:= z*x2*r.
	pPosition at: index put:gp+(x@y@z).
"
	
]

{ #category : #accessing }
TParticle >> removeAttractor: attr [

	attractors remove: attr.	

]

{ #category : #render }
TParticle >> render: space [


	self hasAlpha ifFalse:[
		pColor
			ifNil:[self doRenderMonochrome: space]
			ifNotNil:[self doRenderColor: space]
		].
	

]

{ #category : #render }
TParticle >> renderAlpha: ogl [


	self determinePosition.	
	self doRenderMonochrome: ogl
	
]

{ #category : #accessing }
TParticle >> setAccelerationRangeMin: min max: max [

	accelerationRange := TBox min: min max: max.
]

{ #category : #accessing }
TParticle >> setLifetimeFrom: from to: to [

	lifetimeRange := from to: to.
	1 to: size do:[:index | pLifetime at: index put: (lifetimeRange max atRandom).].
	self updateVars.

]

{ #category : #accessing }
TParticle >> setLifetimeRange: range [

	lifetimeRange := range.
	1 to: size do:[:index | pLifetime at: index put: (lifetimeRange max atRandom).].
	self updateVars.

]

{ #category : #accessing }
TParticle >> setPositionRangeMin: min max: max [

	positionRange := TBox min: min max: max.
]

{ #category : #accessing }
TParticle >> setVelocityRangeMin: min max: max [

	velocityRange := TBox min: min max: max.
]

{ #category : #stepping }
TParticle >> start [

	doStep ifFalse:[
		doStep := true.
		self step.
	].
]

{ #category : #accessing }
TParticle >> startColor [

	^ startColor.
]

{ #category : #accessing }
TParticle >> startColor: col [

"This requires either a Vector4 or a Color4 "
	startColor := col asVectorColor.
	self updateVars.
]

{ #category : #stepping }
TParticle >> step [
	| secs go transfer |

	doStep ifTrue:[
		self determinePosition.
		deltaTime := 60.0.
		lastGlobalPosition ifNotNil:[
			globalVelocity := (self globalPosition - lastGlobalPosition)/deltaTime*1000.0.
			].
		lastGlobalPosition := self globalPosition.

		pLifetime -= deltaTime.
		secs := deltaTime/1000.0.
		secs := secs min: 0.1.
		attractors size > 0 ifTrue:[self doAttractors: secs].
		pPosition replaceFrom: 1 to: pPosition size with: pLastPosition startingAt: 1.
		pPosition += (pVelocity * secs).
		pVelocity += (pAcceleration * secs).
		pColor ifNotNil:[	pColor -= (pDeltaColor*deltaTime).].
		go := self globalOrientation.
		tpr := go localBoxToGlobal: positionRange.
		tvr := go localBoxToGlobal: velocityRange.
		tar := go localBoxToGlobal: accelerationRange.

		1 to: size do:[:index |
			(pLifetime at: index) < 0.0 ifTrue:[self regenerate: index.].
			].
		transfer := pPosition.
		pPosition := pLastPosition.
		pLastPosition := transfer.
		(self future: self stepTime) step.
	].
	

]

{ #category : #stepping }
TParticle >> stop [

	doStep := false.

]

{ #category : #accessing }
TParticle >> updateVars [

	| |
	maxTime := lifetimeRange max.
	endColor ifNotNil:[
		pColor ifNil:[ pColor := VectorColor4Array new: size.
					pDeltaColor := VectorColor4Array new: size.
				].
		].
	material ambientColor: startColor.
	material diffuseColor: startColor.

]
