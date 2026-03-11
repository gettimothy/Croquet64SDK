"
TBox has a number of uses. It is an axis aligned bounding box (AABB) defined by two 3D corners. It is used by the TBoundSphere to help define the boundSphere tree. It is used by the TParticle as a parameter bounds for it's instance variables. It is also used by the TQuadTree for it's hierarchical representations.

DAS
"
Class {
	#name : #TBox,
	#superclass : #Object,
	#instVars : [
		'minCorner',
		'maxCorner'
	],
	#classVars : [
		'Epsilon'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'class initialization' }
TBox class >> initialize [
	"TBox initialize"

	"Bullet-proof initialization against missing Float>>epsilon"
	Epsilon := [Float epsilon] on: Error do:[:ex | ex return: 0.000000000001].
]

{ #category : #'instance creation' }
TBox class >> min: mn max: mx [

	^ self new min:mn max: mx.
]

{ #category : #'instance creation' }
TBox class >> new [
	^self basicNew initialize
]

{ #category : #'instance creation' }
TBox class >> origin: origin corner: corner [

	^ self new min: origin max: corner.
]

{ #category : #math }
TBox >> * aNumber [

	
	^ TBox min: (minCorner * aNumber) max: (maxCorner * aNumber).

]

{ #category : #math }
TBox >> addBox: aBox [

	^ TBox min: minCorner + aBox min max: maxCorner + aBox max.
]

{ #category : #accessing }
TBox >> atRandom: segments [

	| dm |
	dm := (maxCorner - minCorner)/segments.
	^ Vector3 x:(dm x * (segments atRandom) + minCorner x) 
				y:(dm y * (segments atRandom) + minCorner y)
				z:(dm z * (segments atRandom) + minCorner z).

]

{ #category : #comparing }
TBox >> axisTestXv1: v1 v2: v2 a: a b: b fa: fa fb: fb [

	| p0 p1 min max rad |

	p0 := (a * v1 y) - (b * v1 z).
	p1 := (a * v2 y) - (b * v2 z).
	p0 < p1 ifTrue:[min := p0. max := p1.] ifFalse:[min := p1. max := p0.].
	rad := ((fa * self extentY) + (fb * self extentZ))/2.0.
	(min > rad or:[max < (rad negated)]) ifTrue:[^ false.].
	^ true.
]

{ #category : #comparing }
TBox >> axisTestYv1: v1 v2: v2 a: a b: b fa: fa fb: fb [

	| p0 p1 min max rad |

	p0 := (b * v1 z) - (a * v1 x).
	p1 := (b * v2 z) - (a * v2 x).
	p0 < p1 ifTrue:[min := p0. max := p1.] ifFalse:[min := p1. max := p0.].
	rad := ((fa * self extentX) + (fb * self extentZ))/2.0.
	(min > rad or:[max < (rad negated)]) ifTrue:[^ false.].
	^ true.
]

{ #category : #comparing }
TBox >> axisTestZv1: v1 v2: v2 a: a b: b fa: fa fb: fb [

	| p0 p1 min max rad |

	p0 := (a * v1 x) - (b * v1 y).
	p1 := (a * v2 x) - (b * v2 y).
	p0 < p1 ifTrue:[min := p0. max := p1.] ifFalse:[min := p1. max := p0.].
	rad := ((fa * self extentX) + (fb * self extentY))/2.0.
	(min > rad or:[max < (rad negated)]) ifTrue:[^ false.].
	^ true.
]

{ #category : #accessing }
TBox >> center [

	^ (minCorner + maxCorner)/2.0.
]

{ #category : #accessing }
TBox >> centerX [

	^ (minCorner x + maxCorner x)/2.0.
]

{ #category : #accessing }
TBox >> centerY [

	^ (minCorner y + maxCorner y)/2.0.
]

{ #category : #accessing }
TBox >> centerZ [

	^ (minCorner z + maxCorner z)/2.0.
]

{ #category : #private }
TBox >> clipPoly: clipPoly plane: pl d: d [

	| poly v1 d1 d2 plane |

"negative d1, d2 means the vector is 'outside' the plane"

	poly := OrderedCollection new.
	plane := pl asFloatArray.
	v1 := clipPoly last.
	d1 := (plane dot: v1) + d.
	clipPoly do:[ :v2 | 
		d2 := (plane dot:v2)+d.
		d2>= 0 ifTrue:[           
			d1>=0 ifTrue:[poly add: v2] "**** d1<=0 - d2<=0"
			ifFalse:[poly add:(self splitv1:v1 v2:v2 d1:d1 negated d2:d2).
					poly add:v2.] "****d1>=0 - d2>=0"
		]ifFalse:[
			d1>=0 ifTrue:[ poly add:(self splitv1: v1 v2: v2 d1:d1 d2:d2 negated).]. "****d1<0 - d2>=0"
		].
		v1 := v2.
		d1 := d2.
	].
	^ poly.
]

{ #category : #comparing }
TBox >> confinePoint: aVector3 [

	"If the point is in the box, return it.
	 Otherwise, return a new near the point, but within the box."

	(self pointInBox: aVector3) ifTrue: [
		^ aVector3
	].

	^ Vector3	x: (aVector3 x min: maxCorner x max: minCorner x)
				y: (aVector3 y min: maxCorner y max: minCorner y)
				z: (aVector3 z min: maxCorner z max: minCorner z).
	
]

{ #category : #accessing }
TBox >> corner [
	^maxCorner
]

{ #category : #accessing }
TBox >> cornerVertices [
	"Answer all the vertices defining the corners of this block"
	| out |
	out := (WriteStream on: (Array new: 8)).
	self cornerVerticesDo:[:vtx| out nextPut: vtx].
	^out contents
]

{ #category : #accessing }
TBox >> cornerVerticesDo: aBlock [
	"Evaluate aBlock with all the vertices defining the corners of this block"
	| min max |
	min := minCorner.
	max := maxCorner.
	aBlock value: min x @ min y @ min z.
	aBlock value: min x @ min y @ max z.
	aBlock value: min x @ max y @ min z.
	aBlock value: min x @ max y @ max z.
	aBlock value: max x @ min y @ min z.
	aBlock value: max x @ min y @ max z.
	aBlock value: max x @ max y @ min z.
	aBlock value: max x @ max y @ max z.

]

{ #category : #accessing }
TBox >> diagonal [

	^ (maxCorner - minCorner)length.
]

{ #category : #accessing }
TBox >> extent [

	^ maxCorner - minCorner.
]

{ #category : #accessing }
TBox >> extentMax [


	^ (maxCorner - minCorner) max.

]

{ #category : #accessing }
TBox >> extentMin [

	^ (maxCorner - minCorner) min.


]

{ #category : #accessing }
TBox >> extentX [

	^ maxCorner x - minCorner x.
]

{ #category : #accessing }
TBox >> extentY [

	^ maxCorner y - minCorner y.
]

{ #category : #accessing }
TBox >> extentZ [

	^ maxCorner z - minCorner z.
]

{ #category : #accessing }
TBox >> growVertex: v [

	minCorner := minCorner min: v.
	maxCorner := maxCorner max: v.
]

{ #category : #initialize }
TBox >> initialize [
	| iP iN |

" Defines an infinitely empty box - min is positive infinity, max is negative infinity. We then add vertices to the box via the #growVertex: method to 'grow' it."

	iP := Float infinity.
	iN := Float infinity negated.
	minCorner := Vector3 x: iP y: iP z: iP.
	maxCorner := Vector3 x: iN y: iN z: iN.

]

{ #category : #comparing }
TBox >> intersectBox: bx [
	| mn mx |
	mn := bx min max: self min.
	mx := bx max min: self max.
	^ TBox min: mn max: mx.
]

{ #category : #comparing }
TBox >> intersectT1: t1 T2: t2 T3: t3 [

	| v1 v2 v3 e1 e2 e3 a1 a2 a3 center tNormal d vmin vmax minCornerVal maxCornerVal t1val t2val t3val extent |
self error:'This code appears to be broken. Use #intersectV1:V2:V3 instead.'.
" This method is based upon:
	Fast 3D Triangle-Box Overlap Testing 
	Tomas Akenine-Moller
	March 2001, updated June 2001.

The order of this code is somewhat different from that presented in the example C source provided with the paper.

Though this is considered to be the fastest test in the graphics literature, I think that there is a better approach by attempting to construct a seperating plane between the two objects. Since I am not currently using it for real-time work, I won't worry about it."

" First, the naive test - is the triangle all on one side of a half-plane?"
	minCornerVal := minCorner x.
	t1val := t1 x. 
	t2val := t2 x. 
	t3val := t3 x. 
	(t1val < minCornerVal and:[ t2val < minCornerVal and:[ t3val < minCornerVal]]) 
		ifTrue:[ ^ false. ].
	maxCornerVal := maxCorner x.
	(t1val > maxCornerVal and:[. t2val > maxCornerVal and:[ t3val > maxCornerVal]]) 
		ifTrue:[ ^ false. ].
	minCornerVal := minCorner y.
	t1val := t1 y. 
	t2val := t2 y. 
	t3val := t3 y. 
	(t1val < minCornerVal and:[ t2val < minCornerVal and:[ t3val < minCornerVal]]) 
		ifTrue:[^ false. ].
	maxCornerVal := maxCorner y.
	(t1val > maxCornerVal and:[ t2val > maxCornerVal and:[ t3val > maxCornerVal]]) 
		ifTrue:[ ^ false. ].
	minCornerVal := minCorner z.
	t1val := t1 z. 
	t2val := t2 z. 
	t3val := t3 z. 
	(t1val < minCornerVal and:[ t2val < minCornerVal and:[ t3val < minCornerVal]]) 
		ifTrue:[ ^ false. ].
	maxCornerVal := maxCorner z.
	(t1val > maxCornerVal and:[ t2val > maxCornerVal and:[ t3val > maxCornerVal]]) 
		ifTrue:[ ^ false. ].
" Second, the cross product (edge from tri, (x y z) direction. "
	center := self center.
	v1 := t1 - center.
	v2 := t2 - center.
	v3 := t3 - center.

	e1 := t2 - t1.
	a1 := e1 abs.
	(self axisTestXv1:v1 v2:v3 a: e1 z  b: e1 y fa: a1 z fb: a1 y) ifFalse:[^ false.].
	(self axisTestYv1:v1 v2:v3 a: e1 z b: e1 x fa: a1 z fb: a1 x) ifFalse:[^ false.].
	(self axisTestZv1:v2 v2:v3 a: e1 y b: e1 x fa: a1 y fb: a1 x) ifFalse:[^ false.].

	e2 := t3 - t2.
	a2 := e2 abs.
	(self axisTestXv1:v1 v2:v3 a: e2 z  b: e2 y fa: a2 z fb: a2 y) ifFalse:[^ false.].
	(self axisTestYv1:v1 v2:v3 a: e2 z b: e2 x fa: a2 z fb: a2 x) ifFalse:[^ false.].
	(self axisTestZv1: v1 v2:v2 a:e2 y b: e2 x fa: a2 y fb: a2 x) ifFalse:[^ false.].

	e3 := t1 - t3.
	a3 := e3 abs.
	(self axisTestXv1:v1 v2:v2 a: e3 z  b: e3 y fa: a3 z fb: a3 y) ifFalse:[^ false.].
	(self axisTestYv1:v1 v2:v2 a: e3 z b: e3 x fa: a3 z fb: a3 x) ifFalse:[^ false.].
	(self axisTestZv1:v2 v2:v3 a: e3 y b: e3 x fa: a3 y fb: a3 x) ifFalse:[^ false.].

" Third, test if the box intersects the plane of the triangle."

	tNormal := e1 cross: e2.
	d := (tNormal dot: v1)negated.
	vmin := Vector3 new.	
	vmax := Vector3 new.
	
	extent := self extentX.
	tNormal x>0.0 ifTrue:[
		vmin x: extent negated.
		vmax x: extent.] 
		ifFalse:[
		vmin x: extent.
		vmax x: extent negated.].
	extent := self extentY.
	tNormal y>0.0 ifTrue:[
		vmin y: extent negated.
		vmax y: extent.] 
		ifFalse:[
		vmin y: extent.
		vmax y: extent negated.].
	extent := self extentZ.
	tNormal z>0.0 ifTrue:[
		vmin z: extent negated.
		vmax z: extent.] 
		ifFalse:[
		vmin z: extent.
		vmax z: extent negated.].
	(tNormal dot: vmin)+d >0.0 ifTrue:[^ false. ].
	(tNormal dot: vmax)+d >= 0.0 ifTrue:[^ true.].
	^ true.
	
]

{ #category : #comparing }
TBox >> intersectV1: v1 V2: v2 V3: v3 [

	| poly |
	(self less: minCorner x t1: v1 x t2: v2 x t3: v3 x) ifTrue:[^ false].
	(self more: maxCorner x t1: v1 x t2: v2 x t3: v3 x) ifTrue:[^ false].
	(self less: minCorner y t1: v1 y t2: v2 y t3: v3 y) ifTrue:[^ false].
	(self more: maxCorner y t1: v1 y t2: v2 y t3: v3 y) ifTrue:[^ false].
	(self less: minCorner z t1: v1 z t2: v2 z t3: v3 z) ifTrue:[^ false].
	(self more: maxCorner z t1: v1 z t2: v2 z t3: v3 z) ifTrue:[^ false].
	poly := Array with:v1 with:v2 with: v3.

	((poly := self clipPoly: poly plane: #(1 0 0) d: minCorner x negated) size < 3)ifTrue:[^false.].
	((poly := self clipPoly: poly plane: #(-1 0 0) d: maxCorner x) size < 3)ifTrue:[^false.].
	((poly := self clipPoly: poly plane: #(0 1 0) d: minCorner y negated) size < 3)ifTrue:[^false.].
	((poly := self clipPoly: poly plane: #(0 -1 0) d: maxCorner y) size < 3)ifTrue:[^false.].
	((poly := self clipPoly: poly plane: #(0 0 1) d: minCorner z negated) size < 3)ifTrue:[^false.].
	((poly := self clipPoly: poly plane: #(0 0 -1) d: maxCorner z) size < 3)ifTrue:[^false.].

	^ true.
]

{ #category : #private }
TBox >> less: val t1: t1 t2: t2 t3:t3 [

	^(t1<val and:[t2<val and:[t3<val]])

]

{ #category : #accessing }
TBox >> max [

	^ maxCorner.
]

{ #category : #accessing }
TBox >> max: mx [

	maxCorner := mx.
]

{ #category : #accessing }
TBox >> merge: aBox [
	"Answer a Box that contains both the receiver and aBox."

	^TBox 
		origin: (self origin min: aBox origin)
		corner: (self corner max: aBox corner)
]

{ #category : #accessing }
TBox >> min [

	^ minCorner.
]

{ #category : #accessing }
TBox >> min: mn [

	minCorner := mn.
]

{ #category : #initialize }
TBox >> min: mn max: mx [

	minCorner := mn.
	maxCorner := mx.
]

{ #category : #private }
TBox >> more: val t1: t1 t2: t2 t3:t3 [

	^(t1>val and:[t2>val and:[t3>val]])
]

{ #category : #accessing }
TBox >> origin [
	^minCorner
]

{ #category : #comparing }
TBox >> pointInBox: v [

	v x < minCorner x ifTrue:[^ false.].
	v x > maxCorner x ifTrue:[^ false.].
	v y < minCorner y ifTrue:[^ false.].
	v y > maxCorner y ifTrue:[^ false.].
	v z < minCorner z ifTrue:[^ false.].
	v z > maxCorner z ifTrue:[^ false. ].
	^ true.
]

{ #category : #comparing }
TBox >> pointOverBox: v [

	v x < minCorner x ifTrue:[^ false.].
	v x > maxCorner x ifTrue:[^ false.].
"	v y < minCorner y ifTrue:[^ false.].
	v y > maxCorner y ifTrue:[^ false.]."
	v z < minCorner z ifTrue:[^ false.].
	v z > maxCorner z ifTrue:[^ false. ].
	^ true.
]

{ #category : #accessing }
TBox >> radius [

	^ self diagonal/2.0.
]

{ #category : #accessing }
TBox >> scale: scale [

	minCorner := minCorner * scale.
	maxCorner := maxCorner * scale.
]

{ #category : #accessing }
TBox >> splitXMax [

	| corner |
	corner := self min copy.
	corner x: self centerX - Epsilon.
	^ TBox min: corner max: self max copy.
]

{ #category : #accessing }
TBox >> splitXMin [

	| corner |
	corner := self max copy.
	corner x: self centerX + Epsilon.
	^ TBox min: self min copy max: corner.
]

{ #category : #accessing }
TBox >> splitYMax [

	| corner |
	corner := self min copy.
	corner y: self centerY - Epsilon.
	^ TBox min: corner max: self max copy.
]

{ #category : #accessing }
TBox >> splitYMin [

	| corner |
	corner := self max copy.
	corner y: self centerY + Epsilon.
	^ TBox min: self min copy max: corner.
]

{ #category : #accessing }
TBox >> splitZMax [

	| corner |
	corner := self min copy.
	corner z: self centerZ - Epsilon.
	^ TBox min: corner max: self max copy.
]

{ #category : #accessing }
TBox >> splitZMin [

	| corner |
	corner := self max copy.
	corner z: self centerZ + Epsilon.
	^ TBox min: self min copy max: corner.
]

{ #category : #private }
TBox >> splitv1:v1 v2:v2 d1:d1 d2:d2 [

	| vx dx |
	vx:= v2-v1.
	dx := d1+d2.
	^ v1+(vx*d1/dx)
]

{ #category : #accessing }
TBox >> transformedBy: aTransform [
	"Answer a box transformed by the given transformation"
	| aVertex min max |
	min := max := nil.
	self cornerVerticesDo:[:vtx| 
		aVertex := aTransform localPointToGlobal: vtx.
		min ifNil:[
			min := max := aVertex.
		] ifNotNil:[
			min := min min: aVertex.
			max := max max: aVertex.
		].
	].
	^TBox origin: min corner: max
]

{ #category : #accessing }
TBox >> translatedBy: delta [
	"Answer a box transformed by the given transformation"
	^TBox origin: minCorner + delta corner: maxCorner + delta
]

{ #category : #comparing }
TBox >> unionBox: bx [
	| mn mx |
	mn := bx min min: self min.
	mx := bx max max: self max.
	^ TBox min: mn max: mx.
]

{ #category : #comparing }
TBox >> unionSphere: position radius: radius [
	| mn mx |
	mn := (position - radius) min: self min.
	mx := (position + radius) max: self max.
	^ TBox min: mn max: mx.
]
