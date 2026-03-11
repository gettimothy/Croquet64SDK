"
The TFormManager is created in the CroquetHarness, but is also used by the OpenGL object. The reason for this is the harness is used to create Islands and their contents, and OpenGL is used to render the contents, hence the TForm objects used to generate textures must be accessible from both.

TFormManager does a number of things:

- When rendering, it will look up the real TForm in the textureDictionary when provided with a TForm thumbnail.
- If a TForm is requested that is not in the textureDictionary, TFormManager will attempt to load a new copy in the following order:
	> Check the cache directory for a local copy with the name to the sha
	> Check the URL provided as part of the thumbnail object
	> Request a copy of the texture from the originator of the island.

- When it loads a new TForm it does the following:
	> Computes an SHA hash from the file
	> Generates a new TForm object that is placed into a Dictionary that is accessed by OpenGL
	> Loads a bitmap file into a Form that is part of a TForm
	> Generates a TForm thumb object and places the SHA hash into it. This is what is actually returned from the constructor.
	> Saves a copy of the file into the local cache with the name <sha hash value>
	> Saves a copy of the file into the remote super cache with the same name.

"
Class {
	#name : #TFormManager,
	#superclass : #Object,
	#instVars : [
		'textureDictionary',
		'findList',
		'sortedFindList',
		'mutex',
		'updateList',
		'cacheMgr',
		'loaderProcess',
		'loaderSema',
		'loaderDelay'
	],
	#classVars : [
		'Default'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TFormManager class >> clearDefault [
	self default: nil.
]

