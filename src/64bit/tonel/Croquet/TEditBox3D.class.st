Class {
	#name : #TEditBox3D,
	#superclass : #TScrollBox3D,
	#instVars : [
		'editPortal',
		'ghostFrame',
		'ghostParent',
		'ghostChild'
	],
	#category : #'Croquet-Objects'
}

{ #category : #events }
TEditBox3D >> delete [

	super delete.
	editPortal ifNotNil:[editPortal clearSelection.].
]

{ #category : #actions }
TEditBox3D >> duplicate [

	| copy |
	copy := contents copy.
	copy localTransform: Matrix4x4 identity.
	copy translation: (copy translation + (2@2@2)).
	contents addChild: copy.
	TEditBox3D new initializeWithContents: copy editPortal: editPortal.


]

{ #category : #initialize }
TEditBox3D >> initialize [

	super initialize.
	self deferScale: false.

]

{ #category : #initialize }
TEditBox3D >> initializeWithContents: conts editPortal: ep [

	contents := conts.
	ep ifNotNil:[
		editPortal := ep.
		editPortal selection: self.
		ghostFrame := editPortal ghost.
	].
	self initializeWithContents: conts.

]

{ #category : #initialize }
TEditBox3D >> intoBox [

	ghostFrame ifNil:[^super intoBox.].
	ghostParent := ghostParent ifNil:[ TGroup new ].
	ghostParent localTransform: contents parent globalTransform copy.
	ghostFrame addChild: ghostParent.
	ghostChild := ghostChild ifNil:[TGroup new].
	ghostChild localTransform: contents localTransform copy.
	ghostParent addChild: ghostChild.

	box := self getBox: contents.
	self localTransform: ghostChild localTransform copy.
	self translation: self translation + (self orientation localPointToGlobal:box center).
	ghostChild localTransform: Matrix4x4 identity.
	ghostChild translation: (box center negated).
	ghostChild insertFrame: self.
	
]

{ #category : #events }
TEditBox3D >> keyDown: pointer [

	| c |
	c := pointer event2D keyCharacter.
	c = $d ifTrue:[self delete.].
	c = $@ ifTrue:[self duplicate.].
	pointer event2D keyValue= 28 ifTrue:[ self selectLeftSibling. ]. "left arrow"
	pointer event2D keyValue= 29 ifTrue:[ self selectRightSibling.]. "right arrow"
	pointer event2D keyValue= 30 ifTrue:[ self selectParent. ]. "up arrow"
	pointer event2D keyValue= 31 ifTrue:[ self selectChild. ]. "down arrow"
	^ true.
]

{ #category : #events }
TEditBox3D >> keyStroke: pointer [

	| c |
	c := pointer event2D keyCharacter.
	c = $d ifTrue:[self delete.].
	pointer event2D keyValue= 28 ifTrue:[ self selectLeftSibling. ]. "left arrow"
	pointer event2D keyValue= 29 ifTrue:[ self selectRightSibling.]. "right arrow"
	pointer event2D keyValue= 30 ifTrue:[ self selectParent. ]. "up arrow"
	pointer event2D keyValue= 31 ifTrue:[ self selectChild. ]. "down arrow"
	^ true.
]

{ #category : #actions }
TEditBox3D >> moveBox: event [

		self translation: self translation +
			(self orientation localPointToGlobal: (selectedFrame orientation localPointToGlobal: event selectedPoint-selectedPoint)).

	ghostFrame ifNotNil:[
		contents localTransform: (self localTransform composeWith: ghostChild localTransform).
		].

]

{ #category : #initialize }
TEditBox3D >> outOfBox [

	ghostFrame ifNil:[^super outOfBox.].

	self removeChild: ghostChild.
	ghostFrame removeChild: ghostParent.

]

{ #category : #initialize }
TEditBox3D >> resetBox [

	self outOfBox.
	self intoBox.
]

{ #category : #actions }
TEditBox3D >> resizeBox: pointer [
"This needs to be fixed - since the plane does not go through the center of the cube, there is a limit to how small this can get in any one motion. The advantage is this keeps us from getting too small."
	| len1 len2  norm sp sc|

	norm := (pointer camera frameLookAt: self) negated.
	sp := selectedFrame localTransform localPointToGlobal: selectedPoint.
	(pointer frame: self pickPlane: sp normal: norm) ifTrue:[
		len1 := sp length.
		len2 := pointer selectedPoint length.
		len1 = 0.0 ifTrue:[^ false.].
		sc := len2/len1.
		self scale: sc.
		scaleContents := scaleContents * sc.
		selectedPoint := (selectedFrame localTransform orthoNormInverse localPointToGlobal: pointer selectedPoint).
		^ true.].
	^ false.
]

{ #category : #actions }
TEditBox3D >> rotateBoxX: pointer [

	super rotateBoxX: pointer.
	ghostFrame ifNotNil:[
		contents localTransform: (self localTransform composeWith: ghostChild localTransform).
		].

]

{ #category : #actions }
TEditBox3D >> rotateBoxY: pointer [

	super rotateBoxY: pointer.
	ghostFrame ifNotNil:[
		contents localTransform: (self localTransform composeWith: ghostChild localTransform).
		].

]

{ #category : #actions }
TEditBox3D >> rotateBoxZ: pointer [

	super rotateBoxZ: pointer.
	ghostFrame ifNotNil:[
		contents localTransform: (self localTransform composeWith: ghostChild localTransform).
		].

]

{ #category : #accessing }
TEditBox3D >> scale: sc [

	box scale: sc.
	self updateBox.
	self parentChanged: contents.

]

{ #category : #actions }
TEditBox3D >> scaleBox: pointer [

	| delta delta2 c1 c2 |
	delta := pointer selectedPoint - selectedPoint.
	delta2 := delta * selectedCorner.
"delta is currently defined in terms of the selectedFrame - need to convert to this frame"
	delta := selectedFrame orientation localPointToGlobal: delta.
	selectedFrame translation: selectedFrame translation + delta.
	delta2 := selectedFrame orientation abs localPointToGlobal: delta2.
	c1 := (self getBox: contents) center.
	contents extent: contents extent+delta2.
	c2 := (self getBox: contents) center.
	contents translation: contents translation + c1-c2 + (self orientation localPointToGlobal:(delta/2.0)).


]

{ #category : #actions }
TEditBox3D >> selectChild [
	| eb sel |

	self parent ifNil: [^nil.].

	contents frameChildren ifNotNil:[
		contents frameChildren size > 0 ifTrue:[
			eb:= TEditBox3D new.
			sel := contents frameChildren at: 1.
			self delete.
			eb initializeWithContents: sel editPortal: editPortal.
			editPortal ifNotNil:[editPortal selection: eb.].
			].
		].

]

{ #category : #actions }
TEditBox3D >> selectLeftSibling [
	|  siblings previous eb |

	self parent ifNil: [^nil.].

	siblings := self parent frameChildren.

	siblings size > 1 ifTrue:[
		previous := siblings previous: self.
		self delete.
		eb := TEditBox3D new. 
		eb initializeWithContents: previous editPortal: editPortal.
		editPortal ifNotNil:[editPortal selection: eb.].
		].

]

{ #category : #actions }
TEditBox3D >> selectParent [
	| par eb |
	self parent ifNotNil: [ "we are the root"
		self parent ~= self root ifTrue:[ " don't select the root, as that would be really hard to edit"
		par := self parent.
		self delete.
		eb := TEditBox3D new.
		eb initializeWithContents: par editPortal: editPortal.
		editPortal ifNotNil:[editPortal selection: eb.].
		].
	].
		
]

{ #category : #actions }
TEditBox3D >> selectRightSibling [
	|  siblings next eb |
	self parent ifNil: [^nil.].

	siblings := self parent frameChildren.

	siblings size > 1 ifTrue:[
		next := siblings next: self.
		self delete.
		eb := TEditBox3D new.
		eb initializeWithContents: next editPortal: editPortal.
		editPortal ifNotNil:[editPortal selection: eb.].
		].

]

{ #category : #accessing }
TEditBox3D >> selectedPoint: sp [

	selectedPoint := sp.
]

{ #category : #accessing }
TEditBox3D >> task: task [

	^ nil.
]
