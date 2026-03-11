"
TMesh
Almost all simple arrays are 0 based when indexed by other arrays. Not the materialList.

materialList - this is an OrderedCollection of materials that are used in the mesh. This is what the first element of the faceGroups refers to. This must always be a list.
alias - you can ignore this for now. It is important when we start doing mesh based transforms, because it tells you where the aliased vertices are.
vertices - 0 index based list of 3D vertices.
vtxNormals - the normal 3D vector for the given vertex.
alpha - checks the materials referenced by the facegroups for alpha values. Calculated for you based upon the materialList.
opaque  - same as alpha, but inverted.
textureUV - the 2D u,v coordinates of the texture at the associated vertex.
faceGroups - an array of materialList index (indexing starting at 1), and vertex face index arrays (index starting at 0). These are simply interleaved. 
boundsChanged - calculated for you at construction time. 
boundSphere - calculated for you.
boundsDepth - part of construction and used to determine the depth of the hierarchy.
boundMaterial - only used if you need to see the bound spheres or bound cubes.

These are the analogs to the equivalent TPrimitives. There are two sets because a TMesh may have some materials that have alpha components and some that don't. These are rendered at different times, so they need separate display lists.

materialList - the list of materials used by the different face sets
vertices - the vertices of the mesh
alias - aliased vertex sets
vtxNormals - normals at each vertex
textureUV - the texture uv location at each vertex
faceGroups - collection of face groups (a face group is an ordered list of indices into the vertex arrays)
alpha - flag indicates if this mesh has any alpha values
opaque - flag indicates if mesh has no alpha values
boundsChanged - indicates the boundaries of the mesh have changed
boundSphere - the bounding sphere of the mesh, typically a hierarchy
boundsDepth - depth of the bound sphere hierarchy
boundMaterial - material to render the bound spheres with
cachingEnabled - currently not used, but specifies the OpenGL caching
cachingAlphaEnabled - """"

DAS
"
Class {
	#name : #TMesh,
	#superclass : #TFrame,
	#instVars : [
		'materialList',
		'alias',
		'faceGroups',
		'faceBuffers',
		'vertexBuffer',
		'normalBuffer',
		'colorBuffer',
		'texCoordBuffer',
		'indexBuffer',
		'alpha',
		'opaque',
		'boundsChanged',
		'boundSphere',
		'boundsDepth',
		'boundMaterial',
		'mode',
		'rigidBody'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Objects'
}

{ #category : #'instance creation' }
TMesh class >> initializeWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml [ 

	"self deprecatedExplanation: 'Use #triMeshWithVertices:... or #quadMeshWithVertices:...'."
	^ self 
		triMeshWithVertices: v 
		alias: a 
		norms: n 
		textureUV: tuv 
		faceGroups: fg 
		material: ml 
]

{ #category : #'instance creation' }
TMesh class >> pointCloudWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml [ 
	
	^ super new 
			initializeWithVertices: v 
			alias: a 
			norms: n 
			textureUV: tuv 
			faceGroups: fg 
			material: ml 
			mode: GLPoints 


	
]

{ #category : #'instance creation' }
TMesh class >> quadMeshWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml [ 
	
	^ super new 
			initializeWithVertices: v
			alias: a 
			norms: n 
			textureUV: tuv 
			faceGroups: fg 
			material: ml 
			mode: GLQuads 


	
]

{ #category : #'instance creation' }
TMesh class >> triMeshWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml [ 
	
	^ super new 
			initializeWithVertices: v 
			alias: a 
			norms: n 
			textureUV: tuv 
			faceGroups: fg 
			material: ml 
			mode: GLTriangles 


	
]

{ #category : #'instance creation' }
TMesh class >> triStripsWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml [ 
	
	^ super new 
			initializeWithVertices: v 
			alias: a 
			norms: n 
			textureUV: tuv 
			faceGroups: fg 
			material: ml 
			mode: GLTriangleStrip 


	
]

{ #category : #accessing }
TMesh >> boundMaterial: bm [

	boundMaterial:= bm.
	self checkAlpha.
]

{ #category : #render }
TMesh >> boundSphere [

	boundsChanged ifTrue:[
		self initBounds. 
		boundsChanged := false.
		].
	^ boundSphere.
]

{ #category : #accessing }
TMesh >> boundsChanged [
	boundsChanged := true.
]

{ #category : #accessing }
TMesh >> boundsDepth [

	^ boundsDepth.

]

{ #category : #accessing }
TMesh >> boundsDepth: depth [

	boundsDepth := depth.
	frameChildren ifNotNil:[ frameChildren do:[ :fc | fc boundsDepth: depth].].
	self boundsChanged.

]

{ #category : #initialize }
TMesh >> checkAlpha [

	opaque := false.
	alpha := false.
	1 to: faceGroups size by: 2 do:[:i |
		((materialList at:(faceGroups at: i)) hasAlpha) ifTrue: [ self setAlpha: true. ] ifFalse:[ self opaque: true.].
		].
	boundMaterial ifNotNil:[self setAlpha: true].
]

{ #category : #accessing }
TMesh >> collapse [
"Forces all frames to identity transform while retaining translation, and pushes the previous transform to the frame children. This is used primarily for meshes and their supporting groups."
	| orient verts norms |

	orient := self orientation.
	(verts := self vertices) withIndexDo: [:v :ind |
		verts at: ind put: (orient localPointToGlobal: v)].
	(norms := self normals) withIndexDo: [:n :ind |
		norms at: ind put: (orient localPointToGlobal: n)].
	super collapse

]

{ #category : #collision }
TMesh >> collideFloor: floor [

	(self boundSphere globalPosition y)-floor > boundSphere radius ifTrue:[ ^ nil ].

	^ boundSphere collideFloor: floor transform: self globalTransform.
]

{ #category : #collision }
TMesh >> collidePlane: normal offset: offset [

	| tNormal tOffset |

" Simple test in world coordinates:"
	(boundSphere globalPosition dot: normal)-offset > boundSphere radius ifTrue:[ ^ nil ].

"Put the global coordinates of the plane into the local coordinate frame."
	tNormal := self globalOrientation orthoNormInverse localPointToGlobal: normal.
	tOffset := (tNormal dot: (self globalTransform orthoNormInverse localPointToGlobal: (normal*offset))).

	^ boundSphere collidePlane: tNormal offset: tOffset.
]

{ #category : #accessing }
TMesh >> colorize: col [

	self materialList do:[ :ml |
		ml colorize: col.
		ml textureMode: GLModulate.
	].
	self checkAlpha.
	frameChildren ifNotNil:[frameChildren do:[ :fc | fc colorize: col].].
]

{ #category : #accessing }
TMesh >> colors [
	^colorBuffer
]

{ #category : #accessing }
TMesh >> colors: colorArray [
	colorBuffer := colorArray.
]

{ #category : #accessing }
TMesh >> cullFace: bool [

	super fullBright: bool.
	materialList ifNotNil:[ materialList do:[ :ml | ml cullFace: bool]].
]

{ #category : #initialize }
TMesh >> faceGroups [

	^ faceGroups.

]

{ #category : #initialize }
TMesh >> faceGroups: fg [

	faceGroups := fg.
	faceBuffers := ((2 to: fg size by: 2) collect: [:ind | (fg at: ind)]).
]

{ #category : #accessing }
TMesh >> faceGroupsDo: aBlock [
	1 to: faceGroups size by: 2 do:[ :i | aBlock value: (faceGroups at: i+1)].
]

{ #category : #accessing }
TMesh >> forceGlobalToLocal [

"This is used by TMesh where we assume that the imported vertices are pre-transformed and we want to put them back into their untransformed state. Only TMesh will probably need this, but TMeshes can have TGroups which don't know what to do."
	| invMat invOrient verts norms |

	frameChildren ifNotNil:[ frameChildren do:[ :fc | fc forceGlobalToLocal.]].
	invMat := self localTransform orthoNormInverse.
	invOrient := self orientation orthoNormInverse.
	(verts := self vertices) withIndexDo: [:v :ind |
		verts at: ind put: (invMat localPointToGlobal: v)].
	(norms := self normals) withIndexDo: [:n :ind |
		norms at: ind put: (invOrient localPointToGlobal: n)].
	frameParent ifNotNil:[
		self localTransform: (
			frameParent localTransform orthoNormInverse composeWith: self localTransform).
		].

]

{ #category : #accessing }
TMesh >> frameBox [
	"Answer the local bounding box of this frame"
	boundsChanged ifTrue:[self initBounds].
	boundSphere ifNil:[^super frameBox].
	^boundSphere box ifNil:[super frameBox]
]

{ #category : #accessing }
TMesh >> fullBright: bool [

	super fullBright: bool.
	materialList ifNotNil:[ materialList do:[ :ml | ml fullBright: bool]].
]

{ #category : #render }
TMesh >> hasAlpha [

	^ alpha.
]

{ #category : #render }
TMesh >> hasOpaque [

	^ opaque.
]

{ #category : #initialize }
TMesh >> initBounds [

	boundsDepth = 0 
		ifTrue:[boundSphere := TBoundSphere mtfBall: self vertices. ]
		ifFalse:[
			faceGroups size = 2 
				ifTrue:[	
					boundSphere := TBoundSphere 
											calcTree: self vertices 
											faces: (faceGroups at: 2) 
											depth: boundsDepth. ] 
				ifFalse:[
					boundSphere := TBoundSphere mtfBall: self vertices.
					1 to: faceGroups size by: 2 do:[ :i || child |
						child := TBoundSphere 
										calcTree: self vertices 
										faces: (faceGroups at: i+1) 
										depth: boundsDepth-1.
						boundSphere addChild: child.].
			].].
	boundSphere frame: self.
	boundsChanged := false.
]

{ #category : #initialize }
TMesh >> initializeWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml [ 
	^self initializeWithVertices: v 
			alias: a 
			norms: n 
			textureUV: tuv 
			faceGroups: fg 
			material: ml 
			mode: GLTriangles 

]

{ #category : #initialize }
TMesh >> initializeWithVertices: v alias: a norms: n textureUV: tuv faceGroups: fg material: ml mode: md [ 
	| mat |
	alias := a.
	mode := md.
	self 
		vertices: v;
		normals: n;
		texCoords: tuv;
		faceGroups: fg.
	alpha := false.
	opaque := false.
	mat := ml.
	mat ifNil:[ 
		mat := TMaterial new.
		mat ambientColor: #(1.0 0.2 0.2 0.5).
		mat diffuseColor: #(1.0 0.2 0.2 0.5).
	].
	mat subMaterialList ifNotNil:[ materialList := mat subMaterialList. ]
	ifNil:[
		materialList := OrderedCollection new.
		materialList add: mat.
		1 to: faceGroups size by: 2 do:[ :i |
			faceGroups at: i put: 1. 
		].
	].

	1 to: faceGroups size by: 2 do:[:i |
		faceGroups at: i put: 1+(((faceGroups at: i)-1)\\materialList size).
		((materialList at:(faceGroups at: i)) hasAlpha) 
			ifTrue:[self setAlpha: true] 
			ifFalse:[ self setOpaque: true].
	].
	self optimizeFaceGroups.

	boundsDepth := 2. "must always be a mimimum of 1 - the top sphere, and at least one recursion."
	self boundsChanged.
	^self

]

{ #category : #testing }
TMesh >> isMesh [

	^ true.
]

{ #category : #accessing }
TMesh >> material [
	^materialList first
]

{ #category : #accessing }
TMesh >> material: aMaterial [
	materialList at: 1 put: aMaterial.
	self checkAlpha.
]

{ #category : #accessing }
TMesh >> materialList [

	^ materialList.
]

{ #category : #accessing }
TMesh >> materialList: ml [

	materialList := ml.
	self checkAlpha.
]

{ #category : #accessing }
TMesh >> mode [

	^ mode.
]

{ #category : #accessing }
TMesh >> modeName [
	mode = GLPoints ifTrue:[^ #GLPoint].
	mode = GLQuads ifTrue:[^ #GLQuads].
	mode = GLTriangles ifTrue:[^ #GLTriangles].
	mode = GLTriangleStrip ifTrue:[^ #GLTriangleStrip].
]

{ #category : #accessing }
TMesh >> normals [
	^normalBuffer
]

{ #category : #accessing }
TMesh >> normals: normalArray [
	normalBuffer := normalArray.
]

{ #category : #accessing }
TMesh >> opaque [

	^ opaque.
]

{ #category : #accessing }
TMesh >> opaque: bool [

	opaque := bool.
]

{ #category : #initialize }
TMesh >> optimizeFaceGroups [
	"Optimize the face groups to minimize state changes"
	| matList faces index |
	matList := IdentityDictionary new.
	1 to: faceGroups size by: 2 do:[:i|
		index := faceGroups at: i.
		faces := faceGroups at: i+1.
		matList at: index put: ((matList at: index ifAbsent:[#()]) copyWith: faces).
	].
	index := 0.
	matList keysAndValuesDo:[:mIndex :fList|
		fList do:[:fGroup|
			faceGroups at: (index := index+1) put: mIndex.
			faceGroups at: (index := index+1) put: fGroup.
		].
	].
	faceBuffers := ((2 to: faceGroups size by: 2) collect: [:ind | (faceGroups at: ind)]).
]

{ #category : #accessing }
TMesh >> pick: pointer [

" We are here because we already picked the top level boundSphere, so we know that is true. Now what we need to test against the hierarchy, which will return a list of faces if true - otherwise, it will return nil."

	^ boundSphere pickChildren: pointer.
]

{ #category : #copying }
TMesh >> postCopy [

	super postCopy.
	materialList ifNotNil:[
		materialList := materialList collect:[:mat| mat copy].
	].
	self vertices: self vertices copy.
	self boundsChanged.
	^ self.
]

{ #category : #render }
TMesh >> render: ogl [

	^self renderPrimitive: ogl alpha: false.

]

{ #category : #render }
TMesh >> renderAlpha: ogl [

	self renderPrimitive: ogl alpha: true.
	boundMaterial ifNotNil:[
		boundMaterial enable:ogl.
		boundSphere renderTriangles: ogl.
		boundMaterial disable: ogl
	].

]

{ #category : #render }
TMesh >> renderPrimitive: ogl alpha: alphaPass [
	| lastMat nextMat |
	lastMat := nil.

	ogl beginVertices: self vertices normals: self normals colors: self colors texCoords: self texCoords.

	1 to: faceGroups size by: 2 do:[ :i |
		nextMat := materialList at: (faceGroups at: i).
		nextMat hasAlpha = alphaPass ifTrue:[
			nextMat == lastMat ifFalse:[
				lastMat ifNotNil:[lastMat disable: ogl].
				nextMat enable: ogl.
				lastMat := nextMat.
			].
			ogl drawIndexed: mode faces: (faceBuffers at: i+1//2).
		].
	].
	lastMat ifNotNil:[lastMat disable: ogl].
	ogl end.

"	boundSphere renderBox: self."
]

{ #category : #accessing }
TMesh >> rigidBody [
	"Answer my associated rigid body"
	^rigidBody
]

{ #category : #accessing }
TMesh >> rigidBody: aBody [
	"Set my associated rigid body"
	rigidBody := aBody
]

{ #category : #accessing }
TMesh >> scale: scale [
	super scale: scale.
	scale isNumber ifTrue:[
		vertexBuffer *= scale.
		self scaleBounds: scale.
	] ifFalse:[
		1 to: vertexBuffer size do:[:i | vertexBuffer at: i put:((vertexBuffer at:i)*scale).].
		self boundsChanged.
	].
]

{ #category : #accessing }
TMesh >> scaleBounds: scale [

	boundSphere ifNil: [self boundsChanged. ^ self].
	boundSphere scale: scale.

]

{ #category : #accessing }
TMesh >> setAlpha: bool [

	alpha := bool.
]

{ #category : #accessing }
TMesh >> setOpaque: bool [

	opaque := bool.
]

{ #category : #accessing }
TMesh >> texCoords [
	^texCoordBuffer
]

{ #category : #accessing }
TMesh >> texCoords: texCoordArray [
	texCoordBuffer := texCoordArray.
]

{ #category : #accessing }
TMesh >> transparency: trans [

	self materialList do:[ :ml |
		ml transparency: trans.
		].
	self checkAlpha.
	frameChildren ifNotNil:[frameChildren do:[ :fc | fc transparency: trans].].
]

{ #category : #enumerating }
TMesh >> triangleFacesDo: aBlock [
	"Evaluate aBlock with all the triangles defined in the receiver"
	| group fA fB fC fD |
	mode == nil ifTrue:[^nil]. "undefined"
	mode == GLPoints ifTrue:[^nil]. "point cloud"
	mode == GLLines ifTrue:[^nil]. "lines"

	1 to: faceGroups size by: 2 do:[:gIndex|
		group := faceGroups at: gIndex+1.
		mode == GLTriangles ifTrue:[
			1 to: group size by: 3 do:[:i|
				fA := group at: i.
				fB := group at: i+1.
				fC := group at: i+2.
				aBlock value: fA value: fB value: fC.
			].
		].
		mode == GLTriangleFan ifTrue:[
			group size > 0 ifTrue:[fA := group at: 1].
			3 to: group size do:[:i|
				fB := group at: i-1.
				fC := group at: i.
				aBlock value: fA value: fB value: fC.
			].
		].
		mode == GLTriangleStrip ifTrue:[
			group size > 2 ifTrue:[
				fA := group at: 1.
				fB := group at: 2.
			].
			3 to: group size do:[:i|
				fC := group at: i.
				"Ensure correct face orientation by flipping all even faces"
				i odd 
					ifTrue:[aBlock value: fA value: fB value: fC]
					ifFalse:[aBlock value: fA value: fC value: fB].
				fA := fB.
				fB := fC.
			].
		].
		mode == GLQuads ifTrue:[
			1 to: group size by: 4 do:[:i|
				fA := group at: i.
				fB := group at: i+1.
				fC := group at: i+2.
				fD := group at: i+3.
				aBlock value: fA value: fB value: fC.
				aBlock value: fA value: fC value: fD.
			].
		].
		mode == GLQuadStrip ifTrue:[
			group size > 2 ifTrue:[
				fA := group at: 1.
				fB := group at: 2.
			].
			4 to: group size by: 2 do:[:i|
				fC := group at: i-1.
				fD := group at: i.
				aBlock value: fA value: fB value: fC.
				aBlock value: fA value: fC value: fD.
				fA := fD.
				fB := fC.
			].
		].
	].
]

{ #category : #enumerating }
TMesh >> triangleVerticesDo: aBlock [
	"Like triangleFacesDo: - just passes the vertices directly (instead of vertex index)"
	self triangleFacesDo:[:fA :fB :fC|
		aBlock value: (vertexBuffer at: 1+fA)
				value: (vertexBuffer at: 1+fB)
				value: (vertexBuffer at: 1+fC).
	].
]

{ #category : #initialize }
TMesh >> validateFaceGroups [
	"Check to see if all face groups are valid. For debugging only."
	| vtxSize face |
	vtxSize := self vertices size.
	self normals ifNotNil:[
		self normals size = vtxSize ifFalse:[self error:'normal size mismatch'].
	].
	self texCoords ifNotNil:[
		self texCoords size = vtxSize ifFalse:[self error:'texture size mismatch'].
	].
	self colors ifNotNil:[
		self colors size = vtxSize ifFalse:[self error:'color size mismatch'].
	].
	self faceGroupsDo:[:fg|
		fg basicSize \\ 3 = 0 ifFalse:[self error:'Face group not divisable by 3'].
		1 to: fg basicSize do:[:i|
			face := fg basicAt: i.
			(face >= 0 and:[face < vtxSize]) ifFalse:[self error:'Vertex out of range'].
		].
	].
]

{ #category : #accessing }
TMesh >> vertices [
	^ vertexBuffer
]

{ #category : #accessing }
TMesh >> vertices: vertexArray [
	vertexBuffer := vertexArray.
]
