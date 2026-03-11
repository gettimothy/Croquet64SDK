"
TQuadTree

This is a spatial ""loose"" quadtree. It is used for fast visibility and collision detection.

A loose octree/quadtree is one where an object is contained in only one octree cell. This cell is smallest cell that can completely contain the object, and the one that contains the ""center"" of the object. In our case, the one that contains the center of the bound sphere. The object is allowed to overlap onto adjacent cells, thus when we test for collisions, we need to compare to the current cell and all of its adjacents. The advantage is significantly simpler and faster bookkeeping.

To use the TQuadTree just use the initialize method:

#initializeWithSpace: space frame: frame.

This will figure out the proper size of the quadtree from the elements inside of frame and it will place the TBoundSpheres into their proper slots. Then just add the TQuadTree to another frame, usually the TSpace, and you are done.

TRay tests only work if the TRay is a downRay.

The TQuadTree  is a hierarchical structure made up of smaller TQuadTrees. If a TQuadTree is empty, it's value is set to nil in its containing TQuadTree.
quadCenter - the center of this quad.
quadSize - the 2D x,z size of this  quad
quadCorner - the location of the corner
inBox - box containing the centers of objects in this quad
outbox -box containing the entire objects in this quad
radius - radius of the quad
center - center of the quad
spheres - collection of all the bound spheres in this quad
depth - maximum depth of quad tree
qtTL - quad tree Top Left 
qtTR - quad tree Top Right
qtBL - quad tree Bottom Left
qtBR - quad tree Bottom Right
boundSphere - bound sphere of the quad
quadOn - flag for rendering. If false, just render normally.
 
