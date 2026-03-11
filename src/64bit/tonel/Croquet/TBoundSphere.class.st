"
This is the main bounds test object. It is used for object culling against view planes, ray testing, and for collision detection. It is defined heirarchically for the collision detection and object picking algorithms. At the moment, this is one of the slower objects to calculate with complex meshes. We need to turn much of this code into primitives. Also, there are a number of instance variables that may go away or be used in a slightly different way. 

Currently, the TBoundSphere global position is set at render time. This is because this is a more efficient method and it also presumes that a TFrame may be instanced in a scene (that is, it may appear as the child of more than one object). If we move to a seperate pass for determining ray collisions, then we will no longer be able to instance TFrames, and the global positions of the TBoundSpheres will need to be set by the TFrame when it's own globalPosition is updated.

Other instance variables are:

radius - the radius of the sphere, which should include all of the associated TFrame contents.
radiusSquared - the square radius, here for performance.
children - complex objects often have a need for a heirarchical collection of bound spheres for quick collision tests. These children are also TBoundSpheres.
vertices - if the contained object is a TMesh, then the leaf children contain copies of the vertex information.
box - in computing the bound sphere hierarchy, we utilize TBoxes in an octree subdivision. We keep these around for now, though they can probably be tossed out.
normal - this is to be used by the hierarchical collision detection method. This is the best fit normal to the surface vertices contained in the sphere.
up and side are the two perpendicular vectors to the normal. 
offset - to be used by the hierarchical collision method, this is the offset of the normal from the sphere center representing the closest fit to the contained faces.

DAS
	


"
Class {
	#name : #TBoundSphere,
	#superclass : #Object,
	#instVars : [
		'localPosition',
		'globalPosition',
		'radius',
		'radiusSquared',
		'children',
		'vertices',
		'frame',
		'box',
		'normal',
		'up',
		'side',
		'offset'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'instance creation' }
TBoundSphere class >> calcBoundSphere: verts [

	 ^ TBoundSphere new calcBoundSphere: verts.
]

