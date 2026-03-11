"
TWindowButtons is a frame that creates and positions the buttons at the top of the window.
"
Class {
	#name : #TWindowButtons,
	#superclass : #TGroup,
	#instVars : [
		'extent',
		'gotoButton',
		'killButton',
		'openButton',
		'grabButton',
		'cameraButton'
	],
	#category : #'Croquet-Window'
}

{ #category : #accessing }
TWindowButtons >> cameraButton [
	^cameraButton
]

{ #category : #accessing }
TWindowButtons >> cameraButton: aButton [
	cameraButton ifNotNil:[self removeChild: cameraButton].
	cameraButton := aButton.
	cameraButton ifNotNil:[self addChild: cameraButton].
]

{ #category : #accessing }
TWindowButtons >> disable [

	frameChildren do:[ :fc | fc disable.].
"	grabButton disable.
	gotoButton disable.
	killButton disable.
	openButton disable.
	cameraButton disable."

]

{ #category : #accessing }
TWindowButtons >> enable [

	frameChildren do:[ :fc | fc enable.].
"
	grabButton enable.
	gotoButton enable.
	killButton enable.
	openButton enable.
	cameraButton enable."

]

{ #category : #initialize }
TWindowButtons >> extent: ext [

	| height |
	height := 0.55.

	gotoButton translation:(Vector3 x: 0 y: ext y/2.0+height+0.25 z:0.0).
	grabButton translation:(Vector3 x: ext x/4.0 y: ext y/2.0+height z:0.0).
	cameraButton translation:(Vector3 x: ext x/-4.0 y: ext y/2.0+height z:0.0).
	killButton translation:(Vector3 x: ext x/-2.0 y: ext y/2.0+height z:0.0).
	openButton translation:(Vector3 x: ext x/2.0 y: ext y/2.0+height z:0.0).


]

{ #category : #accessing }
TWindowButtons >> gotoButton [
	^gotoButton
]

{ #category : #accessing }
TWindowButtons >> gotoButton: aButton [
	gotoButton ifNotNil:[self removeChild: gotoButton].
	gotoButton := aButton.
	gotoButton ifNotNil:[self addChild: gotoButton].
]

{ #category : #accessing }
TWindowButtons >> grabButton [
	^grabButton
]

{ #category : #accessing }
TWindowButtons >> grabButton: bool [
 
	grabButton switch: bool.

]

{ #category : #accessing }
TWindowButtons >> initializeWithWindow: win extent: ext [

	| tframe tframe2 |

"----------------------- goto button -----------------"

	tframe := TButton createNewWithFileName: (FileDirectory pathFromURI: 'Content/Widgets/arrow.ASE') scale: 1.0.
	gotoButton := TButton new initializeWithFrame: tframe.
	gotoButton target: win action: #gotoWindow:.

"----------------------- kill button ------------------"
	tframe := TButton createNewWithFileName: (FileDirectory pathFromURI: 'Content/Widgets/cross.ASE') scale: 0.5.
	killButton := TButton new initializeWithFrame: tframe.
	killButton rotationAroundZ: 45.0.
	killButton target: win action: #killWindow.

"---------------------- open close button ---------------"
	tframe := TButton createNewWithFileName: (FileDirectory pathFromURI: 'Content/Widgets/cross.ASE') scale: 0.5.
	tframe2 :=  TButton createNewWithFileName: (FileDirectory pathFromURI: 'Content/Widgets/minus.ASE') scale: 0.5.
	openButton := TButton new initializeSwitchWithFrame: tframe
		frame2: tframe2.
	openButton target: win action:#openContents.
	openButton target2: win action2:#closeContents.

"------------------------ grab button --------------------"
	tframe := TButton createNewWithFileName: (FileDirectory pathFromURI: 'Content/Widgets/HandOpen.ASE') scale: 0.6.
	tframe2 := TButton createNewWithFileName: (FileDirectory pathFromURI: 'Content/Widgets/HandClosed.ASE') scale: 0.6.
	grabButton := TButton new initializeSwitchWithFrame: tframe frame2:tframe2.
	grabButton target: win action: #grabWindow:.
	grabButton target2: win action2: #releaseWindow:. 
	grabButton rotationAroundZ: 180.0.

"--------------------- camera button -----------------------"
	tframe := TButton createNewWithFileName: (FileDirectory pathFromURI: 'Content/Widgets/camera.ASE') scale: 0.6.
	cameraButton := TButton new initializeWithFrame:tframe.
	cameraButton target: win action: #snapshotWindow:.

	extent := ext.
	self addChild: grabButton.
	self addChild: gotoButton.
	self addChild: killButton.
	self addChild: openButton.
	self addChild: cameraButton.
	self showCloseButton.
	self extent: extent.
	^self

]

{ #category : #accessing }
TWindowButtons >> killButton [
	^killButton
]

{ #category : #accessing }
TWindowButtons >> killButton: aButton [
	killButton ifNotNil:[self removeChild: killButton].
	killButton := aButton.
	killButton ifNotNil:[self addChild: killButton].
]

{ #category : #initialize }
TWindowButtons >> material: mat [
	mat ifNil:[^self].
	super material: mat.
	frameChildren do:[ :fc | fc color: mat ambientColor copy.].
]

{ #category : #accessing }
TWindowButtons >> openButton [
	^openButton
]

{ #category : #accessing }
TWindowButtons >> openButton: aButton [
	openButton ifNotNil:[self removeChild: openButton].
	openButton := aButton.
	openButton ifNotNil:[self addChild: openButton].
]

{ #category : #accessing }
TWindowButtons >> removeAllButGotoButton [

	self removeChild: grabButton.
	self removeChild: killButton.
	self removeChild: openButton.
	self removeChild: cameraButton.

]

{ #category : #accessing }
TWindowButtons >> showCloseButton [
 
	openButton switch: true.
]

{ #category : #accessing }
TWindowButtons >> showOpenButton [
 
	openButton switch: false.

]
