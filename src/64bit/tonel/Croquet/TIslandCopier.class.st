"
I am a facade for copying operations
"
Class {
	#name : #TIslandCopier,
	#superclass : #Object,
	#category : #'Croquet-Copier'
}

{ #category : #copying }
TIslandCopier class >> copy: anObject to: dstIsland [
	^self new copy: anObject to: dstIsland
]

{ #category : #copying }
TIslandCopier class >> version [
	^SmalltalkImage current isBigEndian ifTrue:['TCPY'] ifFalse:['YPCT'].
]

{ #category : #copying }
TIslandCopier >> copy: anObject to: dstIsland [
	| data |
	data := self export: anObject.
	^self import: data to: dstIsland.
]

{ #category : #copying }
TIslandCopier >> export: anObject [
	| exporter |
	exporter := TIslandCopyExporter new.
	exporter export: anObject.
	^exporter contents.
]

{ #category : #copying }
TIslandCopier >> import: data to: dstIsland [
	| importer |
	importer := dstIsland future new: TIslandCopyImporter.
	^importer future importData: data.

]