{ #category : #'instance creation' }
TBoundSphere class >> calcBoundSphere: verts faces: faces [

	 ^ TBoundSphere new calcBoundSphere: verts faces: faces.
]

{ #category : #'instance creation' }
TBoundSphere class >> calcTree: vertices faces: faces box: bx depth: depth [

	^ TBoundSphere new calcTree: vertices faces: faces box: bx depth: depth.
]

{ #category : #'instance creation' }
TBoundSphere class >> calcTree: vertices faces: faces depth: depth [

	^ TBoundSphere new calcTree: vertices faces: faces depth: depth.
]

{ #category : #'instance creation' }
TBoundSphere class >> localPosition: pos radius: rad [

	^ TBoundSphere new localPosition: pos radius: rad.

]

{ #category : #'instance creation' }
TBoundSphere class >> mtfBall: verts [

	 ^ self new mtfBall: verts.
]

{ #category : #'instance creation' }
TBoundSphere class >> mtfBall: verts faces: faces [

	 ^ self new mtfBall: verts faces: faces.
]

{ #category : #access }
TBoundSphere >> addChild: child [

	children ifNil:[children := OrderedCollection new.].
	children add: child.
]

{ #category : #access }
TBoundSphere >> box [

	box ifNil:[
		box := TBox min: (radius@radius@radius) negated max: (radius@radius@radius).].
	^ box.
]

{ #category : #access }
TBoundSphere >> box: bx [

	box := bx.
]

{ #category : #construct }
TBoundSphere >> calcBoundSphere: verts [

	|  iP iN xmx xmn ymx ymn zmx zmn xspan yspan zspan maxSpan d1 d2 center radSq rad |
	
" This routine is from the Graphics Gems 1, C code on page 723. verts is a Vector3Array. It constructs a bounding sphere from the vertices."

	iP := Float infinity.
	iN := Float infinity negated.

	xmx := Vector3 x: iN y: iN z: iN.
	ymx := Vector3 x: iN y: iN z: iN.
	zmx := Vector3 x: iN y: iN z: iN.
	xmn := Vector3 x: iP y: iP z: iP.
	ymn := Vector3 x: iP y: iP z: iP.
	zmn := Vector3 x: iP y: iP z: iP.

" First pass, find a pair of maximally distant points between each axis."
	verts do:[ :v |
		v x > xmx x ifTrue:[ xmx := v].
		v x < xmn x ifTrue:[ xmn := v].
		v y > ymx y ifTrue:[ ymx := v].
		v y < ymn y ifTrue:[ ymn := v].
		v z > zmx z ifTrue:[ zmx := v].
		v z < zmn z ifTrue:[ zmn := v].].

	xspan := (xmx-xmn) squaredLength.
	yspan := (ymx-ymn) squaredLength.
	zspan := (zmx-zmn) squaredLength.
		
	maxSpan := xspan.
	d1 := xmn.
	d2 := xmx.
	yspan > maxSpan ifTrue:[maxSpan := yspan. d1 := ymn. d2 := ymx.].
	zspan > maxSpan ifTrue:[maxSpan := zspan. d1 := zmn. d2 := zmx.].
	
	center := (d1 + d2)/2.0.
	radSq := (d1 - center) squaredLength.
	rad := radSq sqrt.
	
"Second pass, expand sphere to include outlying points."

	verts do:[ :v |
		d1 := (v-center)squaredLength.
		d1 > radSq ifTrue:[
			d1 := d1 sqrt.
			rad := (d1 + rad)/2.0.
			radSq := rad*rad.
			d2 := d1 - rad.
			center := ((rad * center) + (d2*v))/d1.
			].
		].

	localPosition := center.
	radius := rad.
	radiusSquared := radSq.
"	vertices := verts. " "don't need this and it screws up other things later."
	^  self.
]

{ #category : #construct }
TBoundSphere >> calcBoundSphere: verts faces: faces [

	|  v iP iN xmx xmn ymx ymn zmx zmn xspan yspan zspan maxSpan d1 d2 center radSq rad |
	
" This routine is from the Graphics Gems 1, C code on page 723. verts is a Vector3Array. It constructs a bounding sphere based upon the faces and vertices."

	iP := Float infinity.
	iN := Float infinity negated.

	xmx := Vector3 x: iN y: iN z: iN.
	ymx := Vector3 x: iN y: iN z: iN.
	zmx := Vector3 x: iN y: iN z: iN.
	xmn := Vector3 x: iP y: iP z: iP.
	ymn := Vector3 x: iP y: iP z: iP.
	zmn := Vector3 x: iP y: iP z: iP.

" First pass, find a pair of maximally distant points between each axis."
	faces do:[ :f |
		v := verts at:(f+1).
		v x > xmx x ifTrue:[ xmx := v].
		v x < xmn x ifTrue:[ xmn := v].
		v y > ymx y ifTrue:[ ymx := v].
		v y < ymn y ifTrue:[ ymn := v].
		v z > zmx z ifTrue:[ zmx := v].
		v z < zmn z ifTrue:[ zmn := v].].

	xspan := (xmx-xmn) squaredLength.
	yspan := (ymx-ymn) squaredLength.
	zspan := (zmx-zmn) squaredLength.
		
	maxSpan := xspan.
	d1 := xmn.
	d2 := xmx.
	yspan > maxSpan ifTrue:[maxSpan := yspan. d1 := ymn. d2 := ymx.].
	zspan > maxSpan ifTrue:[maxSpan := zspan. d1 := zmn. d2 := zmx.].
	
	center := (d1 + d2)/2.0.
	radSq := (d1 - center) squaredLength.
	rad := radSq sqrt.
	
"Second pass, expand sphere to include outlying points."

	faces do:[ :f |
		v := verts at: (f+1).
		d1 := (v-center)squaredLength.
		d1 > radSq ifTrue:[
			d1 := d1 sqrt.
			rad := (d1 + rad)/2.0.
			radSq := rad*rad.
			d2 := d1 - rad.
			center := ((rad * center) + (d2*v))/d1.
			].
		].

	localPosition := center.
	radius := rad.
	radiusSquared := radSq.
	^  self.
]

{ #category : #construct }
TBoundSphere >> calcSurface: verts faces: faces [

"This is for a first approximation - I may need a better solution later."

	| n nabs m nlist ray t |

	normal := Vector3 new.
	nlist := OrderedCollection new.

	1 to: faces size by: 3 do:[ :i |
		
		n := 
		(((verts at:1+(faces at: i)) - (verts at:1+(faces at: i+1))) cross:
		(((verts at:1+(faces at: i)) - (verts at:1+(faces at: i+2))))).
		n squaredLength = 0.0 ifFalse:[
			nlist add: n.
			normal := normal + n. ].].

	normal := normal/( faces size/3).
	normal squaredLength = 0.0 ifTrue:[normal := Vector3 x: 0.0 y: 1.0 z: 0.0].
	normal normalize.
	nabs := normal abs.
	up := Vector3 new.

	nabs x < nabs y ifTrue:[
		nabs x < nabs z ifTrue:[up x:1.0] 
		ifFalse:[up z:1.0].]ifFalse:[
		nabs y < nabs z ifTrue:[up y: 1.0] ifFalse:[up z: 1.0]].
	side := (up cross: normal) normalized.
	up := (normal cross: side) normalized.

	m := Matrix4x4 identity.
	
	m at: 1 at: 1 put: side x.
	m at: 1 at: 2 put: side y.
	m at: 1 at: 3 put: side z.
	m at: 2 at: 1 put: up x.
	m at: 2 at: 2 put: up y.
	m at: 2 at: 3 put: up z.
	m at: 3 at: 1 put: normal x.
	m at: 3 at: 2 put: normal y.
	m at: 3 at: 3 put: normal z.

	offset := 0.
	1 to: faces size by: 3 do:[ :i |
		ray := self ray: m tri: localPosition - (verts at: 1+(faces at:i))
					tri: localPosition - (verts at: 1+(faces at: i+1))
					tri: localPosition - (verts at: 1+(faces at: i+2)).
		
		ray ifNotNil:[ 
			nabs x > nabs y ifTrue:[
				nabs x > nabs z ifTrue:[t := ray x/normal x] 
				ifFalse:[ t := ray z/normal z].]ifFalse:[
				nabs y > nabs z ifTrue:[t := ray y/normal y] ifFalse:[t := ray z/normal z]].


		t abs > offset abs ifTrue:[ offset := t negated.]]].
]

{ #category : #construct }
TBoundSphere >> calcTree: verts faces: faces box: bx depth: depth [

	| child faceBox boxes flist |

" See TBoundSphere >>#calcTree:faces:depth for more info."

	vertices := nil.
	(depth = 0 or:[ faces size <= 12])ifFalse:[
	"depth = 0 ifFalse:["
		boxes := self splitBoxes: bx.
" Calculate the list of faces that overlap each box, and recurse."
		boxes do:[:b |
			flist := OrderedCollection new.
			1 to: faces size by:3 do:[:i |
				(b intersectV1: (verts at:1+(faces at: i)) 
					V2:(verts at: 1+(faces at: i+1)) 
					V3:(verts at: 1+(faces at: i+2))) ifTrue:[
						flist add: (faces at: i).
						flist add: (faces at: i+1).
						flist add: (faces at: i+2).].].
			flist size > 1 ifTrue:[
				faceBox := TBox new.
				flist do:[:f | faceBox growVertex: (verts at: 1+f).].
				faceBox := faceBox intersectBox: b.
				child := (TBoundSphere calcTree: verts faces: flist box: faceBox depth: depth-1).
				child children ifNotNil:[self addChild: child].					
				].].]
	ifTrue:[
		vertices := verts. 
		children := faces asIntegerArray. 
		].

" Now calculate the minimal bounding sphere. We do it this way because the polygons actually overlap between boxes. If we were to use the mtfBall approach, the resulting radius could well be larger than this one."
	self box: bx.
	self localPosition: bx center radius: bx diagonal/2.0.
	vertices ifNotNil:[self calcSurface: verts faces: faces.].

				
		

	
]

{ #category : #construct }
TBoundSphere >> calcTree: verts faces: faces depth: depth [

	| bx epsilon |

" 
CONSTRUCTION FOR SPHERE HIERARCHY

This method is used to compute a heirarchy of bounding spheres for a complex object. This allows for extremely fast picking and collision detection. The object is broken into octrees if the ratio of sides permits. Long thin objects tend to be split into two parts, flat objects into four.

	1.	This is a top down approach. I use aligned boxes (TBox) as the basis of the
		construction, given the assumption that when the boxes are small enough
		their shape and relative orientation doesn't matter as long as they
		completely cover the object. We will construct spheres from these boxes
		(or cubes) that only contain the contents of the cubes, hence, overlap
		is not much of an issue.
	2.	Once the top level containing box is calculated from the underlying objects
		vertices (TBox>>#max is the maximum value corner and TBox>>#min is the
		minimal value corner), we slice the object into smaller boxes and recurse.
		This slicing is only done along the 'longer' dimensions, hence a long
		thin object may only be sliced once perpendicular to its long axis, 
		a flat object may only be sliced twice each perpendicular to each other.
		We determine whether a dimension is 'sliceable' based upon the ratio of
		its length relative to the other dimensions.
	3.	The recursion first determines which surfaces of the containing box 
		overlap the resulting bounding box. These resulting values are stored as 
		an array for use in the same way by the children of this box.
	4.	We test the depth of the recursion at this stage. If the depth is zero or
		the number of surfaces that we overlap is zero we stop the recursion. If
		this cube does not contain any surfaces its parent will delete it.
	5.	Inside the recursion, we determine which of the set of faces overlap
		this box. Once we know this, we calculate the bounding box of these
		surfaces. We then take the intersection between this box and the 
		previously constructed box from the parent. This can only be the same
		size or smaller, which improves the accuracy of the bounding box 
		representation of the object and further improves its value in 
		collision detection.
	6.	Once we construct the child cubes, we calculate the minimal bounding boxes
		of these in attempt to make the current cube size even smaller.
	7.	The last thing to do here is if this cube covers four faces or less, we
		shouldn't bother testing the children, and go directly to these surfaces.
		We set this cube to be a leaf node and destroy all of the children.
	8.	And now, the things we have been waiting for. We construct the sphere
		tree from the cube tree recursively (of course). The boolean leaf value indicates
		whether or not this is a leaf sphere, hence its children are faces.


We use the TBox class to help us out here. The TBox class defines a min and max corner and has a number of useful methods to simplify the code here."

	bx := TBox new.
	faces do:[:f| bx growVertex: (verts at: 1+f).].
" Grow by epsilon to make sure the box has some depth - otherwise, it will fail to construct good boxes."
	epsilon := 0.000001.
	bx growVertex: bx min - (Vector3 x: epsilon y: epsilon z: epsilon).
	bx growVertex: bx max + (Vector3 x: epsilon y: epsilon z: epsilon).
	self calcTree: verts faces: faces box: bx depth: depth.				
	globalPosition := Vector3 new.

	
]

{ #category : #access }
TBoundSphere >> children [

	^ children.
]

{ #category : #access }
TBoundSphere >> children: ch [

	children := ch.
]

{ #category : #collision }
TBoundSphere >> collideFloor: floor transform: trans [

	| collideLoc rval vrt |
	
"	(trans localPointToGlobal: localPosition) y - floor > radius ifTrue:[ ^ nil. ]."

	collideLoc := Vector4 x: 0.0 y: Float infinity z: 0.0 w:0.0.

	vertices ifNil:[ 
		children do:[ :c | 
			(trans localPointToGlobal: c localPosition) y - floor > c radius ifFalse:[
				rval := c collideFloor: floor transform: trans. 
				rval ifNotNil:[ collideLoc y > rval y ifTrue:[collideLoc := rval.].].].].
			collideLoc y <= floor ifTrue:[^ collideLoc.].
			^ nil.
	] ifNotNil: [
		children ifNil:[
			vertices do:[:v | 
				vrt := trans localPointToGlobal: v. 
				vrt y < floor ifTrue:[ vrt y < collideLoc y ifTrue:[ 
					collideLoc := vrt asVector4. 
					collideLoc w: vrt y - floor].].].] 		
		ifNotNil:[
			children do:[:f | 
				vrt := trans localPointToGlobal: (vertices at: (f+1)).
				vrt y < floor ifTrue:[ vrt y < collideLoc y ifTrue:[ 
					collideLoc := vrt asVector4. 
					collideLoc w: vrt y - floor.].].].].].
	collideLoc y <= floor ifTrue:[ ^ collideLoc.].
	^ nil.

]

{ #category : #collision }
TBoundSphere >> collidePlane: norm offset: offst [ 

	| current |
" The plane is defined in the local coordinate frame - no transforms of vertices are necessary. Compare this to #collideFloor:transform: where the plane is the floor, and the test vertices must be transformed into global coordinate space."

	current := Vector4 new.
	current w: Float infinity.

	current := self collidePlane: norm offset: offst current: current.
	current w = Float infinity ifTrue:[^ nil. ].
	^ current.

]

{ #category : #collision }
TBoundSphere >> collidePlane: norm offset: offst current: current [

	| distance rval vrt |
	
" Presumably, we already know that the current sphere intersects this plane - we just want to test its contents."

	rval := current.
	vertices ifNil:[ 
		children do:[ :c | 
			(c localPosition dot: norm)-offst < c radius ifTrue:[
				rval := c collidePlane: norm offset: offst current: rval.].].
			^ rval.
	] ifNotNil: [
		children ifNil:[
			vertices do:[:v | 
				distance := (v dot: norm) - offst. 
				distance < 0.0 ifTrue:[
					distance < rval w ifTrue:[ rval := v asVector4. rval w: distance.].].
				].] 		ifNotNil:[
			children do:[:f | 
				vrt := vertices at: (f+1).
				distance := (vrt dot: norm) - offst.
				distance < 0.0 ifTrue:[
					distance < rval w ifTrue:[ rval :=  vrt asVector4. rval w: distance.].].
				].].].
	^ rval.

]

{ #category : #collision }
TBoundSphere >> collideSphere: aSphere [
	"Answer whether I collilde into aSphere."
	| myPos itsPos dist pt |
	"Note: For some reason the global position of some spheres is broken. E.g.,
		(frame globalTransform localPointToGlobal: localPosition) distanceTo: globalPosition.
	is NOT zero."
	myPos := self frame globalTransform localPointToGlobal: localPosition.
	itsPos := aSphere frame globalTransform localPointToGlobal: localPosition.
	dist := myPos - itsPos.
	dist := dist dot: dist.
	dist > (self radiusSquared + aSphere radiusSquared) ifTrue:[^nil]. "no intersection"
	"The global spheres intersect. If I have any local spheres, then recurse into them."
	normal ifNil:[ children ifNotNil:[ children size > 0 ifTrue:[
		children do:[:each|
			pt := each collideSphere: aSphere.
			pt ifNotNil:[^pt].
		].
		^nil.
	]]].
	"I am a leaf sphere"
	aSphere isLeafSphere ifTrue:[
		"It's a leaf sphere as well. Answer an approximate collision point (not accurate!)"
		^(self globalPosition + aSphere globalPosition) * 0.5.
	].
	"Otherwise have the other sphere collide"
	^aSphere collideSphere: self.
]

{ #category : #access }
TBoundSphere >> frame [

	^ frame.
]

{ #category : #construct }
TBoundSphere >> frame: frm [

	frame := frm.
	children ifNotNil:[ vertices ifNil:[ 
		children do:[:c | c frame: frm.].].].
]

{ #category : #access }
TBoundSphere >> globalPosition [

	^ globalPosition.
]

{ #category : #access }
TBoundSphere >> isLeafSphere [
	"Answer whether I am a leaf sphere"
	^normal notNil
]

{ #category : #access }
TBoundSphere >> localPosition [

	^ localPosition.
]

{ #category : #access }
TBoundSphere >> localPosition: pos [

	localPosition := pos.
]

{ #category : #access }
TBoundSphere >> localPosition: pos radius: rad [

	globalPosition := Vector3 new.
	self localPosition: pos.
	self radius: rad.

]

{ #category : #'mini ball' }
TBoundSphere >> mtfBall: aCollection [
	"Create a minimum enclosing sphere from aCollection of points.
	See Emo Welzl, 'Smallest enclosing disks (balls and ellipsoids)' (1991),
	H. Maurer (Ed.), New Results and New Trends in Computer Science, LNCS 555
	http://citeseer.nj.nec.com/welzl91smallest.html"
	| border idxList |
	idxList := WordArray new: aCollection size.
	1 to: idxList size do:[:i| idxList at: i put: i].
	self privateMtfRandomize: idxList.
	border := Array new: 4.
	self privateMtfBall0: aCollection with: idxList with: 1 with: border.
	radius := radiusSquared sqrt.

	box := TBox new.
	aCollection do:[ :v | box growVertex:(v).].
]

{ #category : #'mini ball' }
TBoundSphere >> mtfBall: aCollection faces: faceCollection [
	"Create a minimum enclosing sphere from aCollection of points.
	See Emo Welzl, 'Smallest enclosing disks (balls and ellipsoids)' (1991),
	H. Maurer (Ed.), New Results and New Trends in Computer Science, LNCS 555
	http://citeseer.nj.nec.com/welzl91smallest.html"
	| border idxList |
	idxList := WordArray new: faceCollection size.
	1 to: idxList size do:[:i| idxList at: i put: (faceCollection at: i) + 1].
	self privateMtfRandomize: idxList.
	border := Array new: 4.
	self privateMtfBall0: aCollection with: idxList with: 1 with: border.
	radius := radiusSquared sqrt.
]

{ #category : #render }
TBoundSphere >> pick: pointer [

	| rval |

" There is a problem here. I do not have the norm for these faces, which means that this will
 allow us to pick a triangle on the wrong side of the object. This must be fixed.

Another thing that needs to be looked at is just because we find a triangle to pick does NOT mean that there isn't a closer one. This code exits on the very first triangle - but I am leaving it -as is- for performance reasons. To fix it, look at the next 'clause', where I had the same problem with groups of polys."

	(pointer pickLocalBoundSphere: self) ifFalse:[^false].
	vertices ifNotNil:[^pointer pickTriangles: vertices list: children].
	rval := false.
	children ifNotNil: [children do:[:c | rval := (c pick: pointer) or:[ rval]. ]].
	^rval.		

]

{ #category : #render }
TBoundSphere >> pickChildren: pointer [

	| rval |

" This method exists to avoid testing the top-most sphere twice. It is just a special case of the #pick: method. Notice the commented out code."

"	(pointer pickLocalBoundSphere: self)ifTrue:["
	vertices ifNotNil:[^pointer pickTriangles: vertices list: children].
	rval := false.
	children do:[:c | rval := (c pick: pointer) or:[ rval]. ].
	^ rval
]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfBall0: pointList with: indexList with: minIndex with: borderList [
	"Note: In this variant the default recursion path is inlined. The recursion exclusively affects changes of the border vertices so its depth is bounded by the max. number of vertices on the border (which is four)."
	| idx p dist2 index |
	localPosition := Vector3 new.
	radiusSquared := -1.0.
	index := indexList size.
	[index >= minIndex] whileTrue:[
		idx := indexList at: index.
		p := pointList at: idx.
		p := p - localPosition.
		dist2 := (p dot: p) * 0.999. "numerical accuracy"
		dist2 <= radiusSquared ifFalse:[
			p := pointList at: idx.
			borderList at: 1 put: p.
			self privateMtfBall1: pointList with: indexList with: index+1 with: borderList.
			"Move p to front"
			indexList replaceFrom: index to: indexList size-1 with: indexList startingAt: index+1.
			indexList at: indexList size put: idx.
		].
		index := index - 1.
	].
]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfBall1: pointList with: indexList with: minIndex with: borderList [
	"Note: In this variant the default recursion path is inlined. The recursion exclusively affects changes of the border vertices so its depth is bounded by the max. number of vertices on the border (which is four)."
	| idx p dist2 index |
	localPosition := (borderList at: 1).
	radiusSquared := 0.0.
	index := indexList size.
	[index >= minIndex] whileTrue:[
		idx := indexList at: index.
		p := pointList at: idx.
		p := p - localPosition.
		dist2 := (p dot: p) * 0.999. "numerical accuracy"
		dist2 <= radiusSquared ifFalse:[
			p := pointList at: idx.
			borderList at: 2 put: p.
			self privateMtfBall2: pointList with: indexList with: index+1 with: borderList.
			"Move p to front"
			indexList replaceFrom: index to: indexList size-1 with: indexList startingAt: index+1.
			indexList at: indexList size put: idx.
		].
		index := index - 1.
	].
]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfBall2: pointList with: indexList with: minIndex with: borderList [
	"Note: In this variant the default recursion path is inlined. The recursion exclusively affects changes of the border vertices so its depth is bounded by the max. number of vertices on the border (which is four)."
	| idx p dist2 index |
	self privateMtfSphereFromP1: (borderList at: 1) p2: (borderList at: 2).
	index := indexList size.
	[index >= minIndex] whileTrue:[
		idx := indexList at: index.
		p := pointList at: idx.
		p := p - localPosition.
		dist2 := (p dot: p) * 0.999. "numerical accuracy"
		dist2 <= radiusSquared ifFalse:[
			p := pointList at: idx.
			borderList at: 3 put: p.
			self privateMtfBall3: pointList with: indexList with: index+1 with: borderList.
			"Move p to front"
			indexList replaceFrom: index to: indexList size-1 with: indexList startingAt: index+1.
			indexList at: indexList size put: idx.
		].
		index := index - 1.
	].
]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfBall3: pointList with: indexList with: minIndex with: borderList [
	"Note: In this variant the default recursion path is inlined. The recursion exclusively affects changes of the border vertices so its depth is bounded by the max. number of vertices on the border (which is four)."
	| idx p dist2 index |
	self privateMtfSphereFromP1: (borderList at: 1) p2: (borderList at: 2) p3: (borderList at: 3).
	index := indexList size.
	[index >= minIndex] whileTrue:[
		idx := indexList at: index.
		p := pointList at: idx.
		p := p - localPosition.
		dist2 := (p dot: p) * 0.999. "numerical accuracy"
		dist2 <= radiusSquared ifFalse:[
			p := pointList at: idx.
			borderList at: 4 put: p.
			self privateMtfSphereFromP1: (borderList at: 1) p2: (borderList at: 2) 
								p3: (borderList at: 3) p4: (borderList at: 4).
			"Move p to front"
			indexList replaceFrom: index to: indexList size-1 with: indexList startingAt: index+1.
			indexList at: indexList size put: idx.
		].
		index := index - 1.
	].
]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfRandomize: idxList [
	"Randomize input"
	| max rnd j tmp |
	max := idxList size.
	rnd := Random new" seed: 16r2134567".
	1 to: max do:[:i|
		j := (rnd next * i) truncated +1.
		tmp := idxList at: i.
		idxList at: i put: (idxList at: j).
		idxList at: j put: tmp.
	].
]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfSphereFromP1: p1 p2: p2 [
	"Two points"
	| delta center rad2 |
	center := (p1 + p2).
	center *= 0.5.
	delta := center - p1.
	rad2 := delta dot: delta.
	localPosition := center.
	radiusSquared := rad2.
]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfSphereFromP1: p1 p2: p2 p3: p3 [
	| d1 d2 d3 v1 v2 v3 m b rad2 center |
	v1 := (p1 + p2). v1 *= 0.5.
	v2 := (p1 + p3). v2 *= 0.5.
	v3 := p1.

	d1 := (p2 - p1).
	d2 := (p3 - p1).
	d3 := d1 cross: d2.
	m := Matrix4x4 new.
	m
		a11: d1 x; a12: d1 y; a13: d1 z;
		a21: d2 x; a22: d2 y; a23: d2 z;
		a31: d3 x; a32: d3 y; a33: d3 z.
	b := Vector3
			x: (v1 dot: d1)
			y: (v2 dot: d2)
			z: (v3 dot: d3).
	center := m solve3x3: b.
	center ifNil:[^self privateMtfSphereFromP1: p1 p2: p2].
	d1 := center - p1.
	rad2 := d1 dot: d1.
	localPosition := center.
	radiusSquared := rad2.

]

{ #category : #'mini ball' }
TBoundSphere >> privateMtfSphereFromP1: p1 p2: p2 p3: p3 p4: p4 [
	| d1 d2 d3 v1 v2 v3 m b rad2 center |
	v1 := (p1 + p2). v1 *= 0.5.
	v2 := (p1 + p3). v2 *= 0.5.
	v3 := (p1 + p4). v3 *= 0.5.

	d1 := (p2 - p1).
	d2 := (p3 - p1).
	d3 := (p4 - p1).
	m := Matrix4x4 new.
	m
		a11: d1 x; a12: d1 y; a13: d1 z;
		a21: d2 x; a22: d2 y; a23: d2 z;
		a31: d3 x; a32: d3 y; a33: d3 z.
	b := Vector3
			x: (v1 dot: d1)
			y: (v2 dot: d2)
			z: (v3 dot: d3).
	center := m solve3x3: b.
	center ifNil:[^self privateMtfSphereFromP1: p1 p2: p2 p3: p3].
	d1 := center - p1.
	rad2 := d1 dot: d1.
	localPosition := center.
	radiusSquared := rad2.

]

{ #category : #access }
TBoundSphere >> radius [

	^ radius.
]

{ #category : #access }
TBoundSphere >> radius: rad [

	radius := rad.
	radiusSquared := rad*rad.
]

{ #category : #access }
TBoundSphere >> radiusSquared [

	^ radiusSquared.
]

{ #category : #collision }
TBoundSphere >> ray: framePtr tri: p1 tri: p2 tri: p3 [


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
		dd2 < 0  ifFalse:[  ^ nil		"***** p1 p2 p3 | *****" ] 
				ifTrue:[ 			"***** p1 p2 | p3 *****"
						pp1 := p1 + ((p3-p1) * (d1/(d1-d3))).
						pp2 := p2 + ((p3-p2) * (d2/(d2-d3))).]]
		ifTrue:[ 				"***** p1 | p2 *****"
			dd2 < 0  ifTrue:[ 		"***** p1 | p2 p3 *****" 
						pp1 := p1 + ((p2-p1) * (d1/(d1-d2))).
						pp2 := p1 + ((p3-p1) * (d1/(d1-d3))).] 
					ifFalse:[ 		"***** p1 p3 | p2 *****"
						pp1 := p1 + ((p2-p1) * (d1/(d1-d2))).
						pp2 := p3 + ((p2-p3) * (d3/(d3-d2))).].].
" At this point, the triangle is intersected by the x plane and we know where. If both points are on the same side of the y plane, we are done. "
	yPlane := framePtr row2.

	d1 := yPlane dot: pp1.
	d2 := yPlane dot: pp2.
" test if both points are on the same side of the y plane."
	d1 * d2 < 0 ifFalse:[ 
	 ^ nil ].
	pp1 := pp1 + ((pp2-pp1) * ( d1/ (d1-d2))).
	^ pp1.
	
	


	
]

{ #category : #render }
TBoundSphere >> render: ogl box: frm [

	children ifNotNil:[
		vertices ifNil: [ children do:[ :c | c render: ogl box: frm].].].
	self box ifNotNil:[frm render: ogl box: self box].

]

{ #category : #render }
TBoundSphere >> render: ogl box: frm depth: depth [

	children ifNotNil:[
		vertices ifNil: [ children do:[ :c | c render: ogl box: frm depth: depth-1. ].].].
	depth = 0 ifTrue:[ box ifNotNil:[
		frm render: ogl box: self box.].].
]

{ #category : #render }
TBoundSphere >> render: ogl frame: frm segments: segs [

	children ifNotNil:[
		vertices ifNil: [ children do:[ :c | c render: ogl frame: frm segments: segs. ].].].
	frm render: ogl sphere: self segments: segs.
]

{ #category : #render }
TBoundSphere >> renderSurface: ogl [

	| mid |
	children ifNotNil:[
		normal ifNil: [ children do:[ :c | c renderSurface: ogl. ].].].
	normal ifNotNil:[
	 		ogl glColor3fv: #(1.0 0 0)asFloatArray.
			ogl glBegin: GLLineStrip.
    
			ogl glVertex3fv:localPosition + (normal*offset) + normal.
			ogl glVertex3fv:localPosition + (normal * offset).
			ogl glVertex3fv:localPosition + (normal*offset) + (up*radius).
		mid := (up+side) normalized.
			ogl glVertex3fv:localPosition + (normal*offset) + (mid*radius).		
			ogl glVertex3fv:localPosition + (normal*offset) + (side*radius).
		mid := (side - up) normalized.
			ogl glVertex3fv:localPosition + (normal*offset) + (mid*radius).		
			ogl glVertex3fv:localPosition + (normal*offset) + (up*radius negated).
		mid :=( side+up)normalized negated.
			ogl glVertex3fv:localPosition + (normal*offset) + (mid*radius).		
			ogl glVertex3fv:localPosition + (normal*offset) + (side*radius negated).
		mid := (up-side)normalized.
			ogl glVertex3fv:localPosition + (normal*offset) + (mid*radius).		
			ogl glVertex3fv:localPosition + (normal*offset) + (up*radius).
		ogl glEnd.].

]

{ #category : #render }
TBoundSphere >> renderTriangles: ogl [


	| index triList v0 v1 v2 |
	vertices ifNil:[ children ifNotNil:[ children do:[:c |c renderTriangles:ogl.]]]
	ifNotNil:[
		index := 0.
		triList := children.
		[index < triList size] whileTrue:[
			v0 := vertices at: (triList at: (index := index+1))+1.
			v1 := vertices at: (triList at: (index := index+1))+1.
			v2 := vertices at: (triList at: (index := index+1))+1.
v0:=v0+(0@1@0).
v1:=v1+(0@1@0).
v2:=v2+(0@1@0).

			ogl
				glBegin: GLTriangles;
					glVertex3fv: v0;
					glVertex3fv: v1;
					glVertex3fv: v2;
				glEnd.
		].
	].

]

{ #category : #access }
TBoundSphere >> rigidBody [
	"Answer my associated rigid body"
	^frame rigidBody
]

{ #category : #access }
TBoundSphere >> scale: scale [ 
	self radius: radius * scale.
	self localPosition: self localPosition * scale.
	box ifNotNil: [ box scale: scale ].
	children
		ifNotNil: [children
				do: [:each | (each isMemberOf: TBoundSphere)
						ifTrue: [each scale: scale]]]
]

{ #category : #render }
TBoundSphere >> setMaxOffset: m verts: verts nabs: nabs face1: face1 face2: face2 face3: face3 [
   | ray t  |
		ray := self ray: m tri: localPosition - (verts at: 1+face1)
					tri: localPosition - (verts at: 1+face2)
					tri: localPosition - (verts at: 1+face3).
		
		ray ifNotNil:[ 
			nabs x > nabs y 
				ifTrue:[
					nabs x > nabs z 
						ifTrue: [t := ray x/normal x] 
						ifFalse: [ t := ray z/normal z]
					]
				ifFalse:[
					nabs y > nabs z 
						ifTrue:[t := ray y/normal y] 
						ifFalse:[t := ray z/normal z]
					].
			t abs > offset abs ifTrue: [ offset := t negated.]
		]

]

{ #category : #construct }
TBoundSphere >> splitBoxes: bx [

	| epsilon ratio boxes splitBoxes extent |
" Split along the axis where the ratio with the other axes is greater than 0.6. I am sure there is a more efficient number. Just don't know what it is."

"	ratio := 0.737."
	ratio := 0.6.
	extent := bx extent.

" Make sure we don't divide by zero. "
	epsilon := 0.000001.
	extent := extent max: (Vector3 x: epsilon y: epsilon z: epsilon).
	boxes := OrderedCollection new.
	boxes add: bx.

	(((extent x/extent y) > ratio) and:[(extent x/extent z) > ratio]) ifTrue:[ 
		splitBoxes := OrderedCollection new.
		boxes do:[:b | 
			splitBoxes add: b splitXMin.
			splitBoxes add: b splitXMax.
			].
		boxes := splitBoxes.
		].

	(((extent y/extent x) > ratio) and:[(extent y/extent z) > ratio]) ifTrue:[ 
		splitBoxes := OrderedCollection new.
		boxes do:[:b | 
			splitBoxes add: b splitYMin.
			splitBoxes add: b splitYMax.
			].
		boxes := splitBoxes.
		].

	(((extent z/extent x) > ratio) and:[(extent z/extent y) > ratio]) ifTrue:[ 
		splitBoxes := OrderedCollection new.
		boxes do:[:b | 
			splitBoxes add: b splitZMin.
			splitBoxes add: b splitZMax.
			].
		boxes := splitBoxes.
		].

	^ boxes.
]

{ #category : #access }
TBoundSphere >> sumFaces [
	| total |

" Returns the number of faces in the leaves."
	children ifNil:[^ 0].
	vertices ifTrue:[^children size/3].
	total := 0.
	children do:[:c | total := total + c sumFaces.].
	^total.
]

{ #category : #access }
TBoundSphere >> sumNodes [
	| total |

" Returns the total number of nodes in the tree."
	children ifNil:[^ 1].
	vertices ifNotNil:[^1].
	total := 1.
	children do:[:c | total := total + c sumNodes.].
	^total.
]

{ #category : #transform }
TBoundSphere >> transform: trans [

	trans ifNotNil:[
		globalPosition := trans localPointToGlobal: localPosition.] 
	ifNil: [globalPosition := localPosition.].

" As far as I can tell, we never need to transform the children boundSpheres.

	children ifNotNil:[
		leaf ifFalse:[
		children do:[:cs | cs transform: trans.].].]."

]

{ #category : #construct }
TBoundSphere >> union: sphere [

" We calculate the minimal sphere that contains both this sphere and the argument sphere."

" This needs to be performed in global coordinates."

	| vector length norm p1 p2 |
	sphere ifNil:[ ^ TBoundSphere localPosition: (self globalPosition) radius: (self radius).].

	vector := sphere globalPosition - self globalPosition.
	vector length = 0.0 ifTrue:[
		^ TBoundSphere localPosition: (self globalPosition) radius: (self radius max: sphere radius).
		].
	length := vector length.
	norm := vector/length.
	length + sphere radius > self radius ifTrue:[ p2 := norm * (length + sphere radius).] 
		ifFalse:[ ^ TBoundSphere localPosition: (self globalPosition) radius: (self radius).].
	length + self radius > sphere radius ifTrue:[ p1 := norm * (self radius) negated ] 
		ifFalse:[ ^ TBoundSphere localPosition: (sphere globalPosition) radius: (sphere radius).].

	length := ((p1-p2) length)/2.0.
	p1 := ((p1+p2)/2.0) + self globalPosition.
	^ TBoundSphere localPosition: p1 radius: length.

	

]

{ #category : #access }
TBoundSphere >> volume [
	^4.0 / 3.0 * Float pi * radius * radius * radius
]