{ #category : #accessing }
TFormManager class >> default [
	^Default ifNil: [
		Default := self new. 
		TForm defaultTForm. 
		Default]
]

{ #category : #accessing }
TFormManager class >> default: aFormManager [
	Default := aFormManager
]

{ #category : #accessing }
TFormManager class >> generateSHA: byteArray [

	^(SecureHashAlgorithm new hashStream: (ReadStream on: byteArray)) radix:36.
]

{ #category : #loading }
TFormManager >> addFile: file mipmap: bMM shrinkFit: bSF extension: ext [
	"This is the guts of #addFileNamed:mipmap:shrinkFit:extention:.
	In my opinion, this is preferred interface, because it ought to be safe for any
	API to do operations with an already opened file. Only 'safe' operations (e.g.,
	those explicitly given permission by the user, or those that nag the user, should be allowed
	to open a file on my machine. Besides, the other method could be rewritten to use this one."
	| form tform sha contents |
	contents := file binary contentsOfEntireFile.
	"compute the sha hash"
	sha := TFormManager generateSHA: contents.
	"load the file into a Form"
	tform := textureDictionary at: sha ifAbsentPut:[
		form := Form fromBinaryStream: (ReadStream on:contents).
		form ifNotNil:[
			tform := TForm new 
							initializeSHA: sha 
							form: form 
							mipmap: bMM 
							shrinkFit: bSF 
							extension: ext 
							url: nil.
		] ifNil:[
			Transcript show:'Bad texture file - cannot load';cr.
			^ nil.
		].
		tform.
	].
	"copy the original file into the local cache"
	cacheMgr cache: contents to: sha.
	^tform thumb.
]

{ #category : #loading }
TFormManager >> addFileNamed: fName mipmap: bMM shrinkFit: bSF extension: ext [

	| file form tform fileName sha contents |
	"find the file"
	fileName := self findTextureFileName: fName.
	fileName ifNil:[ 
		Transcript show: 'Texture not found-  check the name.', fName;cr.
		fileName := self findTextureFileName: 'default.bmp'.
	].
	file := (FileStream readOnlyFileNamed: fileName)binary.
	contents := file contentsOfEntireFile.
	"compute the sha hash"
	sha := TFormManager generateSHA: contents.
	"load the file into a Form"
	tform := textureDictionary at: sha ifAbsentPut:[
		[
		  form := Form fromBinaryStream: (ReadStream on:contents).
		  form ifNotNil:[
			tform := TForm new initialize: sha form: form 
						mipmap: bMM shrinkFit: bSF extension: ext.
		  ] ifNil:[
			Transcript cr; show:'Bad texture file - cannot load'.
			^ nil.
		  ].
		] ifError: [ :msg | 
			Transcript cr; show:'Ignoring texture file: ', msg.
			^ nil.
		].
		tform.
	].
	"copy the original file into the local cache"
	cacheMgr cache: contents to: sha.
	^tform thumb.
]

{ #category : #accessing }
TFormManager >> at: shaName ifAbsentPut: block [

	^ textureDictionary at: shaName ifAbsentPut: block.
]

{ #category : #accessing }
TFormManager >> cacheManager [
	^cacheMgr
]

{ #category : #accessing }
TFormManager >> cacheManager: aCacheMgr [
	cacheMgr := aCacheMgr
]

{ #category : #initialize }
TFormManager >> destroy [
	self stopLoaderProcess.
]

{ #category : #accessing }
TFormManager >> findCount [
	^findList size
]

{ #category : #loading }
TFormManager >> findTextureFileName: fName [
	| path dir file pn paths files |
	"the following attempts to handle case issues in the various texture file names on Linux for now."
	" Generate a list in paths of ways that people have spelled file and directory names.
	Pending reorganization of the Contents directory!"
	pn := FileDirectory default.
	paths := OrderedCollection new.
	path := FileDirectory default fullNameFor: fName.
	dir := FileDirectory on: (FileDirectory dirPathFor: path).
	file := FileDirectory localNameFor: path.
	"three forms of the file name: FooBar, foobar and Foobar"
	files := OrderedCollection new.
	files add: file.
	files add: (file := file asLowercase).
	files add: file capitalized.
	"look in file's directory first"
	paths := files collect: [ :fn |
			dir pathFromURI: fn].
	"look in textures subdirectory second"
	#('Textures/' 'textures/') do: [ :casedName |
		paths := paths, (files collect: [ :fn |
			dir pathFromURI: casedName, fn]).
		].
	"if fName has no prefix, look in default Textures directories"
	(FileDirectory dirPathFor: fName) isEmpty ifTrue: [
		#('Textures/' 'textures/') do: [ :casedName |
			paths := paths, (files collect: [ :fn | 
				pn pathFromURI: casedName, fn])].
		#('Content/' 'content/') do: [ :casedDir |
			#('Textures/' 'textures/') do: [ :casedName |
				paths := paths, (files collect: [ :fn |
					pn pathFromURI: casedDir, casedName, fn])]].
		].

    "Also search in top-level Content/Textures directory"
    #('Textures/' 'textures/') do: [ :casedName |
		paths := paths, (files collect: [ :fn |
			pn pathFromURI: 'Content/', casedName, fn]).
		].
   
    "Also search in top-level Textures directory"
    #('Textures/' 'textures/') do: [ :casedName |
		paths := paths, (files collect: [ :fn |
			pn pathFromURI: casedName, fn]).
		].

	"Now search all the paths we constructed"
	paths do: [ :filePath | (FileStream isAFileNamed: filePath) ifTrue:[^filePath] ].
	^ nil.
"	CroquetData logError: 'Substituting default texture for missing texture file: : ', fName.
	^pn pathFromURI: 'Content/Textures/default.bmp'."
]

{ #category : #initialize }
TFormManager >> initialize [

	textureDictionary := Dictionary new.
	findList := Dictionary new.
	sortedFindList := SortedCollection sortBlock:[:a :b | a distance <= b distance].
	updateList := OrderedCollection new.
	mutex := TMutex new.
	cacheMgr := TFileCacheManager new.
	loaderSema := Semaphore new.
	loaderDelay := Delay forMilliseconds: 20.
	self startLoaderProcess.
]

{ #category : #'loader process' }
TFormManager >> loadNextTFF: tff [
	| data controller promise sha |
	"Look in the local file cache"
	self log: tff sha, ': Loading texture...'.
	data := cacheMgr find: tff sha.
	data ifNotNil:[
		"See if cache got corrupted"
		self log: tff sha, ': Found in file cache...'.
		sha := TFormManager generateSHA: data.
		sha = tff sha ifFalse:[
			self log: tff sha, ': Cache invalid (SHA mismatch)...'.
			cacheMgr delete: tff sha.
			data := nil]].
	data ifNotNil:[^self loadNextTFF: tff from: data].
	"Try to get data from a controller"
	controller := TIslandController controllerWithID: tff controllerID.
	controller ifNil:[
		"Try to find another controller later - if this texture is still used we'll get around to it"
		self log: tff sha, ': Controller went away...'.
		mutex critical:[
			findList removeKey: tff sha.
			sortedFindList remove: tff
		].
		^self
	].
	"Ask the controller for the data"
	self log: tff sha, ': Requesting sync...'.
	promise := controller sync: tff sha.
	promise wait.
	data := promise result.
	self log: tff sha, ': Sync complete...'.
	data ifNotNil:["Verify SHA"
		sha := TFormManager generateSHA: data.
		sha = tff sha ifFalse:[
			self log: tff sha, ': Data invalid (SHA mismatch)...'.
			data := nil].
	].
	data ifNil:[^self updateForm: nil tff: tff].
	cacheMgr cache: data to: tff sha.
	self log: tff sha, ': Installing texture...'.
	self loadNextTFF: tff from: data.

]

{ #category : #'loader process' }
TFormManager >> loadNextTFF: tff from: data [
	"Load the TForm from the given binary data"
	| form tform |
	form := [Form fromBinaryStream: data readStream] on: Error do:[:ex| ex return: nil].
	tform := TForm new initialize: tff sha form: form 
				mipmap: tff bMipmap shrinkFit: tff bShrinkFit 
				extension: tff extension.
	self updateForm: tform tff: tff.
]

{ #category : #loading }
TFormManager >> log: aString [
	false ifTrue:[
		WorldState addDeferredUIMessage: (MessageSend receiver: Transcript selector: #cr).
		WorldState addDeferredUIMessage: (MessageSend receiver: Transcript selector: #show: argument: aString).
	].

]

{ #category : #accessing }
TFormManager >> resolve: thumb distance: dist [
	" This returns the real TForm, if it is available. Otherwise, it adds the location info of the TForm to the findList and sortedFindList so that it can be loaded later. There are two search lists, the findList and the sortedFindList. The findList is a simple Dictionary used to determine if we are currently searching for this TForm. The sortedFindList is a SortedCollection sorting on the distance field of the TFormFind. If the thumb sha is not found in the findList then a new TFormFind is created and added to the findList and sortedFindList. If it already exists, then we compare the current distance to the previous TForm distance, and if the current is shorter, we reset this value in the TFormFind and force the sortedFindList to reSort, which will raise the probability that this object gets loaded sooner. If the value of the texture in the textureDictionary is nil, this means that we were unable to find the real texture, so just return the thumb.
DAS"

	| tff tf |
	tf := textureDictionary at: thumb sha ifAbsent:[nil].
	tf ifNotNil:[^tf].
	tff := findList at: thumb sha ifAbsent:[nil].
	tff ifNil:["Create new TFormFind for this texture"
		tff := TFormFind new initialize: thumb distance: dist.
		tff controllerID: Processor activeIsland controllerID.
		mutex critical:[
			findList at: tff sha put: tff.
			sortedFindList add: tff.
			loaderSema signal]].
	tff distance > dist ifTrue:["this texture is not closer to us, increase priority"
		mutex critical:[
			tff distance: dist.
			sortedFindList reSort.
		].
	].
	^thumb
]

{ #category : #'loader process' }
TFormManager >> runLoaderProcess [
	| tff |
	[true] whileTrue:[
		loaderSema wait.
		mutex critical:[tff := sortedFindList first].
		self loadNextTFF: tff.
	].
]

{ #category : #'loader process' }
TFormManager >> startLoaderProcess [
	self stopLoaderProcess.
	loaderProcess := self fork: #runLoaderProcess at: Processor userBackgroundPriority.
]

{ #category : #'loader process' }
TFormManager >> step [
	"If it needs it, give the loader process a time slice to execute"

	self findCount > 0 ifTrue: [
		loaderDelay wait.
	].
]

{ #category : #'loader process' }
TFormManager >> stopLoaderProcess [
	loaderProcess ifNotNil:[
		loaderProcess terminate.
		loaderProcess := nil.
	].
]

{ #category : #accessing }
TFormManager >> substituteForm: aTForm [
	"Substitute the given TForm in the form manager"
	mutex critical:[
		textureDictionary at: aTForm sha put: aTForm.
		updateList add: aTForm.
	].
]

{ #category : #'loader process' }
TFormManager >> updateForm: aTForm tff: tff [
	mutex critical:[
		"The following is written so that TForms that are substituted via #substituteForm: 
		will not be overwritten here if they have not been found anywhere"
		textureDictionary at: tff sha ifAbsentPut:[aTForm].
		findList removeKey: tff sha.
		sortedFindList remove: tff.
		aTForm ifNotNil:[updateList add: aTForm].
	].
]

{ #category : #accessing }
TFormManager >> updateList: ogl [
	updateList size= 0 ifTrue:[^self].
	ogl updateTextures: updateList.
	updateList := OrderedCollection new.
]
