"
TLoadMDL is used to load Alice models.
"
Class {
	#name : #TLoadMDL,
	#superclass : #TFrame,
	#instVars : [
		'textures'
	],
	#category : #'Croquet-Import'
}

{ #category : #parsing }
TLoadMDL >> buildMesh: vertices faces: faces normals: vtxNormals textureUV: vtxTexCoords textureMap: txtr [
	| mat mesh |
	vertices ifNil:[^nil].
	faces ifNil:[^nil].
	vertices size < 3 ifTrue:[^nil].
	faces size < 1 ifTrue:[^nil].
	mat := TMaterial new.
	mat ambientColor: #(0.9 0.9 0.9 1).
	mat diffuseColor: #(0.9 0.9 0.9 1).
	txtr ifNotNil:[
		mat texture: txtr.
		mat textureMode: GLModulate.
	].

	vertices *= self scaleFactor.
	mesh := TMesh 
				triMeshWithVertices: vertices
				alias: nil 
				norms: vtxNormals 
				textureUV: vtxTexCoords
				faceGroups: {1. faces} 
				material: mat.
	^mesh
]

{ #category : #parsing }
TLoadMDL >> fixTransformsIn: anActor [
	"Traverse anActor and all its children checking for non-orthonormal transforms.
	Move these down until we get to the leaves and there transform the meshes (if any)."
	| tfm offset rowX rowY rowZ scaleX scaleY scaleZ scale |
	tfm := anActor localTransform copy.
	"Check if the transform is *really* weird"
	(tfm a41 = 0.0 and:[tfm a42 = 0.0 and:[tfm a43 = 0.0 and:[tfm a44 = 1.0]]]) ifFalse:[
		self error: 'Cannot fix transform'.
	].

	"Remember offset of the transform"
	offset := tfm translation.
	tfm translation: 0@0@0.

	"Compute unit vectors to see if their length changes"
	rowX := tfm localPointToGlobal: 1@0@0.
	rowY := tfm localPointToGlobal: 0@1@0.
	rowZ := tfm localPointToGlobal: 0@0@1.

	"Normalize"
	scaleX := 1.0 / rowX length.	rowX *= scaleX.
	scaleY := 1.0 / rowY length.	rowY *= scaleY.
	scaleZ := 1.0 / rowZ length.	rowZ *= scaleZ.

	"Orthogonalize (later...)"
	(rowX dot: rowY) < 0.01 ifFalse:[self error: 'Not orthogonal'].
	(rowY dot: rowZ) < 0.01 ifFalse:[self error: 'Not orthogonal'].
	(rowZ dot: rowX) < 0.01 ifFalse:[self error: 'Not orthogonal'].

	"Create new orthonormal transform"
	tfm := Matrix4x4 identity.
	tfm a11: rowX x; a12: rowX y; a13: rowX z.
	tfm a21: rowY x; a22: rowY y; a23: rowY z.
	tfm a31: rowZ x; a32: rowZ y; a33: rowZ z.
	tfm translation: offset.
	anActor localTransform: tfm.

	"See if this a mesh"
	(anActor isKindOf: TMesh) ifTrue:[
		"Then rescale its vertices"
		scale := scaleX@scaleY@scaleZ negated.
		anActor vertices: (anActor vertices collect:[:vtx| vtx * scale]).
		anActor normals: (anActor normals collect:[:vtx| vtx x @ vtx y @ vtx z negated]).
		"And compute the bound spheres"
		anActor initBounds.
	].

	"Scale children (using a matrix since we'll orthonormalize them later) and recurse"
	scale := Matrix4x4 withScale: scaleX@scaleY@scaleZ.
	anActor frameChildren ifNotNil:[
		anActor frameChildren do:[:child|
			child translation: child translation x negated@ child translation y @ child translation z negated.
			child localTransform: (scale composeWith: child localTransform).
			self fixTransformsIn: child.
		].
	].

]

{ #category : #'as yet unclassified' }
TLoadMDL >> frame [
	"for compatability"
	^ self
]

{ #category : #parsing }
TLoadMDL >> getChildNamed: childName from: parent [

	| theChild nameParts |
	(parent objectName sameAs: childName) ifTrue: [ ^parent].

	nameParts := childName findTokens: ' '.
	(nameParts first sameAs: parent objectName) ifTrue: [nameParts removeFirst].
	theChild := parent.
	nameParts do: [:aName|
		theChild := theChild frameChildren detect:[:any| any objectName sameAs: aName].
	].
	^ theChild.
]

{ #category : #initialize }
TLoadMDL >> initialize [
	textures := Dictionary new.
]

{ #category : #parsing }
TLoadMDL >> loadMeshFromFile: meshFile texture: textureName [
	"Load this object's mesh from the specified file"
	| words texture |
	textureName ifNotNil:[
		texture := textures at: textureName 
			ifAbsentPut:[TTexture new initializeWithFileName: textureName].
	].
	meshFile ifNil:[^nil].
	words := (meshFile findTokens: '.').
	((words last) = 'vfb') 
		ifTrue: [^self parseVFBFile: meshFile texture: texture].

	((words last) = 'obj') 
		ifTrue: [^self parseOBJFile: meshFile texture: texture].
	^nil
]

{ #category : #parsing }
TLoadMDL >> parseFileNamed: filename [
	"Creates a new actor using the specification from the given file"
	| aFile words line startSubstr index parent name texture meshFile matrix baseActor newActor fileVersion pos |

	words := (filename findTokens: '.').
	aFile :=  (MultiByteFileStream readOnlyFileNamed: filename) ascii;
	 wantsLineEndConversion: true;
	 yourself.

	"Check what version this mdl file is"
	line := aFile upTo: (Character cr).
	line := aFile upTo: (Character cr).
	line := aFile upTo: (Character cr).

	((line truncateTo: 7) = 'version')
		ifTrue: [ fileVersion := 1 ]
		ifFalse: [ fileVersion := 0 ].

	[ line := aFile upTo: (Character cr).
	aFile atEnd] whileFalse:[
		words := line findTokens: '='.
		"See if we're creating a new object"
		(((words size) > 1) and: [ ((words at: 2) beginsWith: ' _MakeObject')
			or: [ (words at: 2) beginsWith: ' Alice.MakeObject' ] ]) ifTrue: [
			(fileVersion = 0) ifTrue: [
				words := line findTokens: #,.
				parent := (words at: 2) withBlanksTrimmed.
				name := (((words at: 3) withBlanksTrimmed) findBetweenSubStrs: '"') at: 1.
			] ifFalse: [
				name := (words at: 1) truncateTo: (((words at: 1) size) - 1).
				parent := ((words at: 3) findTokens: #,) at: 1.
			].

			"Now pull in the texture to use"
			startSubstr := name , '.SetTexture'.
			pos := aFile position.
			texture := nil.
			[aFile atEnd or:[texture notNil]] whileFalse:[
				line := aFile upTo: (Character cr).
				(line beginsWith: startSubstr) ifTrue:[
					texture := (line findBetweenSubStrs: '"') at: 2.
					texture := self spell: texture in: aFile directory]].
			texture ifNil:[aFile position: pos].

			"Read the composite matrix to use"
			startSubstr := name , '._SetLocalTransformation'.
			pos := aFile position.
			matrix := nil.
			[aFile atEnd or:[matrix notNil]] whileFalse:[
				line := aFile upTo: (Character cr).
				(line beginsWith: startSubstr) ifTrue:[
					matrix := Matrix4x4 new.
					words := line findBetweenSubStrs: ',()'.
					words removeAllSuchThat: [:str | str = ' '].
					index := words size - 15.
					1 to: 4 do:[:j|
						1 to: 4 do:[:i|
							matrix at: i at: j put: 
								((words at: index) withBlanksTrimmed) asNumber.
							index := index + 1.]].
				].
			].
			matrix ifNil:[aFile position: pos].

			"Read the mesh file to use"
			startSubstr := 'LoadGeometry'.
			pos := aFile position.
			meshFile := nil.
			[aFile atEnd or:[meshFile notNil]] whileFalse:[
				line := aFile upTo: (Character cr).
				(line beginsWith: startSubstr) ifTrue:[
					meshFile := (line findBetweenSubStrs: '"') at: 2.
					meshFile := (aFile directory pathName), FileDirectory slash, meshFile.
				].
			].
			meshFile ifNil:[aFile position: pos].

			"Now build the actor name"
			words := name findTokens: '.'.
			name := words last.
			name at: 1 put: ((name at: 1) asLowercase).

			"Now build the parent name"
			parent := parent copyReplaceAll: '.' with: ' '.

			"Now create the object"
			(parent = 'None') ifTrue: [
				baseActor := self loadMeshFromFile: meshFile texture: texture.
				baseActor ifNil:[
					baseActor := TFrame new.
					baseActor visible: false].
				baseActor objectName: name.
				matrix ifNotNil:[baseActor localTransform: matrix].
				baseActor translation: baseActor translation * self scaleFactor.
				baseActor solid: false.
				"end base actor creation"
			] ifFalse: [
				newActor := self loadMeshFromFile: meshFile texture: texture.
				newActor ifNil:[
					newActor := TFrame new.
					newActor visible: false].
				newActor objectName: name.
				parent := self getChildNamed: parent from: baseActor.
				parent addChild: newActor.
				matrix ifNotNil:[newActor localTransform: matrix].
				newActor translation: newActor translation * self scaleFactor.
				newActor solid: false.
				"end new actor with parent"
			].
		"end MakeObject parsing"
		].

	]. "end file parsing"

	aFile close.
	self fixTransformsIn: baseActor.
	^baseActor
]

{ #category : #parsing }
TLoadMDL >> parseOBJFile: filename texture: txtr [
	"Read in a mesh from the obj file"
	| aFile pos line words oldWords triple vCount fCount index vertices vtxTexCoords vtxNormals faces u v |
	aFile := (CrLfFileStream readOnlyFileNamed: filename) ascii.
	line := aFile upTo: (Character cr).
	words := line findTokens: ' '.
	vCount := 0.
	"Count the vertices"
	[ (words at: 1) = 'v' ] whileTrue: [
		vCount := vCount + 1.
		line := aFile upTo: (Character cr).
		words := line findTokens: ' '.
	].

	"Now reset the file and grab the actual data"
	aFile position: 0.

	"Create the vertex array"
	vertices := Vector3Array new: vCount.

	"Read in the vertices"
	line := aFile upTo: (Character cr).
	words := line findTokens: ' '.

	index := 1.
	[ (words at: 1) = 'v' ] whileTrue: [ 
		vertices at: index put:
				(Vector3 x: ((words at: 2) asNumber)
							y: ((words at: 3) asNumber)
							z: ((words at: 4) asNumber)).
		index := index + 1.
		line := aFile upTo: (Character cr).
		words := line findTokens: ' '.
	].

	"Read in the texture coordinates"
	index := 1.
	vtxTexCoords := Texture2Array new: vCount.
	[ (words at: 1) = 'vt' ] whileTrue: [
		u := (words at: 2) asNumber.
		v := (words at: 3) asNumber.
		v := 1.0 + (0.0 - v).
		vtxTexCoords at: index put: (Vector2 u: u v: v).
		index := index + 1.
		line := aFile upTo: (Character cr).
	 	words := line findTokens: ' '.
	].

	"Read in the normals"
	index := 1.
	vtxNormals := Vector3Array new: vCount.
	[ (words at: 1) = 'vn' ] whileTrue: [
		vtxNormals at: index
					put: (Vector3 x: ((words at: 2) asNumber)
									 y: ((words at: 3) asNumber)
									 z: ((words at: 4) asNumber)).
		index := index + 1.
		line := aFile upTo: (Character cr).
	 	words := line findTokens: ' '.
	].

	pos := aFile position.
	oldWords := words.

	"Count the faces"
	fCount := 0.
	[ (words size) > 0 ] whileTrue: [
		((words at: 1) = 'f') ifTrue: [fCount := fCount + 1 ].
		line := aFile upTo: (Character cr).
		words := line findTokens: ' '.
	].

	"Create the faces array"
	faces := WriteStream on: (IntegerArray new: fCount*3).

	aFile position: pos.
	words := oldWords.

	"Read in the faces"
	[ (words size) > 0 ] whileTrue: [
		((words at: 1) = 'f') ifTrue: [ 
			triple := (words at: 2) findTokens: '/'.
			faces nextPut: (triple at: 1) asNumber.

			triple := (words at: 3) findTokens: '/'.
			faces nextPut: (triple at: 1) asNumber.

			triple := (words at: 4) findTokens: '/'.
			faces nextPut: (triple at: 1) asNumber.
		].
		line := aFile upTo: (Character cr).
	 	words := line findTokens: ' '.
	].
	faces := faces contents.

	aFile close.
	^self buildMesh: vertices faces: faces normals: vtxNormals textureUV: vtxTexCoords textureMap: txtr.

]

{ #category : #parsing }
TLoadMDL >> parseVFBFile: filename texture: txtr [
	"Read in a mesh from the vfb file"
	| aFile w x y z bytes version vCount fCount verticesPerFace vertices vtxNormals vtxTexCoords faces |
		aFile := (StandardFileStream readOnlyFileNamed: filename) binary.
	"Read in the version number"
	bytes := aFile next: 4.
	version := bytes unsignedLongAt: 1 bigEndian: false.
	(version = 1) ifTrue: [
		"Read in the number of vertices"
		bytes := aFile next: 4.
		vCount := bytes unsignedLongAt: 1 bigEndian: false.
	] ifFalse: [
		vCount := version.
		version := 0.
	].

	(vCount <= 0) ifTrue: [
		aFile close.
		^nil
	].
	vertices := Vector3Array new: vCount.
	vtxNormals := Vector3Array new: vCount.
	vtxTexCoords := Texture2Array new: vCount.
	"Read in the vertices"
	1 to: vCount do: [:i | bytes := aFile next: 32.
		x := Float fromIEEE32Bit: (bytes unsignedLongAt: 1 bigEndian: false).
		y := Float fromIEEE32Bit: (bytes unsignedLongAt: 5 bigEndian: false).
		z := Float fromIEEE32Bit: (bytes unsignedLongAt: 9 bigEndian: false).
		vertices at: i put: (Vector3 x: (x negated) y: y z: z).
		x := Float fromIEEE32Bit: (bytes unsignedLongAt: 13 bigEndian: false).
		y := Float fromIEEE32Bit: (bytes unsignedLongAt: 17 bigEndian: false).
		z := Float fromIEEE32Bit: (bytes unsignedLongAt: 21 bigEndian: false).
		vtxNormals at: i put: (Vector3 x: (x negated) y: y z: z).
		x := Float fromIEEE32Bit: (bytes unsignedLongAt: 25 bigEndian: false).
		y := Float fromIEEE32Bit: (bytes unsignedLongAt: 29 bigEndian: false).
		y := 1.0 + (0.0 - y).
		vtxTexCoords at: i put: (Vector2 u: x v: y).
	].

	"Read in the number of faces"
	bytes := aFile next: 4.
	fCount := bytes unsignedLongAt: 1 bigEndian: false.
	(fCount <= 0) ifTrue: [
		aFile close.
		^nil].

	"Read past the faceDataCount value"
	aFile next: 4.
	(version = 0) 
		ifTrue: [ verticesPerFace := 0. ] 
		ifFalse: [bytes := aFile next: 4.
				verticesPerFace := bytes unsignedLongAt: 1 bigEndian: false].

	(verticesPerFace = 0) ifTrue: [
		faces := WriteStream on: (IntegerArray new: fCount*3).
		1 to: fCount do: [: i |
			bytes := aFile next: 4.
			w := bytes unsignedLongAt: 1 bigEndian: false.
			(w = 3) ifTrue: [
				bytes := aFile next: 4.
				x := (bytes unsignedLongAt: 1 bigEndian: false).
				bytes := aFile next: 4.
				y := (bytes unsignedLongAt: 1 bigEndian: false).
				bytes := aFile next: 4.
				z := (bytes unsignedLongAt: 1 bigEndian: false).
				faces nextPut: z; nextPut: y; nextPut: x.
			] ifFalse: [
				1 to: w do: [: j | aFile next: 4]
			].
		].
		faces := faces contents.
	].
	(verticesPerFace = 3) ifTrue: [
		faces := WriteStream on: (IntegerArray new: fCount*3).
		1 to: fCount do: [: i |
			bytes := aFile next: 4.
			x := (bytes unsignedLongAt: 1 bigEndian: false).
			bytes := aFile next: 4.
			y := (bytes unsignedLongAt: 1 bigEndian: false).
			bytes := aFile next: 4.
			z := (bytes unsignedLongAt: 1 bigEndian: false).
			faces nextPut: z; nextPut: y; nextPut: x.
		].
		faces := faces contents.
	].

	aFile close.
	^self buildMesh: vertices faces: faces normals: vtxNormals textureUV: vtxTexCoords textureMap: txtr.
]

{ #category : #parsing }
TLoadMDL >> scaleFactor [
	^3
]

{ #category : #parsing }
TLoadMDL >> spell: misspelled in: aDirectory [
	"Correct spelling for a potentially mis-spelled file in aDirectory"
	| corrected |
	corrected := aDirectory fileNames detect:[:any| any sameAs: misspelled].
	^aDirectory fullNameFor: corrected
]
