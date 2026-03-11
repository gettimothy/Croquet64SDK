"
TLoad3DSMax Notes:

There are two parts to the class - the parse routines and everything else. The actual #parse: method creates a block hierarchy - essentially a kind of parse tree, from the inputs. 3DS is somewhat regular in its construction, but there are a few things to be careful about. The tree that gets constructed is made up of a field name and a field. The field names are tokenized 3DS field names and the field is the child tree or the actual text field data - not parsed into actual numbers or anything yet. One improvement on performance might be to interleave this step with the next.

Once the tree exists, a second pass is made that converts the text fields and constructs the actual frame hierarchy. The field name of each node is matched and the appropriate #make****: routine is called on its contents. 

Once a raw mesh is set up inside the #makeGeometry: method, the #reconstruct: method is called. This does a lot of massaging and optimization of the raw vertices - including aliasing, etc. 

Anyway, start at:
	#initialize: fileName: scale: shadeAngle: textureMode: 

Based upon the field names in the tree constructed in #parse: you just make the call to the next #makeXXX:.

- Though we have all of the transforms for the heirarchy, the actual locations of the meshes is already transformed. If I can think of a good reason to un-transform the mesh elements and then add the transform to the actual frame, I will do it. For now, treat it as a solid body.

- The texture rotations are face centered. This requires an offset of 0.5, the rotation, and then putting it back. Not sure if I really want to pre-transform the texture uv coordinates. Also, not sure if this is already done, as the meshes are.

- This class will act as a template for importers, though they all seem so different that this may be easier said than done.

- This object is actually never rendered, and really doesn't need to be a subclass of TFrame.

DAS
"
Class {
	#name : #TLoad3DSMax,
	#superclass : #Object,
	#instVars : [
		'vertices',
		'tvertices',
		'faces',
		'tfaces',
		'matIndex',
		'stringLoc',
		'materialList',
		'materialRef',
		'textureList',
		'scale',
		'shadeAngle',
		'shadeAngleCos',
		'frame',
		'textureMode',
		'transform',
		'inverseTransform',
		'aheadChar',
		'filePath',
		'meshFaceNormals',
		'meshFaceVertexNormals',
		'objectName',
		'localTransform'
	],
	#classVars : [
		'DelimSet1',
		'DelimSet2',
		'DelimSet3',
		'NumberSet',
		'WhiteSpaceSet'
	],
	#pools : [
		'OpenGLConstants'
	],
	#category : #'Croquet-Import'
}

