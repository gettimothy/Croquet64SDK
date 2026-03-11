Class {
	#name : #TIslandWriter,
	#superclass : #IslandWriter,
	#category : #'Croquet-Islands'
}

{ #category : #accessing }
TIslandWriter class >> archiveVersionID [
	^UUID fromString: '356c78ad-0b24-874c-ac2b-0bf957eced0f'
]

{ #category : #accessing }
TIslandWriter class >> objectVersionID [
	^UUID fromString: 'd94b7ef6-544c-4449-9dc5-f090ca42cea8'
]

{ #category : #exporting }
TIslandWriter >> exportFarRef: farRef [
	"Check if this is a global"
	| island globalName |
	island := farRef island.
	globalName := island globalNameAt: farRef ifAbsent:[nil].
	globalName ifNil:[^self exportProhibited: farRef].
	dataStream nextPut: CodeGlobalRef.
	self export: farRef island uid.
	self export: globalName.
	self export: (farRef send: #class) name.

]
