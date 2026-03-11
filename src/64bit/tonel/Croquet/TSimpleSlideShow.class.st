"
(c) 2006 Qwaq Inc. TSimpleSlideShow is an example showing how to do a NON-replicated embedded app. TSimpleSlideShow will display pictures from the contents of a local folder which can (and typically will) be different from user to user. It also filters events based on the user ID meaning that if you click on the slide show only your local view will change. Remember, this is an example, it may not be useful to you.

Instance variables:
	imageFolder		<FileDirectory>	The directory to use
	imageName		<String>			The name of the currently displayed image.
"
Class {
	#name : #TSimpleSlideShow,
	#superclass : #TEmbeddableApp,
	#instVars : [
		'imageFolder',
		'imageName'
	],
	#category : #'Croquet-Embed'
}

{ #category : #'class initialization' }
TSimpleSlideShow class >> initialize [
	"TSimpleSlideShow initialize"
	TEmbeddedApp registerApp: self.
]

{ #category : #display }
TSimpleSlideShow >> displayFirstImage [
	| fileNames |
	fileNames := (imageFolder fileNamesMatching: '*.gif;*.jpg;*.bmp;*.png') asArray sort.
	imageName := fileNames at: 1.
	self displayImage.
]

{ #category : #display }
TSimpleSlideShow >> displayImage [
	"Display the current image"
	| image form fileName displayString |
	fileName := imageFolder fullNameFor: imageName.
	image := [Form fromFileNamed: fileName] on: Error do:[:ex| 
		displayString := fileName asString, ex description.
		ex return: nil].
	form := self displayForm.
Transcript show: form extent.
Transcript show: '
'.
	form fillWhite.
	"This won't look great, but hey..."
	image ifNotNil:[image displayScaledOn: form].
	displayString ifNotNil:[
		displayString asDisplayText displayOn: form.
	].
	self invalidate.
	self forceDisplayUpdate.
]

{ #category : #display }
TSimpleSlideShow >> displayNextImage [
	| fileNames nextIndex |
	fileNames := (imageFolder fileNamesMatching: '*.gif;*.jpg;*.bmp;*.png') asArray sort.
	nextIndex := (fileNames indexOf: imageName) \\ fileNames size + 1.
	imageName := fileNames at: nextIndex.
	self displayImage.
]

{ #category : #display }
TSimpleSlideShow >> displayPrevImage [
	| fileNames nextIndex |
	fileNames := (imageFolder fileNamesMatching: '*.gif;*.jpg;*.bmp;*.png') asArray sort.
	nextIndex := ((fileNames indexOf: imageName) - 2) \\ fileNames size + 1.
	imageName := fileNames at: nextIndex.
	self displayImage.
]

{ #category : #initialize }
TSimpleSlideShow >> newFrom: appData [
	imageFolder := FileDirectory on: (FileDirectory pathFromURI: appData).
	self displayFirstImage. 
]

{ #category : #events }
TSimpleSlideShow >> onMouseEvent: event [
	"Filter out clicks if we're running local so that another user cannot change our view"
	(event at: 4) = userID ifFalse:[^nil].
	"Second, filter out all but the mouseDown events"
	(event at: 1) = #mouseDown ifFalse:[^nil].
	(event at: 3) = 1
		ifTrue: [ self displayPrevImage ].
	(event at: 3) = 4
		ifTrue: [ self displayNextImage ].

]

{ #category : #display }
TSimpleSlideShow >> redraw [
	"We don't keep enough state here to redraw anything so just clear the background"
	self displayForm fillWhite.
	self invalidate.
	self forceDisplayUpdate.
]
