"
TRay specifies a position and orientation, usually inherited from it's parent TFrame. Though you can modify this. It is used to determine the closest object in a particular direction and the distance to that object. 

This is a factored TPointer change set. The new TRay class is concerned only with picking an object, while the new TPointer class is a subclass of TRay, but includes the events model. This means that the TCamera uses a TRay for the downPointer, and it also makes it easier to use a TRay for arbitrary objects looking for the floor. I also completely rewrote the actual matrix math. Essentially, a TRay is a TFrame with the ability to pick. Now it actually uses the local and global orientation matrices to perform the test. 

TRay tests are fairly expensive, so be careful with them. Also, I don't think you want to use a translation with them. I think more work needs to be done to make this robust.

The way a TRay works is you simply place it as a child frame, and it will automatically get called at the next render loop. You can use it directly by calling the following methods:

#pointerPick: or 
#pointerPickFloor: 

with a TBoundSphere as the argument (which in turn points to a TFrame) as the argument. If the return is true, then the TRay intersected the object.

You can also call one of the #frame:xxxx:xxxx: messages if you know the type of object you are attempting to select. If you wish to check a number of objects and keep only the closest, call the message #testDistance:false. Make sure you call #testDistance: true when you are done.

The following variables are for internal use only:
	automatic - indicates whether a ray is tested automatically during rendering.
	framePointer - is the ray orientation relative to the object we are testing against.
	framePosition - is the ray location relative to the object we are testing against.
	sphereDistSquared - is the distance to the recently tested sphere. 
	currentFrame - this is the frame we are currently testing against.
	selection - the selected frame information. See TSelection for more information.
	doSelect - turns the selection of the TRay on/off. This is used by the TPointer to keep the pointer from selecting other objects between a mouseDown/mouseUp.
	testDistance - a boolean that allows us to ignore the current distance when testing for object intersection. It is used when the user needs to determine intersection and to a specific object.
	downRay - boolean indicates whether this is a floor test ray or not.
The following variables are for external use:
	minDistance - the minimum distance we care about.
	minDistanceSquared - the above squared for performance
	maxDistance - the furthest away we care
	maxDistanceSquared - the above squared for performance.
	frameScale - scaling value for testing picks with micro worlds.

DAS
"
Class {
	#name : #TRay,
	#superclass : #TFrame,
	#instVars : [
		'automatic',
		'framePointer',
		'framePosition',
		'sphereDistSquared',
		'currentFrame',
		'selection',
		'lastSelection',
		'doSelect',
		'testDistance',
		'downRay',
		'minDistance',
		'minDistanceSquared',
		'maxDistance',
		'maxDistanceSquared',
		'frameScale',
		'frameScaleSquared',
		'excludeFrame'
	],
	#classVars : [
		'TDownRay'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'class initialization' }
TRay class >> initialize [

	TDownRay := Matrix4x4 identity rotationAroundX: -90.

]