{ #category : #'class initialization' }
TLoad3DSMax class >> findFileName: fName [

	| path |
	(FileStream isAFileNamed: fName) ifTrue:[^ fName].
	path := FileDirectory pathFromURI: fName.
	(FileStream isAFileNamed: path) ifTrue:[^path].
	path := FileDirectory pathFromURI: 'Content/', fName.
	(FileStream isAFileNamed: path) ifTrue:[^path].
	^ nil.
]

{ #category : #'class initialization' }
TLoad3DSMax class >> initialize [
	"TLoad3DSMax initialize"
	DelimSet1 := CharacterSet newFrom: '*{}'.
	DelimSet2 := CharacterSet newFrom: ' {}	',Character cr asString,Character lf asString.
	DelimSet3 := CharacterSet newFrom: '*}'.
	NumberSet := CharacterSet newFrom: '-0.123456789'.  "normals start with - or 0"
	WhiteSpaceSet :=  CharacterSet newFrom: (Array with: Character space with: Character tab).

]

{ #category : #convert }
TLoad3DSMax >> aliasIndexToArray: ai [

	| alias |

	alias := IntegerArray ofSize: ai size.
	1 to: ai size do:[ :i |
		(ai at: i) ifNil:[alias at: i put: 0.] 
				ifNotNil:[alias at: i put: (ai at: i).].
		].

	^ alias.
]

{ #category : #'as yet unclassified' }
TLoad3DSMax >> applyOpacity: omap to: dmap [

	"Oform is a MAP_OPAQUE from the model; dform is the MAP_DIFFUSE.
     Composite them to produce a 32-bit image that is transparent 
	for all pixels where oform is black,
	and a copy of dform's pixels for all pixels where oform is white."

	| result blit |

	"All that is needed is to apply the R (or G or B) value
     of each pixel from oform into dform as its alpha component."
 
	result := dmap asFormOfDepth:32.

	"Clear the alpha component of the result."
	blit := BitBlt toForm: result.
	blit combinationRule: 1;  "AND"
		halftoneForm: (Bitmap with: 16r00FFFFFF);
		copyBits.

	"Copy in the alpha from the blue of the map."
	blit := BitBlt toForm: result.
	blit sourceForm: (omap asFormOfDepth:32);
		combinationRule: 7; "OR"
		colorMap: (ColorMap
					shifts: #(0 0 0 24)
					masks: #(0 0 0 16rFF));
		copyBits.

	^ result.

]

{ #category : #convert }
TLoad3DSMax >> basicCalcFaceNormals [

"Calculate the normal for each primitive (simple vertex index) face."
	| v1 v2 v count faceNormals |

	faceNormals := Vector3Array  new: (faces size//3).
	count := 1.
	1 to: faceNormals size do:[   :i |
		v1 := (vertices at:(faces at: count)+1) - (vertices at: (faces at: count+1)+1).
		v2 := (vertices at:(faces at: count+1)+1) - (vertices at: (faces at: count+2)+1).
		v := v1 cross: v2.
		v length = 0.0 ifFalse:[ v:= v normalized.].
		faceNormals at: i put: v.
		count := count+3.].

	^ faceNormals.
]

{ #category : #convert }
TLoad3DSMax >> basicCalcVertexNormals: faceNormals [

"Calculate the normal for each face vertex."
	| vertexNormals vertexCount iCount faceIndex1 faceIndex2 fv1 fv2 edges index1 |
"Initialize the vertexNormals with the owning face normal."
	vertexNormals := Vector3Array  new: (faces size).
	vertexCount := IntegerArray new: (faces size).
	iCount := 1.
	1 to: faces size by: 3 do:[ :i |
		vertexNormals at: i put: (faceNormals at: iCount).
		vertexNormals at: i+1 put: (faceNormals at: iCount).
		vertexNormals at: i+2 put: (faceNormals at: iCount).
		iCount := iCount+1.].
"vertexCount is set to zero at the moment. It should be 1, but we know that it is always 1 greater than whatever our end result will be below."
	"self halt."

	1 to: faces size do:[:i |
		i+1 to: faces size do:[:j |
			(faces at: i) = (faces at: j) ifTrue:[
				faceIndex1 := 1 + ((i-1)//3).
				faceIndex2 := 1 + ((j-1)//3).
				(self testNorm: (faceNormals at: faceIndex1) norm: (faceNormals at: faceIndex2))
					ifTrue:[
						vertexNormals at: i put: ((vertexNormals at: i) + (faceNormals at: faceIndex2)).
						vertexCount at: i put: 1+ (vertexCount at: i).
						vertexNormals at: j put: ((vertexNormals at: j) + (faceNormals at: faceIndex1)).
						vertexCount at: j put: 1+ ( vertexCount at: j).
						].
				].
			].
		].
false ifTrue:[
"Build an edge dictionary"
	edges := Dictionary new.
	1 to: faces size by: 3 do:[ :i |
		edges at: (faces at:i)@(faces at:i+1) put: i@(i+1).
		edges at: (faces at: i+1)@(faces at: i+2) put: (i+1)@(i+2).
		edges at: (faces at: i+2)@(faces at: i) put: (i+2)@i].

"Now match edges"
	faceIndex2 := 1.
	1 to: faces size by: 3 do:[ :i |
		index1 := edges at: ((faces at:i+1)@(faces at:i)) ifAbsent:[ nil ].
		index1 ifNotNil:[ fv1 := i+1. fv2 := i.] ifNil:[
			index1 := edges at: ((faces at: i+2)@(faces at: i+1)) ifAbsent:[ nil. ].
			index1 ifNotNil:[ fv1 := i+2. fv2 := i+1.] ifNil:[
				index1 := edges at: ((faces at: i)@ (faces at: i+2)) ifAbsent:[ nil. ].
				index1 ifNotNil:[fv1 := i. fv2 := i+2.].
			].].

		index1 ifNotNil:[
			faceIndex1 := 1+((index1 x-1)//3).
			(self testNorm: (faceNormals at: faceIndex1) norm:(faceNormals at: faceIndex2))
				ifTrue:[
					vertexNormals at: fv1 put: ((vertexNormals at: fv1) + (faceNormals at: faceIndex1)).
					vertexNormals at: fv2 put: ((vertexNormals at: fv2) + (faceNormals at: faceIndex1)).
					vertexCount at: fv1 put: 1+(vertexCount at: fv1).
					vertexCount at: fv2 put: 1+(vertexCount at: fv2).
					fv1 := index1 x.
					fv2 := index1 y.
					vertexNormals at: fv1 put: ((vertexNormals at: fv1) + (faceNormals at: faceIndex2)).
					vertexNormals at: fv2 put: ((vertexNormals at: fv2) + (faceNormals at: faceIndex2)).].
					vertexCount at: fv1 put: 1+(vertexCount at: fv1).
					vertexCount at: fv2 put: 1+(vertexCount at: fv2).
				].						
		faceIndex2 := faceIndex2 + 1.
		].
].
" Calculate the average normal and normalize."
	1 to: vertexNormals size do:[ :i |
		(vertexNormals at: i) length = 0.0 ifFalse:[
		vertexNormals at:i put: ((vertexNormals at: i)/(1.0 + (vertexCount at: i)))normalized.].].

	^ vertexNormals.
]

{ #category : #convert }
TLoad3DSMax >> calcFaceNormals [

"Calculate the normal for each primitive (simple vertex index) face."
	| faceNormals count v1 v2 v midVertex |

	faceNormals := Vector3Array  new: (faces size//3).
	(self primCalcFaceNormals: vertices faces: faces faceNormals: faceNormals) 
		ifNotNil:[^faceNormals].

	count := 1.
	1 to: faceNormals size do:[ :i |
		
		midVertex := (vertices at: (faces at: count+1)+1).  "performance"
		v1 := (vertices at:(faces at: count)+1) - midVertex.
		v2 := midVertex - (vertices at: (faces at: count+2)+1).
		v := v1 cross: v2.
		v length = 0.0 ifFalse:[ v := v normalized.].
		faceNormals at: i put: v.
		count := count+3.
		].

	^ faceNormals.
]

{ #category : #convert }
TLoad3DSMax >> calcTextureVertices [

" This is a somewhat naive fix to the texture transform issue. Be aware that I am not checking for shared texture coordinates. This means that if two textures share the same uv coordinate before the transform but not after, we have a problem. I don't know what 3DS Max does, so I will deal with it when I find the problem."
	| tv ml counter tv2 fvi avi ai found oc |

	ml := materialList at: 1+ materialRef.
	ml subMaterialList ifNotNil:[ ml := ml subMaterialList.] 
	ifNil:[
		oc := OrderedCollection new.
		oc add: ml.
		ml := oc.
		].
	tv := Vector2Array ofSize: tfaces size.
	1 to: tfaces size do:[ :i |
		counter := 1+(i-1//3).
		
		tv at: i put: (self textureTransform: (tvertices at: 1+(tfaces at: i)) 
			material: (ml at: 1+((matIndex at: counter)\\ml size))).
		].

	tv2 := OrderedCollection ofSize: tvertices size.
	ai := OrderedCollection ofSize: tvertices size.
	1 to: tfaces size do:[ :i | 
		found := false.
		fvi := 1+ (tfaces at: i).
		avi := fvi.
		[ found ] whileFalse:[
			"Anything already in this slot?"
			(tv2 at: avi) ifNil:[
				tv2 at: avi put: (tv at:i).
				tfaces at: i put: avi -1.
				found := true.].
			"Is it the same thing we already have?"
			found ifFalse:[
				(tv2 at: avi) = ( tv at: i) ifTrue:[
					tfaces at: i put: avi-1.
					found := true.].].
			"There is something already there, but it is the wrong thing, we need an alias"
			found ifFalse:[
				(ai at: avi) ifNil:[
					ai add: nil.
					tv2 add: (tv at: i).
					tfaces at: i put: (tv2 size -1). "index of new element - 1"
					ai at: avi put: tv2 size. "pointer to new element"
					found := true.] 
				"The alias was full, check the next alias."
				ifNotNil:[ avi := ai at: avi.].].].].

	" Convert array."
	tvertices := Vector2Array ofSize: tv2 size.
	1 to: tv2 size do:[ :i | (tv2 at: i) ifNotNil:[ tvertices at: i put: (tv2 at: i).].].
				
]

{ #category : #convert }
TLoad3DSMax >> calcVertexNormals: faceNormals [

"Calculate the normal for each face vertex."
	| vertexNormals vertexCount vertexFaces fIndex vf vfn |

	"This is O(n-squared) in faces".
	faces size > 1000 ifTrue: [
		Transcript cr; show: 'Calculating vertex normals (', faces size, ' faces).'
	].

"Initialize the vertexNormals with the owning face normal."
	vertexNormals := Vector3Array  new: (vertices size).
	vertexCount := IntegerArray new: (vertices size).
	(self primCalcVertexNormals: vertexNormals vertexCount: vertexCount faces: faces faceNormals: faceNormals shadeAngleCos: shadeAngleCos)
		ifNotNil:[^vertexNormals].

	vertexFaces := Array ofSize: (vertices size).
	1 to: faces size do:[ :i |
		fIndex := (faces at:i)+1.
		(vertexFaces at: fIndex) ifNil:[vertexFaces at: fIndex put: OrderedCollection new.].
		(vertexFaces at: fIndex) add: 1 + ((i-1)//3).
	].

	1 to: vertexFaces size do:[ :i |
		vf := vertexFaces at:i.
		vf ifNotNil:[
			1 to: vf size do:[ :j |
				j+1 to: vf size do:[ :k |
					(self testNorm: (faceNormals at:(vf at:j)) norm: (faceNormals at: (vf at: k))) 
					ifTrue:[
						vertexNormals at: i put: (vertexNormals at: i)+(faceNormals at:(vf at:j)).
						vertexNormals at: i put: (vertexNormals at: i)+(faceNormals at:(vf at:j)).
						vertexCount at: i put: (vertexCount at: i)+2.
						].
					].
				].
			(vertexNormals at:i) length = 0 ifTrue:[
				1 to: vf size do:[ :m |
					vertexNormals at: i put: (vertexNormals at: i)+(faceNormals at:(vf at:m)).
					vertexCount at: i put: (vertexCount at: i)+1.
				]
			].
		].
	].
				

" Calculate the average normal and normalize."
	1 to: vertexNormals size do:[ :i |
		(vertexNormals at: i) length = 0.0 ifFalse:[
		vertexNormals at:i put: ((vertexNormals at: i)/(1.0 + (vertexCount at: i)))normalized.].].

	vfn := Vector3Array  new: (faces size).
	1 to: faces size do:[ :i |
		vfn at:i put: (vertexNormals at:(faces at:i)+1).
	].
	^ vfn.
]

{ #category : #parse }
TLoad3DSMax >> compare: v1 and: v2 within: epsilon [

	| delta |
	delta := v1-v2.
	delta x abs > epsilon ifTrue:[^ false].
	delta y abs > epsilon ifTrue:[^ false].
	delta z abs > epsilon ifTrue:[^ false].
	^ true.
]

{ #category : #'as yet unclassified' }
TLoad3DSMax >> compareB3DVector3: a to: b [
	"compare two B3DVectors for similar values"

	|  |
	
	(((a x - b x) abs < 0.1) and: [((a y - b y) abs < 0.1) and:  [((a z - b z) abs < 0.1)]]) ifFalse: [
		Transcript cr; show: 'values not close '; cr.
		Transcript show: a asString; cr.
		Transcript show: b asString; cr.
		^false.
		].
	^true. 
]

{ #category : #'as yet unclassified' }
TLoad3DSMax >> compareFileNormals: file computed: computed [
	"compare two arrays for similar values"

	| errors |
	((file size) = (computed size)) ifFalse: [Transcript show: 'file size: ', file size asString, ' computed size: ', (computed size) asString; cr.
		^false.
		].
	errors := 0.
	1 to: (file size) do: [ :i | 
		(self compareB3DVector3: (file at: i) to: (computed at: i)) ifFalse: [
			Transcript show: 'at index: ', (i asString); cr. 
			errors := errors +1. 
			(errors > 5) ifTrue: [^false.].
			].
		].
	^true.
]

{ #category : #parse }
TLoad3DSMax >> convertTName: aString [ 
	"(self new convertTName: 'SCENE_BACKGROUND_STATIC') = #TSceneBackgroundStatic"
	| strm start end str size name |
	name := aString asUppercase.
	name = 'MESH_VERTEX' ifTrue: [^#TMeshVertex].
	name = 'MESH_FACENORMAL' ifTrue: [^#TMeshFacenormal].
	name = 'MESH_VERTEXNORMAL' ifTrue: [^#TMeshVertexnormal].
	name = 'MESH_FACE' ifTrue: [^#TMeshFace].
	name = 'MESH_VERTCOL' ifTrue: [^#TMeshVertcol].
	name = 'MESH_CFACE' ifTrue: [^#TMeshCface].
	
	strm := WriteStream
				on: (String new: 40).
	strm nextPut: $T.
	"Because this is Tea and because some field start with  
	numbers."
	start := 1.
	size := aString size.
	[start <= size]
		whileTrue: [end := (aString
						indexOf: $_
						startingAt: start
						ifAbsent: [size + 1])
						- 1.
			str := aString copyFrom: start to: end.
			str translateToLowercase.
			str at: 1 put: str first asUppercase.
			strm nextPutAll: str.
			start := end + 2].
	^ strm contents asSymbol
]

{ #category : #convert }
TLoad3DSMax >> facesToFaceGroup: fcs materials: mi [

	| groups count mIndex gIndex |
	
" This method creates an OrderedCollection of alternating material indices followed by the face group."

	groups := OrderedCollection new.

	count := 1.
	1 to: fcs size by: 3 do:[ :i |
		mIndex := 1+ (mi at: count).
		count := count+1.
		gIndex := 0.
		" Which material group do I belong to?"
		1 to: groups size by: 2 do:[ :j |
			(mIndex = (groups at: j)) ifTrue:[gIndex :=j].].
		"No such material group, we need to add a new one."
		gIndex = 0 ifTrue:[ 
			groups add: mIndex. 
			groups add: OrderedCollection new. 
			gIndex := groups size -1.].
		gIndex := gIndex+1.
		(groups at: gIndex) add: (fcs at:i).
		(groups at: gIndex) add: (fcs at: i+1).
		(groups at: gIndex) add: (fcs at: i+2).].
			
	1 to: groups size by: 2 do:[ :i |
		groups at: i+1 put:(groups at: i+1) asIntegerArray.].
	^ groups.
]

{ #category : #initialize }
TLoad3DSMax >> findContentFileName: fName [

	| path file |
	path := FileDirectory default fullNameFor: fName.
	(FileStream isAFileNamed: path) ifTrue:[^path].
	file := FileDirectory localNameFor: path.
	path := FileDirectory pathFromURI: 'Content/', file.
	(FileStream isAFileNamed: path) ifTrue:[^path].
	^ nil.
]

{ #category : #accessing }
TLoad3DSMax >> frame [

	frame class = TMesh ifTrue:[^ frame.].
	frame frameChildren ifNotNil:[
		frame frameChildren size = 1 ifTrue:[ ^ frame frameChildren at: 1. ].].
	^ frame.
]

{ #category : #initialize }
TLoad3DSMax >> initializeWithFileName: fName [ 
	
	^self initializeWithFileName: fName scale: 1.0 shadeAngle: 90.1 textureMode: GLModulate

]

{ #category : #initialize }
TLoad3DSMax >> initializeWithFileName: fName scale: scl [
	
	^self initializeWithFileName: fName scale: scl shadeAngle: 90.1 textureMode: GLModulate

]

{ #category : #initialize }
TLoad3DSMax >> initializeWithFileName: fName scale: scl shadeAngle: angle [
	
	^self initializeWithFileName: fName scale: scl shadeAngle: angle textureMode: GLModulate.

]

{ #category : #initialize }
TLoad3DSMax >> initializeWithFileName: fName scale: scl shadeAngle: angle textureMode: txtrMd [
	
	| fieldName field parseTree mesh fileName |
	self class initialize.  "Make sure most recent delimiters are set"
	Smalltalk garbageCollectMost.
	scale := scl.
	textureMode := txtrMd.
	"get full path name of file, and path of directory containing it"
	fileName := self findContentFileName: fName.
	filePath := FileDirectory on: (FileDirectory dirPathFor: fileName).

Transcript show: fName; cr.
	parseTree := self parseFileNamed: fName.
	Smalltalk garbageCollectMost.
	self shadeAngle: angle. "Use degrees, but convert to radians"
	frame := TGroup new.
"Transcript show:'parsing';cr."
	parseTree linksDo:[ :node |
	
Transcript show:'.'.
		fieldName := node name.
		field := node value.
		fieldName = #T3dsmaxAsciiexport ifTrue:[ " unused "].
		fieldName = #TComment ifTrue:[" unused "].
		fieldName = #TScene ifTrue:[" unused "].
		fieldName = #TMaterialList ifTrue:[ self makeMaterials: field ].
		fieldName = #TGeomobject ifTrue:[ 
			mesh := (self makeGeometry: field).
			frame addChild: mesh.
			].
		fieldName = #TGroup ifTrue:[ 
			mesh := (self makeGroup: field). 
			frame addChild: mesh.
			].
		].
"Transcript show:'!';cr. "
	frame frameChildren ifNotNilDo: 
		[:children | children size = 1 ifTrue: [frame := children at: 1]].
	frame prune.
	frame forceGlobalToLocal.
	Smalltalk garbageCollectMost.
Transcript show:'Loaded.';cr.
]

{ #category : #accessing }
TLoad3DSMax >> localTransform [

	^ localTransform.
]

{ #category : #accessing }
TLoad3DSMax >> localTransform: lt [

	localTransform := lt.
]

{ #category : #parse }
TLoad3DSMax >> makeFaceNormals: tree [
	"Extract the Mesh:=Face:=Normals from the tree"
	| meshFaceNormal fieldName tarray i n |

	meshFaceNormal := Vector3Array new: ((tree size)//4).
	i := 1.
	tree linksDo:[:node |
		fieldName := node name.

		fieldName = #TMeshFacenormal ifTrue:[
				tarray := self makeNumberArray: (node value).
				n := (Vector3 x:(tarray at: 2) y: (tarray at: 4) z:((tarray at: 3) negated)).
				n length = 0.0 ifFalse: [n := n normalized.].
				meshFaceNormal at: i put:  n.
				i := i + 1.
				].
		].
	^ meshFaceNormal.

]

{ #category : #parse }
TLoad3DSMax >> makeFaceVertexNormals: tree [
	"Extract the face Mesh:=Vertex:=Normals from the tree"

	| meshFaceVertexNormal fieldName tarray i n |

	meshFaceVertexNormal := Vector3Array new: ((tree size)//4*3).
	i := 1.
	tree linksDo:[:node |
		fieldName := node name.
		fieldName = #TMeshVertexnormal ifTrue:[
				tarray := self makeNumberArray: (node value).
				n := (Vector3 x:(tarray at: 2) y: (tarray at: 4) z:((tarray at: 3) negated)).
				n length = 0.0 ifFalse: [n:= n normalized.].
				meshFaceVertexNormal at: i put: n.
				i := i + 1.
				].
		].
	^ meshFaceVertexNormal.

]

{ #category : #parse }
TLoad3DSMax >> makeGeometry: tree [
	"handle the geometry fields"
	| tframe  fieldName start end children isMesh mesh |
	isMesh := false.
	children := OrderedCollection new.
	tree linksDo:[ :node |   "jhk altered to linked list for performance"
		fieldName := node name.
		fieldName = #THelperobject ifTrue:[
			tframe := TGroup new.
			tframe objectName: (self makeHelperObject: node value).
			tframe localTransform: transform.
			].
		fieldName = #TNodeName ifTrue:[ 
			start := (node value) findDelimiters: '"' startingAt: 1.
			end := (node value) findDelimiters: '"' startingAt: start+1.
			self objectName: ((node value) copyFrom: start+1 to: end-1).
			].
		fieldName = #TNodeTm ifTrue:[ self localTransform: (self makeTransform: node value).].
		fieldName = #TMesh ifTrue:[ 
			self makeMesh: node value.
			vertices size > 0 ifTrue:[isMesh := true.].
			].
		fieldName = #TMaterialRef ifTrue:[ materialRef := self makeNumber: node value.]. 
		].

	isMesh ifTrue:[ mesh := self reconstruct.] 
			ifFalse:[ mesh := TGroup new.
					mesh objectName: (self objectName).
					mesh localTransform: self localTransform.
                       ].
	children do:[ :c | mesh addChild: c].
	^ mesh.
		
]

{ #category : #parse }
TLoad3DSMax >> makeGroup: tree [

	| fieldName tframe |

	tframe := TGroup new.

	tree linksDo:[ :node |  "jhk altered to linked list"
		fieldName := node name.
		fieldName = #THelperobject ifTrue:[
			tframe objectName: (self makeHelperObject: node value).
			tframe localTransform: transform.
			].
		fieldName = #TGroup ifTrue:[
			tframe addChild: (self makeGroup: node value).
			].
		fieldName = #TGeomobject ifTrue:[
			tframe addChild: (self makeGeometry: node value).
			].
		].
	^ tframe.
		
]

{ #category : #convert }
TLoad3DSMax >> makeHelperObject: tree [

	| field fieldName name start end |
	tree linksDo:[ :node |  "Now linked list for performance"
		fieldName := node name.
		field := node value.
		fieldName = #TNodeName ifTrue:[
			start := field findDelimiters: '"' startingAt: 1.
			end := field findDelimiters: '"' startingAt: start+1.
			name := (field copyFrom: start+1 to: end-1).
			].
		fieldName = #TNodeTm ifTrue:[
			transform := self makeTransform: field.
			].
		].
	^ name.
		
]

{ #category : #parse }
TLoad3DSMax >> makeMap: tree withOpacity: oNameAndMapOrNil [

	| txtr fieldName field fname uOffset vOffset uTiling vTiling angle start end name extend dNameAndForm txtrform key |

" Create a texture based upon information found in the material field.
  oMapOrNil, if not nil, is the model's MAP_OPACITY for this model (as a  Form)."

	extend := nil.
	uOffset := 0.0.
	vOffset := 0.0.
	uTiling := 1.0.
	vTiling := 1.0.
	angle := 0.0.
	tree linksDo:[:node |  "linked list for performance"
		fieldName := node name.
		field := node value.
		fieldName = #TBitmap ifTrue:[ 
			start := field findDelimiters:'"' startingAt: 1.
			end := field findDelimiters: '"' startingAt: start+1.
			fname := field copyFrom: start+1 to: end-1.
			].
		fieldName = #TUvwUOffset ifTrue:[ uOffset := self makeNumber: field.].
		fieldName = #TUvwVOffset ifTrue:[ vOffset := self makeNumber: field.].
		fieldName = #TUvwUTiling ifTrue:[ uTiling := self makeNumber: field.].
		fieldName = #TUvwVTiling ifTrue:[ vTiling := self makeNumber: field.].
		fieldName = #TUvwAngle ifTrue:[ angle := self makeNumber: field.].
		fieldName = #TMapName ifTrue:[ name := field. 
				start := name findDelimiters:'$' startingAt: 1.
				start < (name size-1) ifTrue:[
					(name at:(start+1))=$c ifTrue:[extend := #colorKey.].
					(name at:(start+1))=$a ifTrue:[extend := #alpha].
					(name at:(start+1))=$f ifTrue:[extend := #fullBright].
					].
				].
		].
	fname ifNil:[^ nil].
	fname size = 0 ifTrue:[^ nil].
	"get file name from full path name - assumes file is a Windows file name"
	fname := fname reverse.
	end := fname findDelimiters:'\:'startingAt: 1.
	fname := (fname copyFrom: 1 to: end-1) reverse.

	fname ifNil:[^fname].

	oNameAndMapOrNil ifNil: [
		txtr := TTexture new initializeWithFileName: (filePath pathFromURI: fname) mipmap: true shrinkFit: true extension: extend.
	] ifNotNil: [
		dNameAndForm := self makeTextureForm: tree.
		"Check to see if we have this combination already"
		key := (TCryptoRandom hashMessage: dNameAndForm key, oNameAndMapOrNil key) asSymbol.
		txtr := Processor activeIsland at: key ifAbsent:[nil].
		txtr ifNotNil:[^txtr].
		txtrform := self applyOpacity: oNameAndMapOrNil value to: dNameAndForm value.
		txtr := TTexture new initializeWithForm: txtrform mipmap: true shrinkFit: true extension: #alpha.
		txtr registerGlobal: key.
	].

	txtr uvAngle: angle.
	txtr uvOffset: uOffset@vOffset.
	txtr uvScale: uTiling@vTiling.
	txtr objectName: name.
	^ txtr.
	


	
]

{ #category : #parse }
TLoad3DSMax >> makeMaterial: tree [

	| fieldName field material ambient diffuse specular shininess alpha txtr  subMaterialList twoSided mapDiffuseField oNameAndForm |

	alpha := 1.0.
	shininess := 50.0.
	material := TMaterial new.
	twoSided := false.
	txtr := nil.

	tree linksDo:[:node |
		fieldName := node name.
		field := node value.

		fieldName = #TMaterialName ifTrue:[material objectName: field.].
		fieldName = #TMaterialClass ifTrue:["unused"].
		fieldName = #TMaterialAmbient ifTrue:[ambient := self makeNumberArray: field.].
		fieldName = #TMaterialDiffuse ifTrue:[diffuse := self makeNumberArray: field].
		fieldName = #TMaterialSpecular ifTrue:[specular := self makeNumberArray: field].
		fieldName = #TMaterialShine ifTrue:[shininess := self makeNumber: field].
		fieldName = #TMaterialShinestrength ifTrue:["unused"].
		fieldName = #TMaterialTransparency ifTrue:[
						alpha := 1.0 - (self makeNumber: field)].
		fieldName = #TMaterialWiresize ifTrue:["unused"].
		fieldName = #TMaterialShading ifTrue:["unused"].
		fieldName = #TMaterialXpFalloff ifTrue:["unused"].
		fieldName = #TMaterialSoften ifTrue:["unused"].
		fieldName = #TMaterialXpType ifTrue:["unused"].
		fieldName = #TMapDiffuse ifTrue:[ mapDiffuseField := field ].
		fieldName = #TMapOpacity ifTrue: [ oNameAndForm := self makeTextureForm: field ].
		fieldName = #TNumsubmtls ifTrue:[ subMaterialList := OrderedCollection new.].
		fieldName = #TSubmaterial ifTrue:[ subMaterialList add: (self makeMaterial:field) ].
		fieldName = #TMaterialTwosided ifTrue:[ twoSided := true. ].
		].

	ambient ifNotNil:[
		ambient add: alpha.
		material ambientColor: ambient.
		].
	diffuse ifNotNil:[
		diffuse add: alpha.
		material diffuseColor: diffuse.
		].
	specular ifNotNil:[
		specular add: 1.0.
		material specularColor: specular.
		].
	material shininess: #(0.0 0.0 0.0 0.0)asFloatArray..

	mapDiffuseField ifNotNil: [
		"Create the surface texture."
		txtr := self makeMap: mapDiffuseField withOpacity: oNameAndForm.
	].

	txtr ifNotNil:[

		material texture: txtr.

		txtr extension = #fullBright 
			ifTrue:[ material textureMode: GLReplace.
					material fullBright: true.
					Transcript show:'FULLBRIGHT';cr.
			]
			ifFalse:[ material textureMode: textureMode.].
		(txtr extension = #colorKey or:[txtr extension = #alpha])
			ifTrue:[material hasAlpha 
					ifFalse:[ 
						material diffuseColor:(material diffuseColor * 0.99)
						]
					].

		material uvAngle: txtr uvAngle.
		material uvOffset: txtr uvOffset.
		material uvScale: txtr uvScale.
		].

	material subMaterialList: subMaterialList.
	twoSided ifTrue:[ material cullFace: false].
	^ material.

]

{ #category : #parse }
TLoad3DSMax >> makeMaterials: tree [

	| count cnter fieldName |

	count := 0.
	tree linksDo:[ :node |
		fieldName := node name.

		count=0 
			ifTrue: 
				[(fieldName = #TMaterialCount) ifTrue:[ count := (node value) asNumber].		
				count <= 0 ifTrue:[^self].
				materialList := OrderedCollection new.
				cnter := count.
				]
			ifFalse:[
				fieldName = #TMaterial ifTrue:[ 
					materialList add: (self makeMaterial: (node value)).].
					cnter := cnter -1.
					cnter<=0 ifTrue:[^self]
				].
		].
]

{ #category : #parse }
TLoad3DSMax >> makeMesh: tree [

	| fieldName field numVertices numFaces numTVertex numTVFaces tarray count matCount tv field2 field3 iterations |

	tvertices := nil.
	tfaces := nil.
	meshFaceNormals := nil.
	meshFaceVertexNormals := nil.
	
	tree linksDo:[ :node |
		fieldName := node name.
		field := node value.
		
		fieldName = #TMeshNumvertex ifTrue:[ 
			numVertices := self makeNumber: field.
			vertices := Vector3Array new: numVertices. 
			]
		ifFalse:[
		fieldName = #TMeshNumfaces ifTrue:[
			numFaces := self makeNumber: field.
			faces := IntegerArray ofSize: (numFaces*3).
			matIndex := IntegerArray ofSize: numFaces.
			]
		ifFalse:[
		fieldName = #TMeshVertexList ifTrue:[ 
			field ifNotNil:[
				count := 1.
				field do:[ :node2 |
					field2 := node2 value.
					tarray := self makeNumberArray: (field2).
					"NOTE: swap of 3DS y and z coordinates and negation of 3ds y coordinate"
					tarray := (Vector3 x:(tarray at: 2) y: (tarray at: 4) z:(tarray at: 3)negated)*scale.
					vertices at: count put: tarray.
					count := count+1.
					].
				].
			]
		ifFalse:[
		fieldName = #TMeshFaceList ifTrue:[
			count := 1.
			matCount := 1.
			iterations := 1.
			field do:[ :node2 |
				iterations=1 ifTrue: [field2 := node2 value].
				iterations=3 ifTrue: [field3 := node2 value.
					tarray := self makeNumberArray: (field2).
					faces at: count  put: (tarray at: 2).
					faces at: count+1 put: (tarray at: 3).
					faces at: count+2 put: (tarray at: 4).
					count := count+3.
					matIndex at: matCount put:(self makeNumber: field3).
					matCount := matCount + 1.
					iterations := 0.
					].
				iterations := iterations + 1.			
				]
			]
		ifFalse:[
		fieldName = #TMeshNumtvertex ifTrue:[
			numTVertex := self makeNumber:field.
			tvertices := Vector2Array new: numTVertex. 
			]
		ifFalse:[
		fieldName = #TMeshTvertlist ifTrue:[
			count := 1.
			field do:[ :node2 |
				field2 := node2 value.
				tarray := self makeNumberArray: (field2).
				tv := (Vector2 x:(tarray at:2) y:1-(tarray at:3)).
				tvertices at: count put: tv.
				count := count+1.
				].
			]
		ifFalse:[
		fieldName = #TMeshNumtvfaces ifTrue:[
			numTVFaces := self makeNumber: field.
			tfaces := IntegerArray ofSize:(numTVFaces*3). 
			]
		ifFalse:[
		fieldName = #TMeshNormals ifTrue:[
			"if we are recalculating anyway don't bother to get the normals 
				35% of time is spent getting numbers out of the fields" 
			(self recalculateFaceNormals: numFaces) 
				ifFalse: [meshFaceNormals := self makeFaceNormals: field.].
			(self recalculateFaceVertexNormals: numFaces) 
				ifFalse: [meshFaceVertexNormals := self makeFaceVertexNormals: field.].
			]
		ifFalse:[

		fieldName = #TMeshTfacelist ifTrue:[
			count := 1.
			field do:[ :node2 |
				field2 := node2 value.
				tarray := self makeNumberArray: (field2).
				tfaces at: count put: (tarray at: 2).
				tfaces at: count+1 put: (tarray at: 3).
				tfaces at: count+2 put: (tarray at: 4).
				count := count+3.
				].
			].
		]]]]]]]]
		].

]

{ #category : #parse }
TLoad3DSMax >> makeNodeName: tree [

	| field fieldName name start end |
	tree linksDo:[ :node |
		fieldName := node name.
		fieldName = #TNodeName ifTrue:[
			field := node value.
			start := field findDelimiters: '"' startingAt: 1.
			end := field findDelimiters: '"' startingAt: start+1.
			name := (field copyFrom: start+1 to: end-1).
			].
		].
	^ name.
		
]

{ #category : #parse }
TLoad3DSMax >> makeNumber: string [

	| start end substr|
	
	start := 1.
	end := 1.
	
	start := string findDelimiters: '1234567890-.' startingAt: end.
	end := string findDelimiters: (' ',Character tab asString) startingAt: start.
	substr := string copyFrom:start to: end-1.
	^ substr asNumber.

]

{ #category : #parse }
TLoad3DSMax >> makeNumberArray: string [

	| start farray parseStream |
	parseStream := ReadStream on: string.	
	farray := OrderedCollection new.
	start := 0.

	[start := string indexOfAnyOf: NumberSet startingAt: start+1 ifAbsent: [0].
		start = 0] whileFalse:[
			parseStream position: start-1.
			farray add: (Number readFrom: parseStream).
			start := parseStream position+1.
		].
	^ farray.
]

{ #category : #parse }
TLoad3DSMax >> makeTextureForm: subtree [

	| field fname start end stream node |

	"Create a Form from the BITMAP named in the given subtree."

	node := subtree detect: [:n| n name = #TBitmap ] ifNone: [ nil ].

	node ifNil: [^ nil].

	field := node value.
	start := field findDelimiters:'"' startingAt: 1.
	end := field findDelimiters: '"' startingAt: start+1.
	fname := field copyFrom: start+1 to: end-1.

	fname ifNil:[^ nil].
	fname size = 0 ifTrue:[^ nil].

	"get file name from full path name - assumes file is a Windows or Unix file name"
	fname := fname reverse.
	end := fname findDelimiters:'\:/'startingAt: 1.
	fname := (fname copyFrom: 1 to: end-1) reverse.

	fname ifNil:[^fname].

	[
		stream := filePath readOnlyFileNamed: (filePath pathFromURI: fname).
	     [ ^ fname -> (Form fromBinaryStream: stream) ] ensure: [ stream close. ].
	] on: Error do: [ :error|
		Transcript cr; show: 'ASE Loader cannot read texture ', fname, ': ', error description.
	].
	^nil

	


	
]

{ #category : #parse }
TLoad3DSMax >> makeTransform: tree [

	| field fieldName matrix v mOffset start end m90 |
	matrix := Matrix4x4 identity.
	tree linksDo:[ :node |
		fieldName := node name.
		field := node value.
		fieldName = #TNodeName ifTrue:[ "I put this here because groups don't give me a node name."
			start := field findDelimiters: '"' startingAt: 1.
			end := field findDelimiters: '"' startingAt: start+1.
			self objectName: (field copyFrom: start+1 to: end-1).
			].
		fieldName = #TTmRow0 ifTrue:[ 
			v := self makeNumberArray: field. 
			matrix a11: (v at: 1).
			matrix a21: (v at: 2).
			matrix a31: (v at: 3).
			].
		fieldName = #TTmRow1 ifTrue:[			
			v := self makeNumberArray: field. 
			matrix a12: (v at: 1).
			matrix a22: (v at: 2).
			matrix a32: (v at: 3).
			].
		fieldName = #TTmRow2 ifTrue:[
			v := self makeNumberArray: field. 
			matrix a13: (v at: 1).
			matrix a23: (v at: 2).
			matrix a33: (v at: 3).
			].
		fieldName = #TTmRow3 ifTrue:[ "********TRANSLATION FIELD******"
			v := self makeNumberArray: field. 
			matrix a14: (v at: 1) * scale.
			matrix a24: (v at: 2) * scale.
			matrix a34: (v at: 3) * scale .
			].
		fieldName = #TTmScale ifTrue:[ "*********SCALE FIELD************"
			v := self makeNumberArray: field.
			v at: 1 put:(1.0/v at:1).
			v at: 2 put:(1.0/v at:2).
			v at: 3 put:(1.0/v at:3).
			matrix a11: matrix a11*(v at:1).
			matrix a21: matrix a21*(v at:1).
			matrix a31: matrix a31*(v at:1).

			matrix a12: matrix a12*(v at:2).
			matrix a22: matrix a22*(v at:2).
			matrix a32: matrix a32*(v at:2).

			matrix a13: matrix a13*(v at:3).
			matrix a23: matrix a23*(v at:3).
			matrix a33: matrix a33*(v at:3).
			].
				" I am not sure if I need this next matrix or not."
		fieldName = #TNodeObjectoffset ifTrue:[ 
			mOffset := self makeTransform: field.
			].
		].

	m90 := Matrix4x4 identity rotationAroundX: -90.
	matrix := (m90 composeWith: matrix) composeWith: m90 orthoNormInverse.

"	^ B3DMatrix4x4 identity translation: (matrix translation)."
	^ matrix.
]

{ #category : #parse }
TLoad3DSMax >> nextFieldOn: aStream [ 
	| name value |
	name := self
				convertTName: (self nextTokenTo: DelimSet2 on: aStream).
	value := self nextTokenTo: DelimSet1 on: aStream.
	^ Array with: name with: value withBlanksTrimmed
]

{ #category : #parse }
TLoad3DSMax >> nextOn: aStream [ 
	"Answer pair of {name. value}. name is a Symbol and value is a String.  
	First character of name is $*, all rest string is stored into value.  
	If name is not found, name is set as nil.  
	Answer nil if end of file"
	[aheadChar
		ifNil: [^ Array with: #EOF with: nil].
	aheadChar = $*
		ifTrue: [^ self nextFieldOn: aStream].
	aheadChar = ${
		ifTrue: [self nextTokenTo: DelimSet1 on: aStream.
			^ Array with: #BEGIN with: nil].
	aheadChar = $}
		ifTrue: [self nextTokenTo: DelimSet1 on: aStream.
			^ Array with: #END with: nil].
	"Skip dirt"
	self nextTokenTo: DelimSet1 on: aStream] repeat
]

{ #category : #parse }
TLoad3DSMax >> nextTokenTo: aCharactorSet on: aStream [ 
	"Fetch until one of the delimiter characters occured. The delimiter is  
	stored into aheadChar"
	| result |
	aStream atEnd
		ifTrue: [aheadChar := nil.
			^ ''].
	result := aStream upToAnyOf: aCharactorSet.
	aheadChar := result last.
	^ result allButLast
]

{ #category : #accessing }
TLoad3DSMax >> objectName [

	^ objectName.
]

{ #category : #accessing }
TLoad3DSMax >> objectName: on [

	objectName := on.
]

{ #category : #convert }
TLoad3DSMax >> oldCalcVertexNormals: faceNormals [

"Calculate the normal for each face vertex."
	| vertexNormals vertexCount iCount faceIndex1 faceIndex2 edges index1 fv1 fv2 count countMax|

	"This is O(n-squared) in faces".
	faces size > 1000 ifTrue: [
		Transcript cr; show: 'Calculating vertex normals (', faces size, ' faces).'
	].

"Initialize the vertexNormals with the owning face normal."
	vertexNormals := Vector3Array  new: (faces size).
	vertexCount := IntegerArray new: (faces size).
	(self primCalcVertexNormals: vertexNormals vertexCount: vertexCount faces: faces faceNormals: faceNormals shadeAngleCos: shadeAngleCos)
		ifNotNil:[^vertexNormals].
	vertexNormals := Vector3Array  new: (faces size).
	vertexCount := IntegerArray new: (faces size).
	iCount := 1.
	1 to: faces size by: 3 do:[ :i |
		vertexNormals at: i put: (faceNormals at: iCount).
		vertexNormals at: i+1 put: (faceNormals at: iCount).
		vertexNormals at: i+2 put: (faceNormals at: iCount).
		iCount := iCount+1.].
"vertexCount is set to zero at the moment. It should be 1, but we know that it is always 1 greater than whatever our end result will be below."

	countMax := (faces size) // 20.
	count := 0.
"'Calculating Vertex Normals'
	displayProgressAt: Sensor cursorPoint
	from: 0 to: ((faces size) + 1)
	during: [:bar |"

	1 to: faces size do:[:i |
		i+1 to: faces size do:[:j |
			(faces at: i) = (faces at: j) ifTrue:[
				faceIndex1 := 1 + ((i-1)//3).
				faceIndex2 := 1 + ((j-1)//3).
				(self testNorm: (faceNormals at: faceIndex1) norm: (faceNormals at: faceIndex2))
					ifTrue:[
						vertexNormals at: i put: ((vertexNormals at: i) + (faceNormals at: faceIndex2)).
						vertexCount at: i put: 1+ (vertexCount at: i).
						vertexNormals at: j put: ((vertexNormals at: j) + (faceNormals at: faceIndex1)).
						vertexCount at: j put: 1+ ( vertexCount at: j).
						].
				].
			].
		count := count + 1.
		(count > countMax) ifTrue: ["bar value: i. " count := 0.].  
		].
"	bar value: ((faces size) + 1).
	]."
false ifTrue:[
"Build an edge dictionary"
	edges := Dictionary new.
	1 to: faces size by: 3 do:[ :i |
		edges at: (faces at:i)@(faces at:i+1) put: i@(i+1).
		edges at: (faces at: i+1)@(faces at: i+2) put: (i+1)@(i+2).
		edges at: (faces at: i+2)@(faces at: i) put: (i+2)@i].

"Now match edges"
	faceIndex2 := 1.
	1 to: faces size by: 3 do:[ :i |
		index1 := edges at: ((faces at:i+1)@(faces at:i)) ifAbsent:[ nil ].
		index1 ifNotNil:[ fv1 := i+1. fv2 := i.] ifNil:[
			index1 := edges at: ((faces at: i+2)@(faces at: i+1)) ifAbsent:[ nil. ].
			index1 ifNotNil:[ fv1 := i+2. fv2 := i+1.] ifNil:[
				index1 := edges at: ((faces at: i)@ (faces at: i+2)) ifAbsent:[ nil. ].
				index1 ifNotNil:[fv1 := i. fv2 := i+2.].
			].].

		index1 ifNotNil:[
			faceIndex1 := 1+((index1 x-1)//3).
			(self testNorm: (faceNormals at: faceIndex1) norm:(faceNormals at: faceIndex2))
				ifTrue:[
					vertexNormals at: fv1 put: ((vertexNormals at: fv1) + (faceNormals at: faceIndex1)).
					vertexNormals at: fv2 put: ((vertexNormals at: fv2) + (faceNormals at: faceIndex1)).
					vertexCount at: fv1 put: 1+(vertexCount at: fv1).
					vertexCount at: fv2 put: 1+(vertexCount at: fv2).
					fv1 := index1 x.
					fv2 := index1 y.
					vertexNormals at: fv1 put: ((vertexNormals at: fv1) + (faceNormals at: faceIndex2)).
					vertexNormals at: fv2 put: ((vertexNormals at: fv2) + (faceNormals at: faceIndex2)).].
					vertexCount at: fv1 put: 1+(vertexCount at: fv1).
					vertexCount at: fv2 put: 1+(vertexCount at: fv2).
				].						
		faceIndex2 := faceIndex2 + 1.
		].
].
" Calculate the average normal and normalize."
	1 to: vertexNormals size do:[ :i |
		(vertexNormals at: i) length = 0.0 ifFalse:[
		vertexNormals at:i put: ((vertexNormals at: i)/(1.0 + (vertexCount at: i)))normalized.].].

	^ vertexNormals.

]

{ #category : #parse }
TLoad3DSMax >> parse: aStream [ 
	self reset.
	^self parseTree: aStream.

]

{ #category : #parse }
TLoad3DSMax >> parse: aStream announcing: announcement [
	| max tree |
	self reset.
	max := aStream size.
	announcement
		displayProgressAt: Sensor cursorPoint
		from: 0
		to: max
		during: [:bar | tree := self parseTree: aStream bar: bar. bar value: max.].
	^tree.
]

{ #category : #parse }
TLoad3DSMax >> parseFileNamed: fName [ 

	"MessageTally spyOn: [self new parseFileNamed: (FileDirectory  
	pathFrom: {FileDirectory default pathName. 'Content'. 'Plateau'.  
	'HPdemo.ASE'})]"

	| fileStream string tree |

	"Caution: This was using CrLfFileStream, which is very slow,
      but the plain stream appears to work correctly and is much faster.
      This may cause issues with ASE files produced on other platforms,
	 although it is fine for all current demo material (6/20/2006)... bgf."

	fileStream := (StandardFileStream readOnlyFileNamed: fName) ascii.
	
	[string := fileStream next: fileStream size]
		ensure: [fileStream close].

	tree := self parse: string readStream.
	^tree.
]

{ #category : #parse }
TLoad3DSMax >> parseOld: string [

	| tloc nloc tn name tree |
	tree := nil. "just to show this is accidental"
	tloc := string indexOfAnyOf: DelimSet1 startingAt: stringLoc ifAbsent:[string size+1].
	stringLoc := tloc+1.
" ---- Is this a label?  If not, then we are poorly formed. Bail as best you can."
	(string at: tloc) = $* ifTrue:[
		tree := OrderedCollection new.

" ---- Loop Here ---- "
		[stringLoc < string size] whileTrue:[

" ---- Find the field name or end of block or end of file."
			tloc := string indexOfAnyOf: DelimSet2 startingAt: stringLoc ifAbsent:[string size+1].
			(string at: tloc) = $} ifTrue:[ stringLoc := tloc + 1. ^tree. ].
			tloc >= string size ifTrue:[^tree.].
			(string at: tloc) = ${ ifTrue:[^tree.].
			tn := string copyFrom: stringLoc to: (tloc-1).
			name := 'T'. "Because this is Tea and because some field start with numbers."
			(tn findTokens: '_')do:[ :tkn | name := name, (tkn asLowercase capitalized)].
			name := name asSymbol.
			tree add: name.
" ---- Find the data."
			stringLoc := tloc+1.
			tloc := string indexOfAnyOf: DelimSet1 startingAt: stringLoc ifAbsent:[string size+1].

" ---- End of file."
			tloc > string size ifTrue:[ 
				tree add: (string copyFrom:stringLoc to: (tloc-1)). 
				stringLoc := tloc. 
				^tree.].

" ---- Found a new name or end of block- everything in between the last one and this must be useful."
			((string at: tloc) = $* or:[(string at: tloc)= $}])ifTrue:[ 
				nloc := string indexOf: Character cr startingAt: stringLoc ifAbsent:[string size+1].
				nloc > tloc ifTrue:[nloc := tloc].
				stringLoc <= (nloc-1) ifTrue:[
					tree add: (string copyFrom: stringLoc to: (nloc-1)).]
				ifFalse: [
					tree add:''].
				(string at: tloc)=$} ifTrue:[stringLoc := tloc. ^tree].
				stringLoc := tloc+1.
				].

" ---- Found a block - recurse."
			(string at: tloc) = ${ ifTrue: [
				stringLoc := tloc+1. 
				tree add: (self parseOld: string).
	" ---- Find the next name."
				stringLoc := string indexOfAnyOf: DelimSet3 startingAt: stringLoc+1 ifAbsent:[string size+1].
				stringLoc > string size ifTrue:[^tree].
				(string at: stringLoc) = $} ifTrue:[stringLoc := stringLoc+1. ^tree ].
				stringLoc := stringLoc+1.
				].
			].
		].
	^tree.


]

{ #category : #parse }
TLoad3DSMax >> parseOldFileNamed: fName [ 
	"MessageTally spyOn: [self new parseOldFileNamed: 
	(FileDirectory pathFrom: {FileDirectory default pathName. 'Content'. 
	'Plateau'. 'HPdemo.ASE'})]
	"
	| fileStream string |
	fileStream := (CrLfFileStream readOnlyFileNamed: fName) ascii.
	[string := fileStream next: fileStream size]
		ensure: [fileStream close].
	stringLoc := 1.
	^ self parseOld: string
]

{ #category : #parse }
TLoad3DSMax >> parseTree: aStream [
	| pair name value list count |
	list := LinkedList new.  "Uses linked list for performance - GC was thrashing on large OrderedCollections"
	count := 0.
	[
	pair := self nextOn: aStream.
	name := pair first.
	value := pair second.
	name = #EOF
		ifTrue: [^ list].
	name = #BEGIN
		ifTrue: ["Override last value"
				(list lastLink) value: (self parseTree: aStream)
				]
		ifFalse: [name = #END
				ifTrue: [^ list]
				ifFalse: [list addLast: (T3DSParseNode new name: name; value: value; yourself)]
			].
		count := count + 1.
		(count > 250) ifTrue: [count := 0.].
		] repeat.

]

{ #category : #parse }
TLoad3DSMax >> parseTree: aStream bar: bar [ 
	| pair name value list count |
	bar value: aStream position.
	list := LinkedList new.  "Uses linked list for performance - GC was thrashing on large OrderedCollections"
	count := 0.
	[pair := self nextOn: aStream.
	name := pair first.
	value := pair second.
	name = #EOF
		ifTrue: [^ list].
	name = #BEGIN
		ifTrue: ["Override last value"
				(list lastLink) value: (self parseTree: aStream bar: bar)
				]
		ifFalse: [name = #END
				ifTrue: [^ list]
				ifFalse: [list addLast: (T3DSParseNode name: name value: value)]
			].
		count := count + 1.
		(count > 250) ifTrue: [count := 0. bar value: aStream position.].
		] repeat.
		bar value: aStream position.
]

{ #category : #convert }
TLoad3DSMax >> primCalcFaceNormals: argVertices faces: argFaces faceNormals: argFaceNormals [

	<primitive: 'primitiveCalcFaceNormals' module: 'TLoad3DSMaxPlugin'>
	^ nil
	"TLoad3DSMaxPlugin doPrimitive: 'primCalcFaceNormals:faces:faceNormals:' withArguments: {argVertices. argFaces. argFaceNormals}."

]

{ #category : #convert }
TLoad3DSMax >> primCalcVertexNormals: argVertexNormals vertexCount: argVertexCount faces: argFaces faceNormals: argFaceNormals shadeAngleCos: shadeAngleCosValue [


	<primitive: 'primitiveCalcVertexNormals' module: 'TLoad3DSMaxPlugin'>
	^ nil
	"TLoad3DSMaxPlugin doPrimitive: 'primCalcVertexNormals:vertexCount:faces:faceNormals:shadeAngleCos:' withArguments: {argVertexNormals. argVertexCount. argFaces. argFaceNormals. shadeAngleCosValue}."
]

{ #category : #accessing }
TLoad3DSMax >> recalculateFaceNormals: fcs [
	"Are face normals going to be recalculated rather than used from the file?"

	^ (fcs < 1000).    "Was 200000, but calculations are quite slow."
]

{ #category : #accessing }
TLoad3DSMax >> recalculateFaceVertexNormals: fcs [
	"are vertex normals going to be recalculated rather than being used from the file?"

	^ (fcs < 500).		"Was 20000, but calculation is very slow."
]

{ #category : #accessing }
TLoad3DSMax >> reconstruct [

"This method figures out how to reconstruct the mesh based solely upon the face information - material, vertex indices, vertex normals, and texture indices. It creates a group of sub-meshes which are then properly rendered. I realize that this could and should be broken down into many smaller methods, but I don't want to deal with creating throw-away classes that would only be used to help this method. On the other hand, I am very aware that there is a limit on the actual size of a method, so I might have to anyway."

	| faceNormals vertexFaceNormals vi ai ti mi vNorm fvi tvi avi mvi counter found faceGroup mm |

" First, make the face normals and vertex normals. "

	((self recalculateFaceNormals: (faces size)) or: [ meshFaceNormals = nil]) "not a really huge model or didn't get any normals in the ase file"
			 ifTrue:  [ faceNormals := self calcFaceNormals.]  "compute them"
			 ifFalse: [ Transcript show: 'Faces:', (faces size) asString, ' using file values for face normals'; cr. 
					  faceNormals := meshFaceNormals.
					  ].
	meshFaceNormals := nil. "Clear for next use."

	((self recalculateFaceVertexNormals: (faces size)) or: [ meshFaceVertexNormals = nil])  
			"if not a huge model or didn't get any normals in the ase file"
			ifTrue: [vertexFaceNormals := self calcVertexNormals: faceNormals.]
			ifFalse: [ Transcript show: 'Faces:', (faces size) asString, ' using file values for face vertex normals'; cr.
					vertexFaceNormals := meshFaceVertexNormals. 
					].
	meshFaceVertexNormals := nil.  "Clear for next use"

	tfaces ifNotNil:[self calcTextureVertices.].

"Faces now include the following information:
	- 1 Material index - matIndex
	- 3 Vertex indices - faces
	- 3 Vertex normals - vertexFaceNormals
	- 3 texture indices - tfaces
We build a new group of submeshes.
We first look at sub-groups according to materials. Then we compare vertices to build the final face tables.
A vertex is considered equal iff the index, normal, and texture index are identical. Otherwise, it must be aliased."

	vi := OrderedCollection ofSize: ((vertices size)).
	ai := OrderedCollection ofSize: ((vertices size)).
	ti := OrderedCollection ofSize: ((vertices size)).
	mi := OrderedCollection ofSize: ((vertices size)).
	vNorm := OrderedCollection ofSize: ((vertices size)).


1 to: faces size do:[ :i |
	found := false.
	fvi := 1+ (faces at: i).
	avi := fvi.
	tfaces ifNotNil:[tvi := 1 + (tfaces at: i).] 
		ifNil:[tvi := 1.].
	counter := 1+(i-1//3).
	mvi := matIndex at: counter.
	[found] whileFalse:[
		"Anything already in this slot?"
		(vi at: avi) ifNil:[
			vi at: avi put: fvi.
			ti at: avi put: tvi.
			vNorm at: avi put: (vertexFaceNormals at: i).
			mi at: avi put: mvi.
			found := true.
			].
		"Is what is there already the same as whet we have?"
		found ifFalse:[
			((vi at: avi) = fvi and:[
				(ti at: avi) = tvi and:[
					(mi at: avi) = mvi and:[
						self compare: (vNorm at: avi) 
							and: (vertexFaceNormals at: i) 
							within:0.0001.
							]
						]
					]) ifTrue:[
						faces at: i put: (avi-1).
						found := true.
						].
			].
		" There is something already there, but it is the wrong thing, we need an alias."
		found ifFalse:[
			(ai at: avi) 
				ifNil:[
					ai add: nil.
					vi add: fvi.
					ti add: tvi.
					vNorm add: (vertexFaceNormals at: i).
					mi add: mvi.
					ai at: avi put: vi size.
					faces at: i put: (vi size)-1.
					found := true.
					] 
				ifNotNil:[
					avi := ai at: avi.
					].
				].
			].
		].
"

The following commented out code fragment does the naive job of just adding all of the face information without looking for redundency. It is commented out because IT SHOULD NOT BE USED! It is here just for reference, because someday, someone will get totally lost in what is going on here and this is a quick and dirty way to simplify the problem. The results are wrong of course, but at least it is a start.
-------
1 to: faces size do:[ :i |						
	vi add: 1+ (faces at:i).
	tfaces ifNotNil:[ ti add: 1 +( tfaces at: i). ] ifNil:[ ti add: 1.].
	vNorm add: (vertexFaceNormals at: i).
	faces at: i put: i-1.].
-------"


"Now clean up the arrays and convert them. The arrays I need to construct here are:
	vertexArray - the actual 3D vertex array including aliases.
	aliasArray - the alias index array - this will be used for vector based animations
	vertexNorms - the vertex normals
	textureArray - the u,v texture coordinate array
which are all the same length, and
	faceGroup - the collection of all faceGroups - check the associated material for alphas.
	"

	vi := self vertexIndexToArray: vi.
	ai := self aliasIndexToArray: ai.
	vNorm := self vertNormToArray: vNorm.
	tfaces ifNotNil:[ti := self textureIndexToArray: ti.] ifNil:[ ti := nil.].

	faceGroup := self facesToFaceGroup: faces materials: matIndex.
	mm := TMesh triMeshWithVertices: vi alias: ai norms: vNorm textureUV: ti faceGroups: faceGroup material: (materialRef ifNotNil:[materialList at: 1+materialRef]).    
	mm localTransform: self localTransform.
	mm objectName: self objectName.
	^ mm.
]

{ #category : #initialize }
TLoad3DSMax >> reset [
	stringLoc := 1.
	aheadChar := $ . "anything ok"

]

{ #category : #accessing }
TLoad3DSMax >> scale [

	^ scale.
]

{ #category : #accessing }
TLoad3DSMax >> scale: scl [

	scale := scl.
]

{ #category : #accessing }
TLoad3DSMax >> shadeAngle [

	^ shadeAngle radiansToDegrees.
]

{ #category : #accessing }
TLoad3DSMax >> shadeAngle: angle [

	shadeAngle := angle degreesToRadians.
	shadeAngleCos := shadeAngle cos.
]

{ #category : #parse }
TLoad3DSMax >> showArray: array entries: depth title: title [

		Transcript show: title; cr.
		1 to: depth do:[ :j | 
			Transcript show: (array at: j) asString; cr.
			]


]

{ #category : #parse }
TLoad3DSMax >> showTree: tree [

	self showTree: tree depth: 0.
]

{ #category : #parse }
TLoad3DSMax >> showTree: tree depth: depth [

	| label |
	tree class = OrderedCollection ifTrue:[
	1 to: tree size by: 2 do:[:i |
		1 to: depth do:[ :j | Transcript show:'---|'.].
		label := tree at: i.
		Transcript show: (tree at: i) asString; cr.
		label = #TMeshVertexList ifFalse:[
		label = #TMeshFaceList ifFalse:[
		label = #TMeshTvertlist ifFalse:[
		label = #TMeshTfacelist ifFalse:[
		label = #TSubmaterial ifFalse:[
		self showTree: (tree at:(i+1)) depth: depth+1.].].].].].].].

]

{ #category : #parse }
TLoad3DSMax >> testNorm: n1 norm: n2 [ 

	" Test to see if the angle between the surfaces of n1 and n2 is greater than the shade angle, which is equivalent to being less than the cos of the shade angle. This means that we look at the negative of the dot product because the cos between the normals is the negative of the cos of the angle between the surfaces."
	^ (n1 dot: n2) negated < shadeAngleCos.
]

{ #category : #convert }
TLoad3DSMax >> textureIndexToArray: ti [
	|textureArray|

	textureArray := Vector2Array ofSize: ti size.
	1 to: ti size do:[ :i |
		(ti at: i) ifNotNil:[
			textureArray at: i put: (tvertices at: (ti at:i)).]
		ifNil:[
			textureArray at: i put: Vector2 new.].
		].
	^ textureArray.
]

{ #category : #convert }
TLoad3DSMax >> textureTransform: tuv material: mat [

	| uv |
	uv := tuv.
	mat texture ifNotNil:[
		"Magic mumbo jumbo goes here. Trial and error, and some intuition go a long way."
		uv := Point x: (uv x - 0.5 - mat uvOffset x) y: (uv y - 0.5 + mat uvOffset y).
		"uv := uv asPoint - 0.5 + mat uvOffset."
		mat uvAngle = 0.0 ifFalse:[
			uv := uv rotateBy: mat uvAngle about: 0@0.].
		uv := mat uvScale * uv + 0.5.
		].
	^ Vector2 x: uv x y: uv y.
]

{ #category : #convert }
TLoad3DSMax >> vertNormToArray: vi [

	| vertexNormals |

	vertexNormals := Vector3Array ofSize: vi size.
	1 to: vi size do:[ :i |
		(vi at: i) ifNil:[
			vertexNormals at: i put: (Vector3 new).]
		ifNotNil:[
			vertexNormals at: i put: (vi at: i).].
		].
	^ vertexNormals.
			
		
]

{ #category : #convert }
TLoad3DSMax >> vertexIndexToArray: vi [

	| vertexArray |

	vertexArray := Vector3Array ofSize: (vi size).
	1 to: vi size do:[ :i |
		(vi at: i) ifNil:[
			vertexArray at: i put: Vector3 new.]
		ifNotNil:[
			vertexArray at: i put: (vertices at: (vi at: i)).
			].
		].
	^ vertexArray.
]
