"
TWindowFrame is the outside control frame for the TWindow class. 
"
Class {
	#name : #TWindowFrame,
	#superclass : #TUpdatingMesh,
	#instVars : [
		'segments',
		'radius',
		'extent',
		'frontNorm',
		'frameOn',
		'hiliteSection',
		'materialHilite',
		'doInside'
	],
	#category : #'Croquet-Window'
}

{ #category : #accessing }
TWindowFrame >> boundsChanged [
	super boundsChanged.
	
	"I'm not sure of the intended semantics of 'frameChanged'... TPrimitive set it in #boundsChanged, and I've decided to do the same here (it fixes a bug)."
	self flag: #jcg.
	frameChanged := true.
	changed := true.
]

{ #category : #accessing }
TWindowFrame >> colorize: col [

	self material ifNil: [self material: TMaterial new].
	self material
				ambientColor: col;
				diffuseColor: col.
]

{ #category : #accessing }
TWindowFrame >> doInside: bool [

	doInside := bool.
	self boundsChanged.
]

{ #category : #accessing }
TWindowFrame >> extent [

	^ extent.
]

{ #category : #accessing }
TWindowFrame >> extent: ext [

	extent := ext.
	self boundsChanged.

]

{ #category : #accessing }
TWindowFrame >> extentX: x y: y [

	extent x: x y: y.
	self boundsChanged.

]

{ #category : #accessing }
TWindowFrame >> frameBox [

	| extent2 |
	extent2 := extent/2.0.
	^TBox origin: (extent2 x + radius) negated @ (extent2 y + radius) negated @ radius negated corner: (extent2 x + radius) @ (extent2 y + radius) @ radius.
]

{ #category : #accessing }
TWindowFrame >> frameOn [
	
	^ frameOn.
]

{ #category : #accessing }
TWindowFrame >> frameOn: bool [
	
	frameOn := bool.
]

{ #category : #accessing }
TWindowFrame >> frontNorm [

	^ frontNorm.
]

{ #category : #accessing }
TWindowFrame >> hiliteSection [
	^ hiliteSection.
]

{ #category : #accessing }
TWindowFrame >> hiliteSection: hval [
	hiliteSection = hval ifTrue:[^self].
	hiliteSection := hval.
	hiliteSection ifNotNil: [materialHilite texture uvOffset: hiliteSection@0].
]

{ #category : #initialize }
TWindowFrame >> initBounds [
	boundSphere := TBoundSphere localPosition: Vector3 new radius: radius + (extent r / 2).
	boundSphere frame: self.

]

{ #category : #initialize }
TWindowFrame >> initialize [

	super initialize.
	mode := GLTriangleStrip.
	materialList := Array with: TMaterial new.
	self 
		normalColor: (Color r: 0.5 g: 0.7 b: 0.9 alpha: 0.7)
		highlightColor: (Color r: 1.0 g: 1.0 b: 0.2 alpha: 1.0).

	segments := 3. " number of segments/corner"
	radius := 0.25. " also 1/2 the width of the slab"
	extent := 4@4. " x-y extent of the slab."
	frontNorm := 0@0@1.
	self objectName: 'windowFrame'.
	doInside := false.
	hiliteSection := nil.

]

{ #category : #accessing }
TWindowFrame >> isSolid [

	^ false.
]

{ #category : #accessing }
TWindowFrame >> materialHilite: mat [
	materialHilite := mat
]

{ #category : #initialize }
TWindowFrame >> normalColor: normalColor highlightColor: highlightColor [
	"Generate a 1-D texture (actually 2-D since that's what Croquet handles, but it's only one pixel high) that is used for the highlight upon mouseOver.  The texture will given a UV offset depending on what part of the frame is to be highlighted."
	| sixteenthWidth halfWidth width form mixedColor tex |
	sixteenthWidth := 16.
	halfWidth := sixteenthWidth * 8.
	width := halfWidth * 2.

	form := Form extent: width@1 depth: 32.
	
	1 to: sixteenthWidth do: 
		[:i |
		mixedColor := highlightColor 
						alphaMixed: (sixteenthWidth-i+1) / sixteenthWidth
						with: normalColor.
		form colorAt: (halfWidth+i-1)@0 put: mixedColor.
		form colorAt: (halfWidth-i)@0 put: mixedColor].
	1 to: halfWidth - sixteenthWidth do:
		[:i |
		form colorAt: (i-1)@0 put: normalColor.
		form colorAt: (width-i)@0 put: normalColor].

	tex := TTexture new initializeWithForm: form mipmap: true shrinkFit: false.
	materialHilite := TMaterial new.
	materialHilite 
		transparency: 0.9;
		fullBright: true;
		texture: tex.

]

{ #category : #render }
TWindowFrame >> pick: pointer [

	| dx dy dxn dyn rs sel |

	rs := radius * radius.
	dx := extent x/2.0.
	dy := extent y/2.0.
	dxn := dx negated.
	dyn := dy negated.
	sel := pointer copiedSelection.

" Top "
	(pointer pickRightCylinderFrom: (Vector3 x: dxn y: dy z: 0) to:
							    (Vector3 x: dx y: dy z: 0) radius: radius) ifTrue:
		[
		pointer selectedPoint y< dy ifTrue:[ 
			pointer selected: sel.
			(pointer pickQuad: (Vector3 x:0 y: -1 z: 0) 
				q1: (Vector3 x:dx negated y: dy z: radius)
				q2: (Vector3 x:dx y: dy z: radius)
				q3: (Vector3 x:dx y: dy z: radius negated)
				q4: (Vector3 x: dx negated y: dy z: radius negated)) ifTrue:[
					pointer selectedIndex: 0.0.
					^ true.].]
		ifFalse:[
			pointer selectedIndex: 0.0.
			^ true.].].
" Bottom "
	(pointer pickRightCylinderFrom: (Vector3 x: dxn y: dyn z: 0) to:
							    (Vector3 x: dx y: dyn z: 0) radius: radius) ifTrue:
		[
		pointer selectedPoint y> (dy negated) ifTrue:[ 
			pointer selected: sel.
			(pointer pickQuad: (Vector3 x:0 y: 1 z: 0) 
				q1: (Vector3 x:dx negated y: dy negated z: radius)
				q2: (Vector3 x:dx y: dy negated z: radius)
				q3: (Vector3 x:dx y: dy negated z: radius negated)
				q4: (Vector3 x: dx negated y: dy negated z: radius negated)) ifTrue:[
					pointer selectedIndex: 0.5.
					^ true.].]
		ifFalse:[
			pointer selectedIndex: 0.5.
			^ true.].].
" Left "
	(pointer pickRightCylinderFrom: (Vector3 x: dxn y: dy z: 0) to:
							    (Vector3 x: dxn y: dyn z: 0) radius: radius) ifTrue:
		[
		pointer selectedPoint x> (dx negated) ifTrue:[ 
			pointer selected: sel.
			(pointer pickQuad: (Vector3 x:1 y: 0 z: 0) 
				q1: (Vector3 x:dx negated y: dy negated z: radius)
				q2: (Vector3 x:dx negated y: dy negated z: radius negated)
				q3: (Vector3 x:dx negated y: dy  z: radius negated)
				q4: (Vector3 x: dx negated y: dy  z: radius )) ifTrue:[
					pointer selectedIndex: 0.75.
					^ true.].]
		ifFalse:[
		pointer selectedIndex: 0.75.
		^ true.].].

" Right "
	(pointer pickRightCylinderFrom: (Vector3 x: dx y: dy z: 0) to:
							    (Vector3 x: dx y: dyn z: 0) radius: radius) ifTrue:
		[
		pointer selectedPoint x< dx ifTrue:[ 
			pointer selected: sel.
			(pointer pickQuad: (Vector3 x:-1 y: 0 z: 0) 
				q1: (Vector3 x:dx  y: dy negated z: radius)
				q2: (Vector3 x:dx  y: dy negated z: radius negated)
				q3: (Vector3 x:dx  y: dy  z: radius negated)
				q4: (Vector3 x: dx  y: dy  z: radius )) ifTrue:[
					pointer selectedIndex: 0.25.
					^ true.].]
		ifFalse:[
		pointer selectedIndex: 0.25.
		^ true.].].

" Top Left"
	(pointer pickSphere: (Vector3 x: dxn y: dy z: 0) radiusSquared: rs) ifTrue:
		[pointer selectedIndex: 0.875.
		^ true.].
" Top Right"
	(pointer pickSphere: (Vector3 x: dx y: dy z: 0) radiusSquared: rs) ifTrue:
		[pointer selectedIndex: 0.125.
		^ true.].
"Bottom Right"
	(pointer pickSphere: (Vector3 x: dx y: dyn z: 0) radiusSquared: rs) ifTrue:
		[pointer selectedIndex: 0.375.
		^ true.].
"Bottom Left"
	(pointer pickSphere: (Vector3 x: dxn y: dyn z: 0) radiusSquared: rs) ifTrue:
		[pointer selectedIndex: 0.625.
		^ true.].
	
	^ false.
]

{ #category : #accessing }
TWindowFrame >> radius [
	
	^ radius
]

{ #category : #accessing }
TWindowFrame >> radius: rad [

	radius := rad.
	self boundsChanged.
]

{ #category : #accessing }
TWindowFrame >> scale: scale [

	extent := extent * scale.
	radius := radius * scale.
]

{ #category : #accessing }
TWindowFrame >> segments [
	
	^ segments.
]

{ #category : #accessing }
TWindowFrame >> segments: sg [
	
	segments := sg.
]

{ #category : #initialize }
TWindowFrame >> updateMesh [
	| ringSin ringCos segs halfSegs pi2 ax vert norm texCoord dx dy count savedVert savedNorm savedTexCoord stream rowCount totalCount |

	vert := Vector3 new.
	norm := Vector3 new.
	texCoord := Vector2 new.
	segs := 4 * segments.
	halfSegs := 2 * segments.
	ringSin := FloatArray ofSize: segs+1.
	ringCos := FloatArray ofSize: segs+1.
	pi2 := Float pi * 2.0.

	"Calculate the number of vertices in a 'row', and the total number of vertices."
	rowCount := 4*(segments+1) + 5.
	totalCount := (halfSegs+1)*rowCount.
	vertexBuffer := Vector3Array ofSize: totalCount.
	normalBuffer := Vector3Array ofSize: totalCount.
	texCoordBuffer := Vector2Array ofSize: totalCount.

	1 to: segs do: [:index |
		ax := ((index-1) * pi2) / segs.
		ringSin at: index put: ax sin.
		ringCos at: index put: ax cos.].

	ringSin at: segs+1 put: (ringSin at: 1).
	ringCos at: segs+1 put: (ringCos at: 1).
	dx := extent x/2.0.
	dy := extent y/2.0.
	count := 0.

	count := 1.

	1 to: halfSegs+1 do:[ :iv |
" ---- top right ---- "
		1 to: segments+1 do:
			[:ih |
			norm
				x: (ringSin at: iv) * (ringSin at: ih)
				y: (ringSin at: iv) * (ringCos at: ih)
				z: (ringCos at: iv).
			texCoord u: 0.5 - 0.125 v: 0.0.
			vert := norm * radius.
			vert x: vert x + dx.
			vert y: vert y + dy.
			vertexBuffer at: count put: vert.
			normalBuffer at: count put: norm.
			texCoordBuffer at: count put: texCoord.
			count := count + 1.

			"Need to repeat the first one at the end."
			ih = 1 ifTrue:
				[savedVert := vert copy. 
				savedNorm := norm copy. 
				savedTexCoord := texCoord copy].
			].
		vert y: 0.
		texCoord u: 0.5 - 0.25 v: 0.0.
		vertexBuffer at: count put: vert.
		normalBuffer at: count put: norm.
		texCoordBuffer at: count put: texCoord.
		count := count + 1.

" ---- bottom right ----- "
		segments+1 to: (2*segments)+1 do:
			[:ih |
			norm
				x: (ringSin at: iv) * (ringSin at: ih)
				y: (ringSin at: iv) * (ringCos at: ih)
				z: (ringCos at: iv).
			texCoord u: 0.5 - 0.375 v: 0.0.
			vert := norm * radius.
			vert x: vert x + dx.
			vert y: vert y - dy.
			vertexBuffer at: count put: vert.
			normalBuffer at: count put: norm.
			texCoordBuffer at: count put: texCoord.
			count := count + 1.
			].
		vert x: 0.
		texCoord u: 0.5 - 0.5 v: 0.
		vertexBuffer at: count put: vert.
		normalBuffer at: count put: norm.
		texCoordBuffer at: count put: texCoord.
		count := count + 1.

" ---- bottom left ---- "
		(2*segments)+1 to: (3*segments)+1 do:
			[:ih |
			norm 
				x: (ringSin at: iv) * (ringSin at: ih)
				y: (ringSin at: iv) * (ringCos at: ih)
				z: (ringCos at: iv).
			texCoord u: 0.5 - 0.625 v: 0.0.
			vert := norm * radius.
			vert x: vert x - dx.
			vert y: vert y-  dy.
			vertexBuffer at: count put: vert.
			normalBuffer at: count put: norm.
			texCoordBuffer at: count put: texCoord.
			count := count + 1.
			].
		vert y: 0.
		texCoord u: 0.5 - 0.75 v: 0.
		vertexBuffer at: count put: vert.
		normalBuffer at: count put: norm.
		texCoordBuffer at: count put: texCoord.
		count := count + 1.

" ---- top left ----- "
		(3*segments)+1 to: (4*segments)+1 do:
			[:ih |
			norm 
				x: (ringSin at: iv) * (ringSin at: ih)
				y: (ringSin at: iv) * (ringCos at: ih)
				z: (ringCos at: iv).		
			texCoord u: 0.5 - 0.875 v: 0.0.
			vert := norm * radius.
			vert x: vert x - dx.
			vert y: vert y +  dy.
			vertexBuffer at: count put: vert.
			normalBuffer at: count put: norm.
			texCoordBuffer at: count put: texCoord.
			count := count + 1.
			].
		vert x: 0.
		texCoord u: 0.5 - 1.0 v: 0.
		vertexBuffer at: count put: vert.
		normalBuffer at: count put: norm.
		texCoordBuffer at: count put: texCoord.
		count := count + 1.

		savedTexCoord u: 0.5 - 1.125 v: 0.
		vertexBuffer at: count put: savedVert.
		normalBuffer at: count put: savedNorm.
		texCoordBuffer at: count put: savedTexCoord.
		count := count + 1.
	].

	(count-1) = 	(totalCount) ifFalse: [self error: 'I Miscalculated the number of vertices!!'].

	"Compute face groups."
	faceGroups := OrderedCollection new.
	0 to: halfSegs-1 do: 
		[:iv |
		faceGroups add: 1.	"material index"
		stream := WriteStream on: IntegerArray new.
		0 to: rowCount-1 do: [:ih | stream
									nextPut: ((iv+1)*rowCount) + ih;
									nextPut: (iv*rowCount) + ih].
		faceGroups add: stream contents].
	self faceGroups: faceGroups.
		
	"doInside ifTrue:[self glRenderInside: ogl x: dx y: dy.]."

	changed := false.


	

]
