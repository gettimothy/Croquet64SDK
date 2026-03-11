Class {
	#name : #TIslandReader,
	#superclass : #IslandReader,
	#category : #'Croquet-Islands'
}

{ #category : #'class initialization' }
TIslandReader class >> archiveVersionID [
	^TIslandWriter archiveVersionID
]

{ #category : #'class initialization' }
TIslandReader class >> objectVersionID [
	^TIslandWriter objectVersionID
]

{ #category : #importing }
TIslandReader >> importGlobalRef [
	| className uid globalName |
	uid := self importNext.
	globalName := self importNext.
	className := self importNext.
	uid. globalName. className.
	^nil

]

{ #category : #importing }
TIslandReader >> importTForm [
	| extent fileName bMM bSF ext form pngStream pngForm |
	fileName := self importNext.
	extent := self importNext.
	bMM := self importNext.
	bSF := self importNext.
	ext := self importNext.
	archive ifNil:[
		pngForm := Form extent: extent depth: 32.
		pngForm fillWhite.
	] ifNotNil:[
		progressBar ifNotNil:[progressBar value: 'Loading ', fileName].
		pngStream := (archive memberNamed: fileName) contentStream binary.
		pngForm := (PNGReadWriter on: pngStream) nextImage.
	].
	form := TForm new initialize: fileName form: pngForm mipmap: bMM shrinkFit: bSF extension: ext.
	^form

]