DAS
"
Class {
	#name : #TQuadTree,
	#superclass : #TFrame,
	#instVars : [
		'quadCenter',
		'quadSize',
		'quadCorner',
		'inBox',
		'outBox',
		'radius',
		'center',
		'spheres',
		'depth',
		'qtTL',
		'qtTR',
		'qtBL',
		'qtBR',
		'boundSphere',
		'quadOn',
		'inReinstall'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TQuadTree >> add: bdSph [

" Adds the boundSphere to the octree/quadtree."

	self add: bdSph depth: depth.
]

{ #category : #accessing }
TQuadTree >> add: bndSph depth: dpth [

" Adds the boundSphere to the octree/quadtree."

	| sphLoc |

	sphLoc := bndSph globalPosition.
	inBox growVertex: sphLoc.
	outBox := outBox unionBox: 
		(inBox unionSphere:bndSph globalPosition radius: bndSph radius).
	radius := outBox diagonal/2.0.
	center := outBox center.
"------ This is as deep as we go - add the sphere -------"
	dpth = 0 ifTrue:[ 
		self addSphere: bndSph.
 		^ true. 
		].

"------ Will the sphere fit into this quad? ------"
	bndSph radius > (quadSize/2.0) ifTrue:[ 
 		self addSphere: bndSph. 
		^ true.	
		].

"------ Then which quad should it go into? ------ "

	sphLoc x < center x ifTrue:[
		sphLoc z < center z ifTrue:[ 
			qtTL ifNil:[ qtTL :=TQuadTree new initializeWithCorner: quadCorner size: quadSize depth: depth.].
			^ qtTL add: bndSph depth: (dpth-1).
			].
		qtBL ifNil:[ 
			qtBL := TQuadTree new initializeWithCorner: (quadCorner+(Vector3 x:0 y:0 z:quadSize)) size: quadSize depth: depth.].
			^ qtBL add: bndSph depth: (dpth-1).
		].
	sphLoc z < center z ifTrue:[
		qtTR ifNil:[ 
			qtTR :=TQuadTree new initializeWithCorner: (quadCorner+(Vector3 x:quadSize y:0 z:0)) size: quadSize depth: depth.].
		^ qtTR add: bndSph depth: (dpth-1).
		].
	qtBR ifNil:[
		qtBR :=TQuadTree new initializeWithCorner: (quadCorner+(Vector3 x:quadSize y:0 z:quadSize)) size: quadSize depth: depth.].
	^ qtBR add: bndSph depth: (dpth-1).
	
]

{ #category : #accessing }
TQuadTree >> addSphere: bs [

	spheres ifNil:[spheres := OrderedCollection new.].
	spheres add: bs.

]

{ #category : #accessing }
TQuadTree >> boundSphere [

	^ boundSphere.
]

{ #category : #accessing }
TQuadTree >> doForPick: block [

	block value: self.

]

{ #category : #accessing }
TQuadTree >> globalTransformUpdate [

	self reinstall.
]

{ #category : #render }
TQuadTree >> hasAlpha [

	^ false.
]

{ #category : #initialize }
TQuadTree >> initialize [

	super initialize.
	inReinstall := false.
	quadOn := true.
	visible := false.

]

{ #category : #initialize }
TQuadTree >> initializeWithCorner: crnr size: sz depth: dpth [

	|  cornerMax |

	self initialize.
	quadSize := sz/2.0.
	quadCorner := crnr shallowCopy.
	quadCorner y: Float infinity.
	cornerMax := crnr + sz.
	cornerMax y: Float infinity negated.
	inBox := TBox new. "min: corner max:cornerMax."
	outBox := TBox new.
	quadCenter := quadCorner + (quadSize/2.0).
	radius := 0.
	self visible: false.
	depth := dpth.
	self quadOn: true.
	^self

]

{ #category : #initialize }
TQuadTree >> initializeWithFrame: frame [

	self initialize.
	self addChild: frame.
	self visible: false.
	self quadOn: true.
	^self
]

{ #category : #initialize }
TQuadTree >> initializeWithSpace: space frame: frame [

	space addChild: self.
	self addChild: frame.
	frameChildren do:[ :fc | fc frameChanged.].
	self reinstall.
]

{ #category : #accessing }
TQuadTree >> outBox [

	^ outBox.
]

{ #category : #render }
TQuadTree >> pickFloor: pointer [

	^ self quadPickFloor: pointer location: pointer framePosition.	


]

{ #category : #accessing }
TQuadTree >> quadOn [

	^ quadOn.
]

{ #category : #accessing }
TQuadTree >> quadOn: bool [

	"Turn the quadtree rendering on/off"
	quadOn := bool.
]

{ #category : #render }
TQuadTree >> quadPickFloor: pointer location: location [

	| d rval |
	
	(outBox pointOverBox: location) ifFalse:[^ false.].
	rval := false.
	spheres ifNotNil:[
		spheres do:[ : sp |
			sp frame isSolid ifTrue:[
				d := (sp globalPosition - pointer globalPosition) abs.
				( d x < sp radius and: [d z < sp radius]) ifTrue:[
					(pointer pickDownSphere: sp) ifTrue:[
						(pointer pointerPickFloor: sp frame) ifTrue:[rval := true].
						].
					].
				].
			].
		].
		
	qtTL ifNotNil:[(qtTL quadPickFloor: pointer location: location) ifTrue:[rval := true].].
	qtBL ifNotNil:[(qtBL quadPickFloor: pointer location: location) ifTrue:[rval := true].].
	qtTR ifNotNil:[(qtTR quadPickFloor: pointer location: location) ifTrue:[rval := true].].
	qtBR ifNotNil:[(qtBR quadPickFloor: pointer location: location) ifTrue:[rval := true].].
	^ rval.
]

{ #category : #initialize }
TQuadTree >> reinstall [

	| frame rad ext |
	inReinstall ifTrue:[^ self]. "don't recurse"
	inReinstall := true.
	frame := frameChildren at: 1.

	rad := frame octreeRadius.
	inBox := frame octreeBox.
	outBox := TBox new.
	quadCenter := inBox center.
	qtTL:= nil.
	qtTR:= nil.
	qtBL:= nil.
	qtBR:= nil.
	spheres := nil.
"----- size is 1/2 of the length of a quadtree side. -----"
	ext := inBox extent.
	quadSize := ext x > ext z ifTrue:[ ext x ] ifFalse:[ext z].
	"size := size > ext y ifTrue:[ size ] ifFalse:[ext y]. don't need for quadtrees"
	quadSize := quadSize/2.0.
	quadSize < rad ifTrue:[ quadSize := rad.].
	quadCorner := quadCenter - quadSize.
	radius := 0.0.
	depth := 5.
	self visible: false.

	frameChildren do:[ :fc |
			fc octreeSieve: self.].
	boundSphere := TBoundSphere localPosition: outBox center radius: outBox diagonal/2.0.
	boundSphere frame: self.

	inReinstall := false.
]

{ #category : #render }
TQuadTree >> renderAlpha: ogl [
"	| mat |

	ogl glDisable: GLCullFace.
	mat := TMaterial initialize: cWorld.
	mat ambientColor: #(0.7  0.2 0.1 0.3)asFloatArray.
	mat diffuseColor: #(0.7  0.2 0.1 0.3)asFloatArray.
	mat enable: ogl.
	ogl renderBox: box.
	qtTL ifNotNil:[ qtTL renderAlpha: ogl.].
	qtTR ifNotNil:[ qtTR renderAlpha: ogl.].
	qtBL ifNotNil:[ qtBL renderAlpha: ogl.].
	qtBR ifNotNil:[ qtBR renderAlpha: ogl.].
	ogl setCull."
]

{ #category : #render }
TQuadTree >> renderFrame: ogl [
	| count |

	false ifFalse:[^ super renderFrame: ogl]. "Traditional rendering method - used for testing and picking"
	" something of a problem - Quadtrees do not lend themselves to standard picking using this method."

	ogl pushMatrix.
	count := self renderTree: ogl root: self root.
	ogl popMatrix.
"------ This is just test code to see where the quads really are. ------"
"	self alpha ifTrue: [ 
		space addAlpha: 
		(TRenderAlpha object: self 
			transform: space currentTransform clone
			distance: (ogl activeCamera globalPosition - space currentTranslation ) squaredLength
			parent: space currentParent).]."

	^ count.

]

{ #category : #render }
TQuadTree >> renderFrame: ogl parent: parent root: root [
	| count |
	quadOn ifFalse:[^ super renderFrame: ogl parent: parent root: root.]. "Traditional rendering method - used for testing and picking"
	" something of a problem - Quadtrees do not lend themselves to standard picking using this method."

	ogl pushMatrix.
	count := self renderTree: ogl root: root.
	ogl popMatrix.
"------ This is just test code to see where the quads really are. ------"
"	self alpha ifTrue: [ 
		space addAlpha: 
		(TRenderAlpha object: self 
			transform: space currentTransform clone
			distance: (ogl activeCamera globalPosition - space currentTranslation ) squaredLength
			parent: space currentParent).]."

	^ count.

]

{ #category : #render }
TQuadTree >> renderTree: ogl root: root [
	| count globalTrans ac |
	ac := ogl camera.
	count := 0.
	"is this inside the viewing pyramid?"
	(ac testSphere: center radius: radius) ifTrue:[
		spheres ifNotNil:[
			spheres do:[:sp | 
				(ac testBounds: sp) ifTrue:[
					ogl pushMatrix.
					ogl glMultMatrixf: sp frame globalTransform transposed.
					sp frame render: ogl. 
					count := count + 1.
					sp frame hasAlpha ifTrue: [ 
						globalTrans := Matrix4x4 new.
						ogl glGetFloatv: GLModelviewMatrix with: globalTrans.
						root addAlphaObject: sp frame 
							transform: globalTrans
							distance: (ac globalPosition - 
								sp globalPosition) squaredLength
							parent: sp frame parent
							transparency: ogl transparency.
						].
					ogl popMatrix.
					].
				].
			].
		qtTL ifNotNil:[ count := count + (qtTL renderTree: ogl root: root).].
		qtTR ifNotNil:[ count := count + (qtTR renderTree: ogl root: root).].
		qtBL ifNotNil:[ count := count + (qtBL renderTree: ogl root: root).].
		qtBR ifNotNil:[ count := count + (qtBR renderTree: ogl root: root).].
		].
	^ count.


]

{ #category : #accessing }
TQuadTree >> size [

	| ttl |
	ttl := 0.
	ttl := spheres ifNil:[0] ifNotNil:[spheres size].
	ttl := ttl + (qtTL ifNil:[0] ifNotNil:[qtTL size]).
	ttl := ttl + (qtTR ifNil:[0] ifNotNil:[qtTR size]).
	ttl := ttl + (qtBL ifNil:[0] ifNotNil:[qtBL size]).
	ttl := ttl + (qtBR ifNil:[0] ifNotNil:[qtBR size]).

	^ ttl.
]