{ #category : #accessing }
TRay >> automatic [

	^ automatic.
]

{ #category : #accessing }
TRay >> copiedSelection [
	^selection copy.

]

{ #category : #accessing }
TRay >> currentFrame [

	^ currentFrame.
]

{ #category : #accessing }
TRay >> currentFrame: cf [

	| inv |
	inv := cf inverseGlobalTransform.
	self framePosition: (inv localPointToGlobal: self globalPosition).
	self framePointerTrans: cf globalOrientation.

]

{ #category : #accessing }
TRay >> doSelect [

	^ doSelect.
]

{ #category : #accessing }
TRay >> doSelect: bool [

"Turns the ray test on/off so that the ray test will be focused on a selected item. This is done when we have a mouseDown and want to track the selected object."
	doSelect := bool.
]

{ #category : #accessing }
TRay >> downRay [

	^ downRay.
]

{ #category : #accessing }
TRay >> downRay: bool [

	downRay := bool.
]

{ #category : #picking }
TRay >> frame: frame pickCylinderFrom: pnt1 radius: rad1 to: pnt2 radius: rad2 [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickCylinderFrom: pnt1 radius: rad1 to: pnt2 radius: rad2.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickCylinderFrom: pnt1 to: pnt2 radius: rad [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickRightCylinderFrom: pnt1 to: pnt2 radius: rad.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickFrontPlane: position normal: normal [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickFrontPlane: position normal: normal.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickPlane: position normal: normal [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickPlane: position normal: normal.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickQuad: norm q1: p1 q2: p2 q3: p3 q4: p4 [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickQuad: norm q1: p1 q2: p2 q3: p3 q4: p4.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickQuad: p1 q2: p2 q3: p3 q4: p4 [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickQuad: p1 q2: p2 q3: p3 q4: p4.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickRightCylinderFrom: pnt1 to: pnt2 radius: rad [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickRightCylinderFrom: pnt1 to: pnt2 radius: rad.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickSphere: loc radiusSquared: rs [

	| rval |
	
	self testDistance: false.
	self currentFrame: frame.
	rval := self pickSphere: loc radiusSquared: rs.
	self testDistance: true.
	^ rval


]

{ #category : #picking }
TRay >> frame: frame pickTriangle: p1 tri: p2 tri: p3 [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickTriangle: p1 tri: p2 tri: p3.
	self testDistance: true.
	^ rval.

]

{ #category : #picking }
TRay >> frame: frame pickTriangle: norm tri: p1 tri: p2 tri: p3 [
	| rval |
	self testDistance: false.
	self currentFrame: frame. 
	rval := self pickTriangle: norm tri: p1 tri: p2 tri: p3.
	self testDistance: true.
	^ rval.

]

{ #category : #accessing }
TRay >> framePointer [

	^ framePointer.
]

{ #category : #accessing }
TRay >> framePointer: fp [
	
	framePointer := fp.

]

{ #category : #accessing }
TRay >> framePointerTrans: trans [

	" convert from global to local target frame coordinates. "
	framePointer := self globalTransform transposed composeWith: trans.
]

{ #category : #accessing }
TRay >> framePosition [
	self framePointer.
	^ framePosition.

]

{ #category : #accessing }
TRay >> framePosition: fp [

	framePosition := fp.

]

{ #category : #accessing }
TRay >> frameScale: fs [

	frameScale := fs.
	frameScaleSquared := fs*fs.
]

{ #category : #picking }
TRay >> globalTransformUpdate [
	
	|trans|

	downRay ifTrue:[
		trans := self globalPosition.
		globalTransform := TDownRay shallowCopy.
		globalTransform translation: trans.
	].
]

{ #category : #initialize }
TRay >> initialize [
	super initialize.
	self resetTotal.
	self doSelect: true.
	self testDistance: true.
	self visible: false.
	self downRay: false.
	self setAutomatic: true.
	frameScale := 1.
	frameScaleSquared := 1.
	excludeFrame := nil.

	^self

]

{ #category : #testing }
TRay >> isRay [

	^ true.
]

{ #category : #accessing }
TRay >> lastSelection [
	^lastSelection
]

{ #category : #accessing }
TRay >> maxDistance [

	^ maxDistance.
]

{ #category : #accessing }
TRay >> maxDistance: md [

	maxDistance := md.
	maxDistanceSquared := md*md.
]

{ #category : #accessing }
TRay >> minDistance [

	^ minDistance.
]

{ #category : #accessing }
TRay >> minDistance: md [

	minDistance := md.
	minDistanceSquared := md*md.
]

{ #category : #initialize }
TRay >> newSelection [
	"Answer a new selection holder"
	^TSelection new
]

{ #category : #picking }
TRay >> pick: bnds [

	| position |

	bnds ifNil:[^ false ].
	bnds frame ifNotNil:[
		bnds frame isSolid ifTrue:[
			self downRay ifFalse:[ self pointerPick: bnds.] 
			ifTrue:[
				position := (bnds globalPosition - self globalPosition).
				position *= position.
				(position x + position z < bnds radiusSquared) ifTrue:[
					(self pickDownSphere: bnds) ifTrue:[
						(self pointerPickFloor: bnds frame) ifTrue:[ ^ true. ].
					].
				].
			].
		].
	].
	^ false.
]

{ #category : #picking }
TRay >> pickBoundSphere: bnds [ 
	| position dp d gpAt |

	gpAt := self globalTransform column3.
	position := bnds globalPosition - self globalPosition.
	dp := position - ((gpAt dot: position)*gpAt).
	d := dp dot: dp.
	d < bnds radiusSquared ifTrue:[
		self sphereDistSquared: d.
		^ true.].
	^ false.
]

{ #category : #picking }
TRay >> pickCircle: position normal: normal radius: r [

	| div sp d |
	div := normal dot: self framePointer row3. 
	div <= 0 ifTrue:[ ^ false ].
	d := ((self framePosition-position) dot: normal)/div.
	sp:= self framePosition -  (self framePointer row3 * d).
	(self testSelectedDistance: d)=0 ifFalse:[^false].
	(sp - position) length > r ifTrue:[^ false ].
	self selectedDistance: d.
	self selectedPoint: sp.
	self selectedNormal: normal.
	^ true.
]

{ #category : #picking }
TRay >> pickCylinderFrom: pnt1 radius: rad1 to: pnt2 radius: rad2 [

	| p1 p2 r1 r2 vn lv lx dx pv n nvn pd v ht cosCone cosPlane ip d1 d2 dd |

	"right cylinder"
	rad1 = rad2 ifTrue: [ ^ self pickRightCylinderFrom: pnt1 to: pnt2 radius: rad1.]
	ifFalse: [ "cone"
" Figure out where the vertex is.
	r1,r2 - top and bottom radii. r2 > r1
	p1,p2 - top and bottom center points.
	v - vertex of the cone
	ht - true height of the cone
	vn - vertex normal (up-down normal)
	n - normal plane vector
	nvn - vertex normal dot with plane normal
	ip - actual intersection point"

	rad2 < rad1 ifTrue:[
		r1 := rad2.
		r2 := rad1.
		p1 := pnt2 - self framePosition.	
		p2 := pnt1 - self framePosition.]
	ifFalse:[
		r1 := rad1.
		r2 := rad2.
		p1 := pnt1 - self framePosition.
		p2 := pnt2 - self framePosition.].

	rad1 = 0 ifTrue:[ 
		v := p1.
		ht := (p1- p2) length.
		vn := (p2 - p1) normalized.
		] 
	ifFalse:[
		vn := (p2 - p1) normalized.
		pd := (p1-p2)length.
		ht := (r2*pd)/(r2-r1).
		v := p2 - (vn * ht).
		].


" Calculate the plane that cuts the cone. This is from Graphics Gems V pg 227."
	n := self framePointer row3 cross: v.
	lv := n length.
	lv = 0 ifTrue:[^ false.] ifFalse:[ n := n/lv.].
" We hit the vertex point."
	(n dot: n)=0 ifTrue:[
		ip := v.]
	ifFalse:[
" Test the plane to see if it intersects the cone."
		cosCone := ht/(((ht*ht) + (r2*r2))sqrt).
		nvn := n dot: vn.
		cosPlane := (1- (nvn * nvn)) sqrt.
		cosCone > cosPlane ifTrue:[ ^ false. "no intersection."].

		lx := n dot: (p2-v). " distance of p2 from plane "
		dx := (lx*lx)/ht. " difference in height of closest point to p2"
		lv := (p2-v) - (n * lx). " actual location of closest point of p2 to plane "
		pv := v+ (lv * (ht/(ht-dx))). " location of this point on the plane defined by p2. "

		dx:=((r2*r2)-((pv-p2)squaredLength))sqrt. " distance from pv to r2 on circle at p2"
		pv := pv + (dx * ((n cross: vn) normalized)).

		pv:=(pv-v)normalized. "vector from v ON THE CYLINDER"

		d1 := self framePointer row3.
		d2 := pv.
		dd := d1 cross: d2.
		dx := dd dot: dd.
		dx = 0 ifTrue:[^false].
		dx := ( (v cross: d2) dot: dd )/dx.
		(self testSelectedDistance: dx abs)=0 ifFalse:[^ false].
		ip := self framePosition + (d1*dx).
		].

" Now that we (finally) have ip - the intersection of the pointer with the -infinite- cylinder, we need to test to see if it is between the top and bottom planes,"

	(((ip - self framePosition - p1) dot: vn) < 0.0 or:[((ip - self framePosition - p2) dot: vn) > 0.0]) ifTrue:[ 
		"the point is outside the bounds"
		^ false.].
	self selectedPoint: ip.
	self selectedDistance: dx abs.
	n:= (ip-self framePosition-v)normalized.
	pv := p2-v.
	self selectedNormal: (((pv dot:n)*n)-pv)normalized.
	^ true.
	].
	

	
	
]

{ #category : #picking }
TRay >> pickDownSphere: bnds [ 
	| position |

	position := bnds globalPosition - self globalPosition.
	^ (((position x *position x) + (position z*position z)) < bnds radiusSquared).

]

{ #category : #picking }
TRay >> pickFrame: framePtr tri: p1 tri: p2 tri: p3 [


" This method works by using the orthogonal picking matrix as orthogonal planes going through the origin at 'origin'. The points of the triangle are tested to the two planes orthoganal to the direction of picking. If they are on either side of both planes, then there is a very high probability that our picking ray interesects the triangle, and we do the actual calculation of the intersection point. Note the comments below. I use a vertical bar to indicate which side of the plane a point is on.  ***** p1 p2 | ***** means that p1 and p2 are on the same side, 
***** p1 | p2 ***** indicates that they are on opposite sides. p1 is always on the left side, because it is the first one I test. This really just means - same side as p1 - no meaning other than that. 

This can be optimized for tri-strips, tri-fans, and even full face based meshes. When I have the time... "

	| d1 d2 d3 pp1 pp2 dd1 dd2 xPlane yPlane  |
		
	xPlane := framePtr row1.
	d1 := xPlane dot: p1.
	d2 := xPlane dot: p2.
	d3 := xPlane dot: p3.
	dd1 := d1*d2.
	dd2 := d1*d3.

" test if all points are on the same side of the x plane."
	dd1 < 0 ifFalse:[ 				"***** p1 p2 |  *****"
		dd2 < 0  ifFalse:[  ^ false		"***** p1 p2 p3 | *****" ] 
				ifTrue:[ 			"***** p1 p2 | p3 *****"
						pp1 := p1 + ((p3-p1) * d1/(d1-d3)).
						pp2 := p2 + ((p3-p2) * d2/(d2-d3)).]]
		ifTrue:[ 				"***** p1 | p2 *****"
			dd2 < 0  ifTrue:[ 		"***** p1 | p2 p3 *****" 
						pp1 := p1 + ((p2-p1) * d1/(d1-d2)).
						pp2 := p1 + ((p3-p1) * d1/(d1-d3)).] 
					ifFalse:[ 		"***** p1 p3 | p2 *****"
						pp1 := p1 + ((p2-p1) * d1/(d1-d2)).
						pp2 := p3 + ((p2-p3) * d3/(d3-d2)).].].
" At this point, the triangle is intersected by the x plane and we know where. If both points are on the same side of the y plane, we are done. "
	yPlane := framePtr row2.

	d1 := yPlane dot: pp1.
	d2 := yPlane dot: pp2.
" test if both points are on the same side of the y plane."
	d1 * d2 < 0 ifFalse:[ 
	 ^ false ].
	pp1 := pp1 + ((pp2-pp1) *  d1/ (d1-d2)).
	d1 := pp1 squaredLength.
	(self testSelectedDistanceSquared: d1) ifTrue:
		[
			(self verifySelectedPoint: self framePosition-pp1) ifTrue:[
				self selectedDistanceSquared: d1.
				^ true.
			].
		].

	^ false.

	
	


	


	
]

{ #category : #picking }
TRay >> pickFrontPlane: position normal: normal [

	| div sp d |

	div := normal dot: self framePointer row3. 
	div <= 0 ifTrue:[ ^ false ].
	d := ((position-self framePosition) dot: normal)/div.
	sp:= self framePosition +  (self framePointer row3 * d).
	
	(self testSelectedDistance: d)=0 ifFalse:[^false].
	self selectedDistance: d.
	self selectedPoint: sp.
	self selectedNormal: normal.
	^ true.
]

{ #category : #picking }
TRay >> pickLocalBoundSphere: bnds [ 
	| lpAt position dp dd |

	lpAt := self framePointer row3.
	position := bnds localPosition - self framePosition.
" project center of sphere onto the ray"
	dp := position - (lpAt * (lpAt dot: position)).
	dd := dp dot: dp.

" distance of ray to center - if greater than radius, return false, otherwise, the ray intersects."
	^ (dd < bnds radiusSquared)


]

{ #category : #picking }
TRay >> pickLocalNorm: norm [ 

	^ (self framePointer row3 dot: norm) < 0.
]

{ #category : #picking }
TRay >> pickPlane: position normal: normal [

	| div sp d |

	div := normal dot: self framePointer row3. 
	div = 0 ifTrue:[ ^ false ].
	d := ((position-self framePosition) dot: normal)/div.
	sp:= self framePosition +  (self framePointer row3 * d).
	
	(self testSelectedDistance: d)=0 ifFalse:[^false].
	self selectedDistance: d.
	self selectedPoint: sp.
	self selectedNormal: normal.
	^ true.
]

{ #category : #picking }
TRay >> pickQuad: norm q1: p1 q2: p2 q3: p3 q4: p4 [

	| pointAt po1 po2 po3 po4 d1 d2 d3 d4 tval |
	pointAt := self framePointer row3.
	norm ifNotNil:[
		((pointAt dot: norm) < 0) ifTrue:[^ false ].].
	po1 := self framePosition - p1.
	po2 := self framePosition - p2.
	po3 := self framePosition - p3.
	po4 := self framePosition - p4.

	d1 := pointAt dot: po1.
	d2 := pointAt dot: po2.
	d3 := pointAt dot: po3.
	d4 := pointAt dot: po4.

" Are any of the points actually in front of the pointer?"
	d1 < 0 ifTrue:[
		d2 < 0 ifTrue:[
			d3 < 0 ifTrue:[
				d4 < 0 ifTrue:[^ false.]]]].

"	(norm dot: po1) > 0 ifTrue:[ ^ false.]."
" If all of the points are further than the current selected distance, then we are done."
	tval := (self testSelectedDistance: d1) +
		(self testSelectedDistance: d2) +
		(self testSelectedDistance: d3) +
		(self testSelectedDistance: d4).
"Are they all behind or all in front?"
	(tval = 4 or:[tval = -4])ifTrue:[^false].

" At some point, I need to write a special pickFrame for quads, because I calculate one of the vertices twice this way. In Squeak, every cycle counts!."
  	(self pickFrame: self framePointer tri: po1 tri: po2 tri: po3) ifFalse:[ 
		(self pickFrame: self framePointer tri: po3 tri: po4 tri: po1) ifFalse:[^ false]].
"	self selectedPoint: (self framePosition - self selectedPoint)."
	self selectedNormal: norm.
	^ true.
	

]

{ #category : #picking }
TRay >> pickQuad: p1 q2: p2 q3: p3 q4: p4 [

	^ self pickQuad: nil q1: p1 q2: p2 q3: p3 q4: p4.
	

]

{ #category : #picking }
TRay >> pickRightCylinderFrom: pnt1 to: pnt2 radius: rad [

	| p1 p2 pd d ps s pn pa dd ip |

" 	Pick a right cylinder.

	p1, p2 axis points of the cylinder relative to the framePosition.
	pd - the cutting plane. The ray is on this plane, which is parallel to the cylinder axis.
	d - distance of plane from cylinder axis.
	s - distance from d point (p1 + d*p) to cylinder surface.
	ps - vector on plane, perpendicular to axis.
	pn - normal vector.
	ip - selected point "

	p1 := pnt1 - self framePosition.
	p2 := pnt2 - self framePosition.

" Calculate the cutting plane between the ray and parallel to the axis of the cylinder. "
	pd := (self framePointer row3 cross: (p1-p2)).
" Test if the ray is parallel to axis."
	(pd dot: pd)=0 ifTrue:[ ^ false.].
	pd normalize.

" Test to see if the plane (and hence the ray) distance is less than the rad distance to the center of the cylinder."
	d := pd dot: p1.
	d abs >rad ifTrue:[ ^ false.]. 

" Calculate the perpendicular normal to the axis on the plane."
	s := ((rad*rad)-(d*d))sqrt.
	ps := ((p1-p2) cross: pd) normalized.

" Calculate the normal on the cylinder at the intersection point."
	pn := ((s*ps)-(d*pd)).
	
" Now we just calculate the intersections between two lines."
	p1 := p1 + pn.
	p2 := p2 + pn.
	pn normalize.

	pa := (p2-p1) normalized.

" We know that the two lines can't be parallel because we tested earlier."
	dd := (self framePointer row3) cross: pa.
	
	s:= (((p1 cross: pa) dot: dd)/(dd dot: dd)).
	ip := framePointer row3 * s.

" Test if we are between the two ends of the cylinder."
	((ip-p1) dot: pa)*((ip-p2) dot: pa)>0 ifTrue:[
		"The point is outside the bounds"
		^ false.].

	s := s abs.
	(self testSelectedDistance: s)=0 ifFalse:[^false].
	self selectedDistance: s.
	self selectedPoint: (ip + self framePosition).
	self selectedNormal: pn.
	^ true.
	
	






]

{ #category : #picking }
TRay >> pickSphere: loc radiusSquared: rs [

	| p dp d dd c |

" This method is used to find the surface of the actual sphere, not just determine if the pointer intersects it."
	rs = 0.0 ifTrue:[^ false.].
	p := loc - self framePosition.
	
" project center of sphere onto the ray"
	dp := self framePointer row3 * (self framePointer row3 dot: p).
	dd := dp - p.
" distance of ray to center - if greater than radius, exit"
	d := dd dot: dd.
	d > rs ifTrue:[^false.].
" calculate the point on the sphere"
	c := (rs-d)sqrt.
	dp := dp + (c * self framePointer row3).
	d := dp dot: dp.
" if it is closer than the current selected object, save and calc norm."
	(self testSelectedDistanceSquared: d) ifTrue: [
		self selectedDistanceSquared: d.
		self selectedPoint: (self framePosition + dp).
		self selectedNormal: (self selectedPoint - loc) normalized.
		^ true.		
		].
	^ false.

]

{ #category : #picking }
TRay >> pickTriangle: p1 tri: p2 tri: p3 [

	^ self pickTriangle: nil tri: p1 tri: p2 tri: p3.

]

{ #category : #picking }
TRay >> pickTriangle: norm tri: p1 tri: p2 tri: p3 [

	| pointAt po1 po2 po3 d1 d2 d3 |

	pointAt := self framePointer row3.
	norm ifNotNil:[
		((pointAt dot: norm) < 0) ifTrue:[^ false ].].
	po1 := self framePosition - p1.
	po2 := self framePosition - p2.
	po3 := self framePosition - p3.

" Are any of the points actually in front of the pointer?"
	d1 := pointAt dot: po1.
	d2 := pointAt dot: po2.
	d3 := pointAt dot: po3.
	d1 < 0 ifTrue:[
		d2< 0 ifTrue:[
			d3 < 0 ifTrue:[^ false.]]].

" If all of the points are further than the current selected distance, then we are done."
	((self testSelectedDistance: d1) +
		(self testSelectedDistance: d2) +
		(self testSelectedDistance: d3))abs = 3 ifTrue:[^ false].

	(self pickFrame: self framePointer tri: po1 tri: po2 tri: po3) ifTrue: [
	"	self selectedPoint: (self framePosition - self selectedPoint)."
		self selectedNormal: norm.
		self selectedTriangle: (Array with: p1 with: p2 with: p3).
		^ true.].
	 ^ false.

]

{ #category : #picking }
TRay >> pickTriangles: vertices list: triList [
	"Pick an indexed triangle array"
	| pointAt po1 po2 po3 d1 d2 d3 fp index v0 v1 v2 normal |

	fp := self framePosition.
	pointAt := self framePointer row3.
	index := 0.
	[index < triList size] whileTrue:[
		v0 := vertices at: (triList at: (index := index+1))+1.
		v1 := vertices at: (triList at: (index := index+1))+1.
		v2 := vertices at: (triList at: (index := index+1))+1.
		po1 := fp - v0.
		po2 := fp - v1.
		po3 := fp - v2.

		"Are any of the points actually in front of the pointer?"
		d1 := pointAt dot: po1.
		d2 := pointAt dot: po2.
		d3 := pointAt dot: po3.
		(d1 >= 0.0 or:[d2 >= 0.0 or:[d3 >= 0.0]]) ifTrue:[
			" If all of the points are further than the current selected distance, then we are done."
			((self testSelectedDistance: d1)+
				(self testSelectedDistance: d2)+
				(self testSelectedDistance: d3))abs = 3 ifTrue:[^false].

			(self pickFrame: self framePointer tri: po1 tri: po2 tri: po3) ifTrue: [
				normal := ((po2 - po1) cross: (po3 - po1)) normalized.
			"	self selectedPoint: (self framePosition - self selectedPoint)."
				self selectedNormal: normal.
				self selectedTriangle: (Array with: v0 with: v1 with: v2).
				^ true.
			].
		].
	].
	^false
]

{ #category : #picking }
TRay >> pointerPick: bnds [
	| position frame gpAt dp d |

	doSelect ifTrue:[
		bnds ifNil:[^ false.].
		position := bnds globalPosition - self globalPosition.
		self selectedDistance > ((position length - bnds radius) * frameScale) 		ifTrue:[
				gpAt := self globalTransform column3.
				dp := position - ((gpAt dot: position)*gpAt).
				d := dp dot: dp.
				d < bnds radiusSquared ifFalse:[ ^ false ].
				self sphereDistSquared: d.
				frame := bnds frame.
				self currentFrame: frame.
				(frame pick: self) ifTrue:[
					self selectedPoint ifNil:[self selectedPoint: Vector3 new.].
					self selectedFrame: frame.
					self selectedGlobalPoint: 
						(frame globalTransform localPointToGlobal:self selectedPoint).
					self selectedParent: frame parent.
					self selectedFramePosition:  self framePosition.
					self selectedTarget: frame objectOwner.
					self selectedEventMask: frame objectOwner getAllEventsHandled.
					self selectedRayTransform: self localTransform.
					self selectedScale: frameScale.
					^ true.
				].
			].
		].
	^ false.
]

{ #category : #picking }
TRay >> pointerPickFloor: frame [
	
	self currentFrame: frame.
	(frame pickFloor: self) ifTrue:[
		self selectedFrame: frame.
		self selectedParent: frame parent.
		self selectedFramePosition:  self framePosition.
		self selectedTarget: frame objectOwner.
		^ true.
		].
	^ false.
]

{ #category : #picking }
TRay >> pointerPickTree1: frame log: stream [

	"This is a the recursive worker method for pointerPickTree:log:,
	 call that instead.   This is a workalike of pointerPickTree:frame,
	 with exhaustive logging of the pick search."

	| rval trans bs |

	frame = excludeFrame ifTrue: [
		stream cr; nextPutAll: ' Skipped excluded ', frame class, ' ', frame objectID.
		^ false.
	].

	rval := false.
	trans := self selectedCameraTransform.
	bs := frame boundSphere.

	frame visible ifTrue:[(self pointerPick: bs) ifTrue:[ rval := true].].
	(frame visible) ifTrue: [
		(bs isNil) ifTrue: [
			stream cr; 
				nextPutAll: 'NIL boundSphere in ', frame class, ' ', frame objectID, ' in ', frame parent.
		] ifFalse: [
			stream cr; 
				nextPutAll: '', frame class, ' ', frame objectID, ' bS=', (bs radius), '@' ,(bs globalPosition), ' hit ? ', rval.
		]
	] ifFalse: [
		stream cr; nextPutAll: ' Skipped invisible ', frame class, ' ', frame objectID.
	].

	frame frameChildren ifNotNil:[
		frame frameChildren do:[ :fc | (self pointerPickTree1: fc log: stream) ifTrue:[rval := true.].].].
	self selectedCameraTransform: trans.
	^ rval.
]

{ #category : #picking }
TRay >> pointerPickTree: frame [

	| rval trans |

	frame = excludeFrame ifTrue: [ ^ false ].

	rval := false.
	trans := self selectedCameraTransform.
	(frame visible & frame isSolid) ifTrue:[(self pointerPick: frame boundSphere) ifTrue:[ rval := true].].
	frame frameChildren ifNotNil:[
		frame frameChildren do:[ :fc | (self pointerPickTree: fc) ifTrue:[rval := true.].].].
	self selectedCameraTransform: trans.
	^ rval.
]

{ #category : #picking }
TRay >> pointerPickTree: frame excluding: subframe [

	| |

	"Do a pointerPickTree search, treating subframe and its subtree as invisible."

	[ 	excludeFrame := subframe.
		^ self pointerPickTree: frame
	] ensure: [
		excludeFrame := nil.
	].

]

{ #category : #picking }
TRay >> pointerPickTree: frame log: stream [

	"This is a debugging workalike of #pointerPickTree:frame 
	 that logs its search process to the given stream.  The TRay state,
	 and the boundSphere and pick result
	 for each descendant of the frame, are recorded."

	| |

	"Dump me, and then start the pick..."

	stream cr; nextPutAll: 'TRay:'; cr; nextPutAll: '----'.
	self class allInstVarNames do: [ :name|
		stream cr; nextPutAll: (name asString, ' = ', (self instVarNamed: name)).
	].

	stream cr; cr; nextPutAll: 'Pick trace:'; cr; nextPutAll:'----------'.

	^ self pointerPickTree1: frame log: stream.

]

{ #category : #picking }
TRay >> portalTest: frame at: at [
	| rval saveFP up side |

	saveFP := framePointer.
	rval := false.

	up := Vector3 x: 0.0 y:1.0 z:0.0.
	side := (up cross: at) normalized.
	up := (at cross: side) normalized.
	framePointer := Matrix4x4 identity.
	framePointer at: 1 at: 1 put: side x.
	framePointer at: 1 at: 2 put: side y.
	framePointer at: 1 at: 3 put: side z.
	framePointer at: 2 at: 1 put: up x.
	framePointer at: 2 at: 2 put: up y.
	framePointer at: 2 at: 3 put: up z.
	framePointer at: 3 at: 1 put: at x.
	framePointer at: 3 at: 2 put: at y.
	framePointer at: 3 at: 3 put: at z.

	self testDistance: false.
	(frame pick: self) ifTrue:[ rval := true.].
	self testDistance: true.
	framePointer := saveFP.
	^ rval.

]

{ #category : #accessing }
TRay >> resetSelected [

	doSelect ifTrue:[
		lastSelection := selection.
		selection := self newSelection.
		selection distance: Float infinity.
	] ifFalse: [
		currentFrame := self selectedFrame.
		framePosition := nil.
		framePointer := nil.
	].
	self maxDistance: Float infinity.

]

{ #category : #accessing }
TRay >> resetTotal [
	lastSelection := self newSelection.
	selection := self newSelection.
	selection distance: Float infinity.
	self maxDistance: Float infinity.
	self minDistance: 0.0.

]

{ #category : #accessing }
TRay >> selected [
	^selection copy
]

{ #category : #accessing }
TRay >> selected: sel [
	selection := sel.

]

{ #category : #accessing }
TRay >> selectedCameraTransform [
	^ selection cameraTransform.
]

{ #category : #accessing }
TRay >> selectedCameraTransform: spt [
	selection cameraTransform: spt.
]

{ #category : #accessing }
TRay >> selectedDistance [
	
	^ selection distance.
]

{ #category : #accessing }
TRay >> selectedDistance: dist [

	selection distance: dist * frameScale.

]

{ #category : #accessing }
TRay >> selectedDistanceSquared [
	
	^ selection distanceSquared.
]

{ #category : #accessing }
TRay >> selectedDistanceSquared: dist [

	selection distanceSquared: dist* frameScaleSquared.

]

{ #category : #accessing }
TRay >> selectedEventMask [

	^ selection eventMask
]

{ #category : #accessing }
TRay >> selectedEventMask: se [

	selection eventMask: se
]

{ #category : #accessing }
TRay >> selectedFrame [
	^ selection frame
]

{ #category : #accessing }
TRay >> selectedFrame: sf [
	selection frame: sf
]

{ #category : #accessing }
TRay >> selectedFramePosition [

	^selection framePosition.
]

{ #category : #accessing }
TRay >> selectedFramePosition: sfp [

	selection framePosition: sfp.
]

{ #category : #accessing }
TRay >> selectedGlobalPoint [

	^ selection globalPoint
]

{ #category : #accessing }
TRay >> selectedGlobalPoint: sp [

	selection globalPoint: sp.
]

{ #category : #accessing }
TRay >> selectedIndex [
	^ selection index
]

{ #category : #accessing }
TRay >> selectedIndex: si [
	selection index: si
]

{ #category : #accessing }
TRay >> selectedNormal [
	^ selection normal
]

{ #category : #accessing }
TRay >> selectedNormal: sn [
	selection normal: sn.
]

{ #category : #accessing }
TRay >> selectedParent [
	^ selection parent
]

{ #category : #accessing }
TRay >> selectedParent: sp [
	selection parent: sp.
]

{ #category : #accessing }
TRay >> selectedPoint [

	^ selection point
]

{ #category : #accessing }
TRay >> selectedPoint: sp [

	selection point: sp.
]

{ #category : #accessing }
TRay >> selectedPointAt [

	^ (self selectedPoint - self selectedFramePosition)normalized.
]

{ #category : #accessing }
TRay >> selectedPortal [

	^ selection portal.
]

{ #category : #accessing }
TRay >> selectedPortal: sp point: pos [

	sp ifNil:[selection portal: nil. selection portalPoint:nil. ^ self].
	selection portal ifNil:[selection portal: sp. selection portalPoint: pos.].
]

{ #category : #accessing }
TRay >> selectedPortalPoint [

	^ selection portalPoint.
]

{ #category : #accessing }
TRay >> selectedPortalPoint: pPt [

	selection portalPoint: pPt.
]

{ #category : #accessing }
TRay >> selectedRayTransform [

	^ selection rayTransform.
]

{ #category : #accessing }
TRay >> selectedRayTransform: rt [
	
	selection rayTransform: rt.
]

{ #category : #accessing }
TRay >> selectedScale [

	^selection scale.
]

{ #category : #accessing }
TRay >> selectedScale: scl [

	selection scale: scl.
]

{ #category : #accessing }
TRay >> selectedTarget [

	^ selection target
]

{ #category : #accessing }
TRay >> selectedTarget: trgt [

	^ selection target: trgt.
]

{ #category : #accessing }
TRay >> selectedTriangle [

	^selection triangle
]

{ #category : #accessing }
TRay >> selectedTriangle: aTriangle [

	selection triangle: aTriangle
]

{ #category : #accessing }
TRay >> selection [
	^selection
]

{ #category : #accessing }
TRay >> selection: newSelection [
	lastSelection := selection.
	selection:= newSelection.
]

{ #category : #accessing }
TRay >> setAutomatic: bool [

	automatic := bool.
]

{ #category : #accessing }
TRay >> sphereDistSquared [

	^ sphereDistSquared.
]

{ #category : #accessing }
TRay >> sphereDistSquared: sds [
	sphereDistSquared := sds.
]

{ #category : #accessing }
TRay >> testDistance [

	^ testDistance.
]

{ #category : #accessing }
TRay >> testDistance: bool [

	testDistance := bool.
]

{ #category : #accessing }
TRay >> testSelectedDistance: dist [
 
	| scaledDistance |
	testDistance ifFalse:[ ^ 0. "don't test, just say yes."].
	dist < 0  ifTrue:[^ -1.].
	scaledDistance := dist * frameScale.
	selection distance < scaledDistance ifTrue:[^ 1 ]. "we already have a closer point."
	minDistance > scaledDistance ifTrue:[^ -1.]. "this is too close"
	maxDistance < scaledDistance ifTrue:[^ 1.]. "this is too far"
	^ 0.
]

{ #category : #accessing }
TRay >> testSelectedDistanceSquared: dist [

	| scaledDistance |
	testDistance ifFalse:[ ^ true. "don't test, just say yes."].
	scaledDistance := frameScaleSquared * dist.
	selection distanceSquared < scaledDistance ifTrue:[^ false ]. "we already have a closer point."
	minDistanceSquared > scaledDistance ifTrue:[^ false]. "this choice is too close "
	maxDistanceSquared < scaledDistance ifTrue:[^ false]. "this choice is too far "
	^ true.
]

{ #category : #picking }
TRay >> verifyInFront: sp [

	^((framePosition - sp) dot: framePointer row3)> 0.0.

]

{ #category : #accessing }
TRay >> verifySelectedPoint: sp [

	((framePosition - sp) dot: framePointer row3)< 0.0 ifTrue:[^ false].
	selection point: sp.
	^ true.
]
