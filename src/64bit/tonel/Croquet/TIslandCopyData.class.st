"
Represents a blueprint version of data for efficient storage and reconstruction.
"
Class {
	#name : #TIslandCopyData,
	#superclass : #Object,
	#instVars : [
		'id',
		'refClass',
		'instShape',
		'indexedSize',
		'binary',
		'data'
	],
	#category : #'Croquet-Copier'
}

{ #category : #'instance creation' }
TIslandCopyData class >> new [
	^self new: 0
]

{ #category : #'instance creation' }
TIslandCopyData class >> new: n [
	^self basicNew initialize: n
]

{ #category : #accessing }
TIslandCopyData >> at: index [
	^data at: index
]

{ #category : #accessing }
TIslandCopyData >> at: index put: value [
	^data at: index put: value
]

{ #category : #accessing }
TIslandCopyData >> binary [
	^binary
]

{ #category : #accessing }
TIslandCopyData >> binary: anObject [
	binary := anObject.
]

{ #category : #accessing }
TIslandCopyData >> binarySize [
	^4 "id" + 4 "class-id" + 4 "indexed-size" +
		(binary ifNil:[self size*4] ifNotNil:[binary byteSize])
]

{ #category : #exporting }
TIslandCopyData >> exportDataOn: byteStream classMap: classMap swapEnds: aBool [
	byteStream nextUInt32Put: (classMap at: refClass).
	"Note: instShape/instSize is implicit in class map"
	byteStream nextUInt32Put: indexedSize.
	binary ifNotNil:[
		aBool ifTrue:[binary swapEndianness].
		binary class isBytes
			ifTrue:[byteStream nextPutAll: binary asByteArray]
			ifFalse:[byteStream storeWordsFrom: binary].
		aBool ifTrue:[binary swapEndianness].
		^self].
	1 to: data size do:[:i|
		(data at: i) exportReferenceOnIslandCopier: byteStream classMap: classMap.
	].
]

{ #category : #exporting }
TIslandCopyData >> exportOnIslandCopier: copier [
	^copier exportProhibited: self
]

{ #category : #exporting }
TIslandCopyData >> exportReferenceOnIslandCopier: byteStream classMap: classMap [
	byteStream nextUInt32Put: id.
]

{ #category : #accessing }
TIslandCopyData >> id [
	^id
]

{ #category : #accessing }
TIslandCopyData >> id: anObject [
	id := anObject
]

{ #category : #exporting }
TIslandCopyData >> importDataFrom: byteStream classMap: classMap shapeMap: shapeMap refMap: refMap swapEnds: swapEnds [
	| classID obj refID |
	classID := byteStream nextUInt32.
	refClass := classMap at: classID.

	instShape := shapeMap at: classID.
	indexedSize := byteStream nextUInt32.
	refClass isPointers ifFalse:[
		"binary blurb of data"
		binary := refClass basicNew: indexedSize.
		refClass isBytes 
			ifTrue:[byteStream nextBytesInto: binary]
			ifFalse:[byteStream readWordsInto: binary].
		swapEnds ifTrue:[binary swapEndianness].
		^self].
	"non-binary data (pointers)"
	data := Array new: (instShape size + indexedSize).
	1 to: data size do:[:i|
		refID := byteStream nextUInt32.
		refID = 0 ifTrue:[
			classID := byteStream nextUInt32.
			obj := (classMap at: classID) decodeFromIslandCopierStream: byteStream.
		] ifFalse:[
			obj := refMap at: refID.
		].
		data at: i put: obj.
	].
]

{ #category : #accessing }
TIslandCopyData >> indexedSize [
	^indexedSize
]

{ #category : #accessing }
TIslandCopyData >> indexedSize: aNumber [
	indexedSize := aNumber.
]

{ #category : #initialize }
TIslandCopyData >> initialize: n [
	n = 0 ifTrue:[data := #()] ifFalse:[data := Array new: n].
]

{ #category : #accessing }
TIslandCopyData >> instShape [
	^instShape
]

{ #category : #accessing }
TIslandCopyData >> instShape: aNumber [
	instShape := aNumber.
]

{ #category : #printing }
TIslandCopyData >> printOn: aStream [
	super printOn: aStream.
	aStream nextPut:$(;
		nextPutAll: refClass name;
		nextPut: $).
]

{ #category : #accessing }
TIslandCopyData >> refClass [
	^refClass
]

{ #category : #accessing }
TIslandCopyData >> refClass: aClass [
	refClass := aClass.
]

{ #category : #accessing }
TIslandCopyData >> size [
	^data size
]

{ #category : #printing }
TIslandCopyData >> storeBinaryXMLOn: writer [
	| str |
false ifTrue:[
	binary class isWords ifTrue:[
		str := self wordStringOf: binary.
	] ifFalse:[
		str := String new: binary basicSize.
		str replaceFrom: 1 to: str size with: binary startingAt: 1.
	].
	str := (Base64MimeConverter mimeEncode: (ReadStream on: str)) contents.
	writer attribute: 'encoding' value:'base64'.
	writer attribute: 'order' value: Smalltalk endianness.
	writer attribute: 'data' value: str.
].
	writer endEmptyTag: refClass name.
]

{ #category : #printing }
TIslandCopyData >> storeXMLOn: writer [
	| obj instSize |
	writer startTag: refClass name.
	writer attribute:'id' value: id abs asString.
	id < 0 ifTrue:[^writer endEmptyTag: refClass name].
	id := id negated.
	binary ifNotNil:[^self storeBinaryXMLOn: writer].
	writer endTag.
	instSize := instShape size.
	instShape keysAndValuesDo:[:i :attr|
		(obj := self at: i) ifNil:[
			writer startTag: attr; endEmptyTag: attr.
		] ifNotNil:[
			obj class == TIslandCopyData ifTrue:[
				writer startTag: attr; endTag.
				obj storeXMLOn: writer.
				writer endTag: attr.
			] ifFalse:[
				writer startTag: attr.
				writer attribute: 'value' value: obj asString.
				writer endEmptyTag: attr.
			].
		].
	].
	(indexedSize > 0) ifTrue:[
		writer startTag:'indexed-values'; endTag.
		1 to: indexedSize do:[:i|
			(obj := self at: instSize+i) ifNotNil:[
				obj class == TIslandCopyData ifTrue:[
					obj storeXMLOn: writer.
				] ifFalse:[
					writer startTag: obj class name.
					writer attribute: 'value' value: obj asString.
					writer endEmptyTag: obj class name.
				].
			].
		].
		writer endTag:'indexed-values'.
	].
	writer endTag: refClass name.
]

{ #category : #printing }
TIslandCopyData >> wordBitsOf: string as: wordClass [
	| str src dst bits |
	str := Base64MimeConverter mimeDecode: string as: String.
	bits := wordClass new: (str size // 4).
	src := Form new hackBits: str.
	dst := Form new hackBits: bits.
	src displayOn: dst.
	^bits
]

{ #category : #printing }
TIslandCopyData >> wordStringOf: bits [
	| str src dst |
	str := String new: bits basicSize * 4.
	src := Form new hackBits: bits.
	dst := Form new hackBits: str.
	src displayOn: dst.
	^str
]
