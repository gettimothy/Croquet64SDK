"
The importer is responsible for restoring a binary blueprint created by an exporter.
"
Class {
	#name : #TIslandCopyImporter,
	#superclass : #Object,
	#instVars : [
		'refMap',
		'shapeMap',
		'reshapeMap',
		'attributes'
	],
	#category : #'Croquet-Copier'
}

{ #category : #accessing }
TIslandCopyImporter >> addAttribute: attrName value: value [
	attributes at: attrName put: value.
]

{ #category : #accessing }
TIslandCopyImporter >> attributeAt: key [
	^attributes at: key
]

{ #category : #accessing }
TIslandCopyImporter >> attributeAt: key ifAbsent: aBlock [
	^attributes at: key ifAbsent: aBlock
]

{ #category : #importing }
TIslandCopyImporter >> checkVersion: aStream [
	| version |
	version := (aStream next: 4) asString.
	version = TIslandCopier version ifTrue:[^false]. "no byte reversal"
	version = TIslandCopier version reversed ifTrue:[^true]. "do byte reversal"
	^self error:'Invalid version info'
]

{ #category : #importing }
TIslandCopyImporter >> import: dataSet [
	| indexedSize instSize inst instShape instClass remap |
	dataSet binary ifNotNil:[^dataSet binary].
	indexedSize := dataSet indexedSize.
	instShape := dataSet instShape.
	instClass := dataSet refClass.
	instSize := instShape size. 

	remap := shapeMap at: instClass ifAbsentPut:[instShape ~= instClass allInstVarNames].
	indexedSize = 0
		ifTrue:[inst := instClass basicNew]
		ifFalse:[inst := instClass basicNew: indexedSize].
	refMap at: dataSet put: inst.
	remap ifTrue:[
		self import: dataSet migratingTo: inst.
	] ifFalse:[
		1 to: instSize do:[:i|
			inst instVarAt: i put: (self remap: (dataSet at: i)).
		].
	].
	1 to: indexedSize do:[:i|
		inst basicAt: i put: (self remap: (dataSet at: instSize+i)).
	].
	^inst postImportFromIslandCopier: self
]

{ #category : #importing }
TIslandCopyImporter >> import: dataSet migratingTo: newInstance [
	"Import the given data set migrating to a reshaped instance of the original class described in the data set"
	| map value mapped |
	map := reshapeMap at: newInstance class ifAbsentPut:[
		map := newInstance class allInstVarNames.
		dataSet instShape collect:[:iv| map indexOf: iv]].
	1 to: dataSet size do:[:i|
		value := self remap: (dataSet at: i).
		mapped := map at: i.
		mapped > 0 ifTrue:[newInstance instVarAt: mapped put: value].
	].

]

{ #category : #importing }
TIslandCopyImporter >> importData: data [
	^self importStream: data readStream
]

{ #category : #importing }
TIslandCopyImporter >> importStream: aStream [
	| unzip count classes shapes sz string data swapEnds |
	swapEnds := self checkVersion: aStream.
	unzip := GZipReadStream on: aStream.
	"Read class names and shapes"
	count := unzip nextUInt32.
	classes := Array new: count.
	shapes := Array new: count.
	1 to: count do:[:i|
		sz := unzip nextUInt32.
		string := (unzip next: sz) asString asSymbol.
		classes at: i put: (Smalltalk at: string).
		sz := unzip nextUInt32.
		string := (unzip next: sz) asString.
		shapes at: i put: (Scanner new scanFieldNames: string).
	].
	"read data"
	count := unzip nextUInt32.
	data := Array new: count.
	1 to: count do:[:i| data at: i put: TIslandCopyData new].
	1 to: count do:[:i|
		(data at: i) importDataFrom: unzip classMap: classes shapeMap: shapes refMap: data swapEnds: swapEnds.
	].
	^self import: data last
]

{ #category : #initialize }
TIslandCopyImporter >> initialize [
	refMap := IdentityDictionary new: 10000.
	shapeMap := IdentityDictionary new: 200.
	reshapeMap := IdentityDictionary new: 100.
	attributes := IdentityDictionary new.
]

{ #category : #importing }
TIslandCopyImporter >> remap: dataSet [
	"Remap the given object to an export data reference"
	dataSet class == TIslandCopyData ifFalse:[^dataSet].
	^refMap at: dataSet ifAbsent:[self import: dataSet].
]
