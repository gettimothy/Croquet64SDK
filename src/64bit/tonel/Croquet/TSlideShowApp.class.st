"
(c) 2006 Qwaq Inc. TSlideShowApp utilizez the Croquet messaging mechanism to synchronize the (otherwise non-replicated) simple slideshow. It is an example for how an app can utilize Croquet messaging to provide a limited amount of synchronized execution.

"
Class {
	#name : #TSlideShowApp,
	#superclass : #TSimpleSlideShow,
	#category : #'Croquet-Embed'
}

{ #category : #'class initialization' }
TSlideShowApp class >> initialize [
	"TSlideShowApp initialize"
	TEmbeddedApp registerApp: self.
]

{ #category : #display }
TSlideShowApp >> displayFirstImage [
	"Update my image and notify the other instances"
	super displayFirstImage.
	"Note: It is important to keep in mind that the other users may not have the image with the file name we are using here. We could avoid this by broadcasting the entire image data but that would be both, way too big, and not be a very realistic example of making a non-replicated app work in Croquet. Basically, what you see here is the tradeoffs you need to deal with - and if the image isn't on the other machine, well then you won't see it."
	app future signal: #updateImage with: imageName.
]

{ #category : #display }
TSlideShowApp >> displayNextImage [
	"Update my image and notify the other instances"
	super displayNextImage.
	"Note: It is important to keep in mind that the other users may not have the image with the file name we are using here. We could avoid this by broadcasting the entire image data but that would be both, way too big, and not be a very realistic example of making a non-replicated app work in Croquet. Basically, what you see here is the tradeoffs you need to deal with - and if the image isn't on the other machine, well then you won't see it."
	app future signal: #updateImage with: imageName.
]

{ #category : #display }
TSlideShowApp >> displayPrevImage [
	"Update my image and notify the other instances"
	super displayPrevImage.
	"Note: It is important to keep in mind that the other users may not have the image with the file name we are using here. We could avoid this by broadcasting the entire image data but that would be both, way too big, and not be a very realistic example of making a non-replicated app work in Croquet. Basically, what you see here is the tradeoffs you need to deal with - and if the image isn't on the other machine, well then you won't see it."
	app future signal: #updateImage with: imageName.
]

{ #category : #initialize }
TSlideShowApp >> initializeEvents [
	"Set up the event handling mechanism"
	super initializeEvents.
	"This is the event we use for slide show synchronization"
	self startScript: #onUpdateImage: when:{app. #updateImage}.
]

{ #category : #events }
TSlideShowApp >> onUpdateImage: fileName [
	"Update the app to display the image with the given file name"
	imageName = fileName ifTrue:[^self]. "already showing"
	imageName := fileName.
	self displayImage.
]
