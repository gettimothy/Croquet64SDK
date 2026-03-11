Class {
	#name : #TLoadOBJ,
	#superclass : #Object,
	#instVars : [
		'scale',
		'vertices',
		'normals',
		'textureUV',
		'faces',
		'materials',
		'frame'
	],
	#category : #'Croquet-Import'
}

{ #category : #'class initialization' }
TLoadOBJ class >> initializeWithFileName: fileName [
	^ self new initializeWithFileName: fileName
]

{ #category : #'class initialization' }
TLoadOBJ class >> initializeWithFileName: fileName scale: scl [
	^ self new initializeWithFileName: fileName scale: scl
]

{ #category : #meshing }
TLoadOBJ >> buildMesh [
	| faceGroups materialList vertexBuffer normalBuffer texCoordBuffer index selectedFaces sz count indexBuffer |
	sz := faces size * 3.
	vertexBuffer := Vector3Array ofSize: sz.
	normalBuffer := Vector3Array ofSize: sz.
	texCoordBuffer := Vector2Array ofSize: sz.
	faceGroups := OrderedCollection new.
	materialList := OrderedCollection new.

	count := 0.
	materials keysAndValuesDo: [:matName :mat |
		materialList add: mat.
		faceGroups add: materialList size.

		selectedFaces := faces select: [:face | face materialName = matName].
		indexBuffer := IntegerArray ofSize: selectedFaces size * 3.

		selectedFaces withIndexDo: [:face :i |
			1 to: 3 do: [:j |
				index := ((i-1) * 3 + j).
				vertexBuffer at: count + index put: (vertices at: (face vertexIndices at: j)) * scale.
				normalBuffer at: count + index put: (normals at: (face normalIndices at: j)).

				face textureUVIndices isEmpty ifFalse: [
					texCoordBuffer at: count + index put: (textureUV at: (face textureUVIndices at: j)).
				].
				indexBuffer at: index put: count + index - 1.
			].
		].
		count := count + indexBuffer size.
		faceGroups add: indexBuffer.
	].

	^ TMesh 
		triMeshWithVertices: vertexBuffer
		alias: nil
		norms: normalBuffer
		textureUV: texCoordBuffer
		faceGroups: faceGroups
		material: (TMaterial new subMaterialList: materialList).
]

{ #category : #accessing }
TLoadOBJ >> faces [
	^ faces
]

{ #category : #accessing }
TLoadOBJ >> frame [
	^ frame ifNil: [ frame := self buildMesh ]
]

{ #category : #initialize }
TLoadOBJ >> initialize [
	super initialize.
	scale := 1.0.
	vertices := OrderedCollection new.
	normals := OrderedCollection new.
	textureUV := OrderedCollection new.
	faces := OrderedCollection new.
	materials := Dictionary new.
]

{ #category : #initialize }
TLoadOBJ >> initializeWithFileName: fileName [
	self initializeWithFileName: fileName scale: 1.0.
]

{ #category : #initialize }
TLoadOBJ >> initializeWithFileName: fileName scale: scl [
	| fileStream |

	" Load the .obj file. "
	fileStream := (CrLfFileStream readOnlyFileNamed: fileName) ascii.
	scale := scl.

	[self parseStream: fileStream] ensure: [fileStream close].
]

{ #category : #parsing }
TLoadOBJ >> loadTexture: fileName [

	^ TTexture new initializeWithFileName: fileName mipmap: true shrinkFit: false
]

{ #category : #parsing }
TLoadOBJ >> makeColor: args [

	^ VectorColor
			r: args second asNumber
			g: args third asNumber
			b: args fourth asNumber
			a: 1.0
]

{ #category : #parsing }
TLoadOBJ >> makeFace: args [

	| face indices |
	face := TOBJFace new.

	2 to: args size do: [:i |
		indices := (args at: i) findTokens: $/.
		indices size = 1 ifTrue: [ 
			face addVertex: (indices at: 1) texture: nil normal: nil.
		].
		indices size = 2 ifTrue: [
			((args at: i) includesSubString: '//') ifTrue: [
				face addVertex: (indices at: 1) texture: nil normal: (indices at: 2).
			] ifFalse: [
				face addVertex: (indices at: 1) texture: (indices at: 2) normal: nil.
			].
		].
		indices size = 3 ifTrue: [
			face addVertex: (indices at: 1) texture: (indices at: 2) normal: (indices at: 3).
		].
	].

	^ face
]

{ #category : #parsing }
TLoadOBJ >> makeNormal: args [
	| normal |
	normal := Vector3
				x: (args at: 2) asNumber
				y: (args at: 3) asNumber
				z: (args at: 4) asNumber.

	normals add: normal.
]

{ #category : #parsing }
TLoadOBJ >> makeTextureUV: args [
	textureUV add: (Vector2
						u: (args at: 2) asNumber
						v: 1.0 + (0.0 - (args at: 3) asNumber)).
]

{ #category : #parsing }
TLoadOBJ >> makeVector3: fileStream [

	^ Vector3
		x: (fileStream upTo: Character space) asNumber
		y: (fileStream upTo: Character space) asNumber
		z: (fileStream upTo: Character cr) asNumber
]

{ #category : #parsing }
TLoadOBJ >> makeVertex: args [
	| vertex |
	vertex := Vector3
				x: (args at: 2) asNumber
				y: (args at: 3) asNumber
				z: (args at: 4) asNumber.
	vertices add: vertex.
]

{ #category : #accessing }
TLoadOBJ >> materials [
	^ materials
]

{ #category : #accessing }
TLoadOBJ >> normals [
	^ normals
]

{ #category : #parsing }
TLoadOBJ >> parseMtlFile: fileName [

	| fileStream tokens currentMaterial localDir file |
	fileStream := (CrLfFileStream readOnlyFileNamed: fileName) ascii.
	localDir := fileStream directory pathName.

	[ fileStream atEnd ] whileFalse: [
		tokens := fileStream nextLine findTokens: Character separators.
		tokens isEmpty ifFalse: [
			tokens first asSymbol caseOf: {
				[ #newmtl ] -> [ "New Material"
					tokens second ifNotNilDo: [:name |
						currentMaterial := materials at: name ifAbsentPut: TMaterial new.
					].
				].

				[ #Ns ] -> [ "Shininess"
					currentMaterial shininess: tokens second asNumber asFloat.
				].

				[ #Ka ] -> [ "Ambient Color"
					currentMaterial ambientColor: (self makeColor: tokens).
				].

				[ #Kd ] -> [ "Diffuse Color"
					currentMaterial diffuseColor: (self makeColor: tokens).
				].

				[ #Ks ] -> [ "Specular Color"
					currentMaterial specularColor: (self makeColor: tokens).
				].

				[ #'map_Kd' ] -> [ "Texture Map"
					file := FileDirectory pathFrom: {localDir. tokens last}.
					currentMaterial texture: (self loadTexture: file).
				].
					
			} otherwise: [].
		].
	].
]

{ #category : #parsing }
TLoadOBJ >> parseStream: fileStream [

	| face localDir txt useMaterial tokens currentMaterial |
	localDir := fileStream directory pathName.

	" Loop through each line of the file. "
	[ fileStream atEnd ] whileFalse: [
		tokens := fileStream nextLine findTokens: Character separators.
		tokens isEmpty ifFalse: [
			tokens first asSymbol caseOf: {
				[ #v ] -> [ "Vertex"
					self makeVertex: tokens.
				].

				[ #vn ] -> [ "Vertex Normals"
					self makeNormal: tokens.
				].

				[ #vt ] -> [ "Texture Coordinates"
					self makeTextureUV: tokens.
				].

				[ #g ] -> [ "Group"
					"Ignoring for now"
				].

				[ #mtllib ] -> [ "Material Library"
					self parseMtlFile: (FileDirectory pathFrom: {localDir. tokens second}).
				].

				[ #usemtl ] -> [ "Use Material"
					useMaterial := tokens second.
				].

				[ #usemap ] -> [ "Use Texture Map"
					txt := self loadTexture: (FileDirectory pathFrom: {localDir. tokens second}).
					currentMaterial := materials at: useMaterial ifAbsentPut: [ TMaterial new ].
					currentMaterial ifNotNilDo: [:mat | mat texture: txt].
				].

				[ #f ] -> [ "Face"
					face := self makeFace: tokens.
					useMaterial ifNotNilDo: [:m | face materialName: m].
					faces add: face.
				].
			} otherwise: [].
		].
	].

	self triangulateFaces.

	" Print some info. "
	true ifTrue: [
		Transcript show: 'Vertices read: ', vertices size; cr.
		Transcript show: 'Normals read: ', normals size; cr.
		Transcript show: 'TextureUV read: ', textureUV size; cr.
		Transcript show: 'Faces read: ', faces size; cr.
	].
]

{ #category : #accessing }
TLoadOBJ >> textureUV [
	^ textureUV
]

{ #category : #parsing }
TLoadOBJ >> triangulateFaces [

	| newFaces |
	newFaces := OrderedCollection new.

	faces do: [:face | newFaces addAll: face triangulate ].
	faces := newFaces.
]

{ #category : #accessing }
TLoadOBJ >> vertices [
	^ vertices
]
