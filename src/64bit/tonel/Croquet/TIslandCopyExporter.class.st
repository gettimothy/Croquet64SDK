"
The exporter is responsible for create a binary blueprint of the object to copy.
"
Class {
	#name : #TIslandCopyExporter,
	#superclass : #Object,
	#instVars : [
		'lvl',
		'shapeMap',
		'byteSize',
		'refMap',
		'dataStream'
	],
	#category : #'Croquet-Copier'
}

{ #category : #'instance creation' }
TIslandCopyExporter class >> copy: anObject to: anIsland [
	"Create a copy of onObject in anIsland"
	^self new copy: anObject to: anIsland
]

{ #category : #accessing }
TIslandCopyExporter >> contents [
	"Answer the binary contents of the exporter"
	^ByteArray streamContents:[:s| self writeDataOn: s].
]

{ #category : #accessing }
TIslandCopyExporter >> export: anObject [
	^anObject exportOnIslandCopier: self
]

{ #category : #exporting }
TIslandCopyExporter >> exportFarRef: aFarRef [
	^self error: 'Cannot export far refs'
]

{ #category : #exporting }
TIslandCopyExporter >> exportLiteral: value [
	^value
]

{ #category : #exporting }
TIslandCopyExporter >> exportObject: anObject [
	"Export some generic object"
	| saved instSize indexedSize data instShape |
	saved := anObject objectToExportOnIslandCopier prepareToExportOnIslandCopier: self.
	lvl := lvl + 1.
	instShape := shapeMap at: saved class ifAbsentPut:[saved class allInstVarNames asArray].
	instSize := instShape size.
	indexedSize := saved basicSize.

	saved class isPointers ifTrue:[
		data := TIslandCopyData new: (instSize + indexedSize).
		byteSize := byteSize + (4+data basicSize * 4).
		data refClass: saved class.
		data instShape: instShape.
		data indexedSize: indexedSize.
		refMap at: anObject put: data.
		1 to: instSize do:[:i| data at: i put: (self remap: (saved instVarAt: i))].
		1 to: indexedSize do:[:i| data at: instSize+i put: (self remap: (saved basicAt: i))].
	] ifFalse:[
		data := TIslandCopyData new.
		byteSize := byteSize + (4 * 4).
		data refClass: saved class.
		data instShape: instShape.
		data indexedSize: indexedSize.
		data binary: saved.
		saved class isBytes 
			ifTrue:[byteSize := byteSize + saved basicSize]
			ifFalse:[byteSize := byteSize + (saved basicSize * 4)].
		refMap at: anObject put: data.
	].
	dataStream nextPut: data.
	data id: dataStream position.
	lvl := lvl - 1.
	^data
]

{ #category : #exporting }
TIslandCopyExporter >> exportOnIslandCopier: copier [
	^copier exportProhibited: self
]

{ #category : #exporting }
TIslandCopyExporter >> exportProhibited: anObject [
	^self error: anObject class name, ' cannot be exported'.
]

{ #category : #exporting }
TIslandCopyExporter >> exportTFarRef: aFarRef [
	^self error: 'Cannot export far refs'
]

{ #category : #initialize }
TIslandCopyExporter >> initialize [
	refMap := IdentityDictionary new: 10000.
	shapeMap := IdentityDictionary new: 500.
	dataStream := ReadWriteStream on: (Array new: 1000).
	lvl := -1.
	byteSize := 0.
]

{ #category : #exporting }
TIslandCopyExporter >> literalClasses [
	^{UndefinedObject. True. False. Character. Float.  SmallFloat64. SmallInteger. 
		Symbol. ByteSymbol. WideSymbol}
]

{ #category : #private }
TIslandCopyExporter >> remap: anObject [
	"Remap the given object to an export data reference"
	^refMap at: anObject ifAbsentPut:[anObject exportOnIslandCopier: self].
]

{ #category : #accessing }
TIslandCopyExporter >> writeDataOn: file [
	| stream classMap shapeString count |
	file binary.
	file nextPutAll: TIslandCopier version asByteArray.
	stream := GZipWriteStream on: file.

	"Write class names and shapes"
	classMap := IdentityDictionary new.
	self literalClasses do:[:cls| shapeMap at: cls put: #()].
	stream nextUInt32Put: shapeMap size.
	shapeMap keysAndValuesDo:[:cls :clsShape|
		stream nextUInt32Put: cls name size.
		stream nextPutAll: cls name asByteArray.
		shapeString := String streamContents:[:s|
			clsShape do:[:iv| s nextPutAll: iv] separatedBy:[s space].
		].
		stream nextUInt32Put: shapeString size.
		stream nextPutAll: shapeString asByteArray.
		classMap at: cls put: (classMap size+1).
	].
	"Store data"
	count := dataStream position.
	stream nextUInt32Put: count.
	dataStream position: 0.
	1 to: count do:[:i|
		dataStream next exportDataOn: stream classMap: classMap swapEnds: false.
	].

	stream close.
	^file contents
]
