"
See comment for TAvatarUser.
"
Class {
	#name : #TAvatarReplica,
	#superclass : #TGroup,
	#instVars : [
		'downPointer',
		'footFrame',
		'height',
		'lastDownFrame',
		'lastDownPosition',
		'driving',
		'speedControl',
		'sticky',
		'controlPitch',
		'lastAliveTime',
		'aliveTimeout',
		'carrying',
		'viewAngle',
		'viewAspect',
		'gotoTransform',
		'gotoCount',
		'snapTrans',
		'costume',
		'head',
		'lastPosition',
		'lockStep',
		'lockLockStep',
		'userID',
		'originalTransforms'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TAvatarReplica >> aliveTimeout [
	^aliveTimeout
]

{ #category : #accessing }
TAvatarReplica >> aliveTimeout: aNumber [
	aliveTimeout := aNumber
]

{ #category : #accessing }
TAvatarReplica >> carrying: aFrame [

	originalTransforms at: aFrame put: aFrame localTransform copy.

	aFrame parent ifNotNil:[aFrame parent removeChild: aFrame.].
	carrying ifNil:[carrying := TAvatarCarry new. self addChild: carrying.].
	carrying addChild: aFrame.

]

{ #category : #accessing }
TAvatarReplica >> carryingDo: aBlock [

	carrying ifNil:[^self].
	^carrying frameChildren do: aBlock

]

{ #category : #accessing }
TAvatarReplica >> carryingDrop [
	"Drop all the things I'm carrying... they pop back to their pickup locations."

	carrying ifNotNil:[
		carrying frameChildren do:[:each|
			each releaseToRoot.
			each localTransform: (originalTransforms at: each).
		].
		self removeChild: carrying.
		carrying := nil.
	].
]

{ #category : #accessing }
TAvatarReplica >> carryingRelease: aFrame [

	"Release the given frame (which I am assumed to be carrying)
	 into the space; it retains its current global position in the space."

	carrying ifNotNil:[
		aFrame releaseToRoot.
		carrying frameChildren size = 0 ifTrue:[
			self removeChild: carrying.
			carrying := nil].].
]

{ #category : #driving }
TAvatarReplica >> controlPitch: cp [

	controlPitch:=cp.
]

{ #category : #accessing }
TAvatarReplica >> costume [
	^ costume
]

{ #category : #accessing }
TAvatarReplica >> costume: cstm [ 
	
	(costume notNil and: [costume ~= cstm]) ifTrue: [
		self removeChild: costume.
	].
	costume := cstm.
	costume ifNotNil: [
		self addChild: costume.
		costume solidTree: false.
	].
]

{ #category : #accessing }
TAvatarReplica >> costume: cstm head: hd [

	self costume: cstm.
	self head: hd.


]

{ #category : #initialize }
TAvatarReplica >> destroy [
	"Allow avatar tracking"
	self root signal: #avatarLeave with: self.
	^super destroy.
]

{ #category : #driving }
TAvatarReplica >> doGoto [
	"Move the camera to a specific pose (location and orientation) in the TSpace, via an interpolated rotation/translation. "
	| qFrom qTo fromLoc toLoc trans |
	gotoCount := gotoCount - 1.
	gotoCount <= 0 ifTrue:[
lastPosition := localTransform translation.
		self localTransform: gotoTransform.
		self yawTransform.
		^self].
	"Interpolate"
	qFrom := localTransform asQuaternion.
	qTo := gotoTransform asQuaternion.
	fromLoc := localTransform translation.
	toLoc := gotoTransform translation.
	fromLoc ~= toLoc ifTrue:[
		fromLoc := fromLoc  + ((toLoc - fromLoc)/gotoCount).].
	qFrom := qFrom slerpTo: qTo at: (1.0/gotoCount).
	trans := qFrom asMatrix4x4.
	trans translation: fromLoc.
	self localTransform: trans.
	self pitch: self pitch.
	(self future: 50) doGoto.
]

{ #category : #events }
TAvatarReplica >> doPointerDown: event [

	self pointerDown: event.
]

{ #category : #events }
TAvatarReplica >> doPointerUp: event [

	self pointerUp: event.
]

{ #category : #driving }
TAvatarReplica >> drive [

	sticky := false.
	controlPitch
		ifTrue: [self pitch: (speedControl y * 25 min: 75 max: -75)]
		ifFalse: [ self forwardOnY: (speedControl y) negated.].
	self addYaw: (speedControl x * 4).

]

{ #category : #accessing }
TAvatarReplica >> driveStep [
	self stillAlive.
	driving ifTrue:[self drive].
	sticky ifFalse:[self fall].

]

{ #category : #events }
TAvatarReplica >> eventMask [

"this forces the avatar to be an object owner. This is because I need to test for 'avatar-ness' sometimes, and the only way to do that is if the avatar hierarchy is actually owned by someone."
	^ EventPointerOver bitOr: EventBlockRecurse.
]

{ #category : #driving }
TAvatarReplica >> fall [

	| trans ht transFloor downPosition floor dist pos |
	floor := downPointer selectedFrame.
	dist :=  downPointer selectedDistance.
	pos := downPointer selectedFramePosition.
	downPointer resetTotal.
	floor ifNotNil:[
	floor isSolid ifTrue:[
		trans := self translation.
" ---- Calculate distance to the current floor."
		dist = height ifFalse:[
			ht := trans y + height - dist.
			trans y > ht ifTrue:[ trans y - ht > 0.5 ifTrue:[ ht := trans y - 0.5.].].
			trans y: ht].
" ---- Calculate the floor frame position in the floor's local frame. "
		transFloor := footFrame globalPosition-lastDownPosition.
		lastDownFrame ~= floor ifTrue:[
			floor addChild: footFrame.
			].
		downPosition := pos.
		downPosition y: (downPosition y-height).
		footFrame translation: downPosition.
		lastDownPosition := footFrame globalPosition.
		lastDownFrame := floor.
		trans x: trans x+transFloor x y: trans y z: trans z+ transFloor z.
		self translation = trans ifFalse: [
		"	lastPosition := trans."
			self translation: trans.
			self localTransform:  self localTransform shallowCopy. ]	"why clone?"	
		].
	].

]

{ #category : #driving }
TAvatarReplica >> forwardOnY: foy [

	| v |
	v := localTransform lookSide .
	v := (v cross:(0@1@0))*foy.
	localTransform translation: (self root checkMotion: v forAvatar:self ).
	self pitch abs > 0.001 ifTrue:[self pitch: self pitch * 0.8].
	self roll abs > 0.001 ifTrue:[self roll:0.0].

]

{ #category : #driving }
TAvatarReplica >> goToSpaceHome [
	"Go to the home position of the space we're in."

	| home |
	self root isNil not
	ifTrue:[
	home := self root homeTransform: self.
	home ifNotNil: [
		self goto: home count: 16 sticky: false.]
	].
]

{ #category : #driving }
TAvatarReplica >> goto: transform count: count [
	self goto: transform count: count sticky: true

]

{ #category : #driving }
TAvatarReplica >> goto: transform count: count sticky: bool [
	" This is used to force the camera to move to a position/orientation. The final location is gotoTransform, and the number of interpolations is in gotoCount."
	sticky := bool.
	snapTrans := self localTransform.
	gotoTransform := transform.
	gotoCount := count.
	self doGoto.
]

{ #category : #accessing }
TAvatarReplica >> head [
	^ head
]

{ #category : #accessing }
TAvatarReplica >> head: hd [

	head := hd.


]

{ #category : #accessing }
TAvatarReplica >> headTransform [

	^ head ifNil:[Matrix4x4 identity] ifNotNil:[head localTransform].
]

{ #category : #accessing }
TAvatarReplica >> heightAboveGround [
	" The height that the avatar origin maintains above solid ground."

	^ height	
]

{ #category : #accessing }
TAvatarReplica >> heightAboveGround: h [
	" The height that the avatar origin maintains above solid ground."

	height := h.
	
]

{ #category : #initialize }
TAvatarReplica >> initialize [
	| downMatrix |

	super initialize.
	height := 4.6.
	originalTransforms := Dictionary new.
	lastDownPosition := Vector3 new.
	footFrame := TGroup new.
	downMatrix := Matrix4x4 identity rotationAroundX: -90.
	downPointer := TRay new.
	downPointer localTransform: downMatrix.
	downPointer downRay: true.
	self addChild: downPointer.
	driving := false.
	speedControl := 0@0.
	controlPitch := false.
	sticky := false.
	aliveTimeout := 60000. "self-destruct after 60 seconds without activity."
	self stillAlive.
	lockStep := false.
	lockLockStep := false.

]

{ #category : #testing }
TAvatarReplica >> isAvatar [

	^ true.
]

{ #category : #accessing }
TAvatarReplica >> isCarrying: aFrame [

	"Query: is the avatar currently carrying the given frame?"
	
	^ carrying notNil and: [carrying frameChildren includes:aFrame].

]

{ #category : #accessing }
TAvatarReplica >> laser: las [

	| carry |
	carry := TAvatarCarry new.
	carry addChild: las.
	self addChild: carry.
	las solidTree: false.
	
]

{ #category : #accessing }
TAvatarReplica >> lastPosition [

	^ lastPosition.
]

{ #category : #accessing }
TAvatarReplica >> lockLockStep: ls [

	lockLockStep := ls.
]

{ #category : #accessing }
TAvatarReplica >> lockStep [
" force the camera to follow the avatar"
	| rval |
	rval := lockStep or:[lockLockStep].
	lockStep := false.
	^ rval.
]

{ #category : #accessing }
TAvatarReplica >> lockStep: ls [
"force the camera to follow the avatar with no histeresis."
	lockStep := ls.
]

{ #category : #accessing }
TAvatarReplica >> lockYaw: y [

	super yaw: y.
	lockStep := true.

]

{ #category : #driving }
TAvatarReplica >> moveBack: mb [

	| v |
	v := localTransform lookSide .
	v := (v cross:(0@1@0))*mb.
	self translation: (self root  checkMotion: v forAvatar: self).
	lockStep := true.


]

{ #category : #driving }
TAvatarReplica >> moveDown: md [

	self translation: (self root checkMotion: 0@md negated@0 forAvatar: self).
	lockStep := true.



]

{ #category : #driving }
TAvatarReplica >> moveForward: mf [

	| v |
	v := localTransform lookSide .
	v := (v cross:(0@1@0))*mf negated.
	self translation:(self root checkMotion: v forAvatar: self).
	lockStep := true.



]

{ #category : #driving }
TAvatarReplica >> moveLeft: mb [

	| v |
	v := localTransform lookAt.
	v := (v cross:(0@1@0))*mb.
	self translation: (self root checkMotion: v forAvatar:self).
	lockStep := true.



]

{ #category : #driving }
TAvatarReplica >> moveRight: mr [

	| v |
	v := localTransform lookAt.
	v := (v cross:(0@1@0))*mr negated.
	self translation: (self root checkMotion: v forAvatar: self).
	lockStep := true.



]

{ #category : #driving }
TAvatarReplica >> moveUp: md [

	self translation: (self root checkMotion: 0@md@0 forAvatar: self).
	lockStep := true.



]

{ #category : #accessing }
TAvatarReplica >> pitch: p [

	super pitch: p.
	costume ifNotNil:[
		costume pitch: p negated.
	].
	lockStep := true.
]

{ #category : #render }
TAvatarReplica >> renderFrame: ogl [

	| len lastTr rval ep|
	len := (self globalPosition - ogl camera globalPosition)squaredLength.
	lastTr := ogl transparency.
	len >10.0 ifTrue:[ogl transparency:1.0]ifFalse:[
		ogl transparency: len/25.0.].
	ep := ogl eventPointer.
	carrying ifNotNil:[carrying eventPointer: ep].
	ogl eventPointer:nil.
	rval := super renderFrame: ogl.
	ogl eventPointer: ep.
	carrying ifNotNil: [carrying eventPointer: nil].
	ogl transparency: lastTr.
	^ rval.
]

{ #category : #accessing }
TAvatarReplica >> resetPitch [

	costume ifNotNil:[
		costume pitch: self pitch negated.
	].
	lockStep := true.
]

{ #category : #step }
TAvatarReplica >> selfDestruct [
	"If we haven't gotten any messages in the last five seconds, self-destruct"
	| nowTime delta |
	nowTime := Processor activeIsland time.
	delta := nowTime - lastAliveTime.
	delta > aliveTimeout ifTrue:[^self destroy].
	(self future: 30000) selfDestruct.	 "Check every 30 seconds."
]

{ #category : #accessing }
TAvatarReplica >> showCostume: bool [

	costume ifNotNil:[costume visibleTree: bool].
]

{ #category : #driving }
TAvatarReplica >> snapBack [
	self goto: snapTrans count: 6 sticky: false.
	snapTrans := nil.
]

{ #category : #driving }
TAvatarReplica >> speedControl: sc [ 

	speedControl := sc.

]

{ #category : #accessing }
TAvatarReplica >> startCarrying: aFrame [

	"Add the frame to the avatar's carrying frame,
	 preserving its current global position."

	| xform |
	xform := aFrame globalTransform.
	self carrying: aFrame.
	aFrame localTransform: (self globalTransform orthoNormInverse composeWith: xform).
]

{ #category : #driving }
TAvatarReplica >> startDriving [
	driving := true.
]

{ #category : #accessing }
TAvatarReplica >> sticky [
	^sticky
]

{ #category : #accessing }
TAvatarReplica >> sticky: aBool [
	sticky := aBool
]

{ #category : #step }
TAvatarReplica >> stillAlive [
	"Mark me as still being alive at this point"
	lastAliveTime := Processor activeIsland time.
]

{ #category : #driving }
TAvatarReplica >> stopDriving [
	driving := false.
]

{ #category : #initialize }
TAvatarReplica >> takeInitialPosition [

	"Move the avatar to its containing space's initialAvatarTranslation 
	and initialAvatarYaw. if either or both are defined."

	| aSpace trans yaw |

	aSpace := self parent.
	trans := aSpace initialAvatarTranslation: self.
	trans ifNotNil: [
		self translation: trans.
	].

	yaw := aSpace initialAvatarYaw: self.
	yaw ifNotNil: [
		self yaw: yaw.
	].
]

{ #category : #driving }
TAvatarReplica >> takeMeTo: selection orientation: orientation [

	"Take the user towards the given selection.
	 Orientation is the orientation of the pointer at the time of the pick 
      that produced the selection."

	| frame distance xform y tran vector |

	frame := selection frame.
	frame ifNotNil: [
		"Rule out picks of the space itself, and of the avatar."
		(frame = self) ifTrue: [^self].
		(frame hasAncestor: self) ifTrue:[^ self]. 
		(frame root = self root) ifFalse:[^self]. 	
	].

	selection globalPoint ifNil: [ ^ self ].

	"Determine the destination.
	 We don't move all the way to the selection point.
	 Rather we move at most 4/5 of the way to it,
	 and we never move closer to it than our own height away.
	 Normal movement can be used for finer motion"

	distance := self translation distanceTo: selection globalPoint.
	distance := ((4 * distance) / 5) min: (distance - self extent y).

	"Limit the jump to 8x my height (empirical) to mediate against skybox jumps;
	 this is a workaround until there's a better way of making some things unpickable."

	distance := distance min: (self extent y * 8).

	(distance <= 0) ifTrue: [
		^ self
	].
	vector := (selection globalPoint - self translation) length: distance.   

	"For now, fix 'y' during these goTo: translations; this will be
      inappropriate for spaces without flat grounds."

	xform := orientation copy.
	y := self translation y.
	tran := self translation + vector.
	xform translation: (tran x)@y@(tran z).
	gotoTransform := xform.
	gotoCount := 6.
	self doGoto.

]

{ #category : #accessing }
TAvatarReplica >> translation: tran [

	lastPosition := localTransform translation.
	^super translation: tran.
]

{ #category : #accessing }
TAvatarReplica >> userID [

	"This identifies (distinguishes) a user for the duration of their harness session."
	^ userID
]

{ #category : #accessing }
TAvatarReplica >> userID: aTObjectID [
	userID := aTObjectID
]

{ #category : #accessing }
TAvatarReplica >> viewAngle [
	^viewAngle
]

{ #category : #accessing }
TAvatarReplica >> viewAngle: angle [
	viewAngle := angle
]

{ #category : #initialize }
TAvatarReplica >> viewAngle: anAngle aspect: anAspect [
	viewAngle := anAngle.
	viewAspect := anAspect.
]

{ #category : #accessing }
TAvatarReplica >> viewAspect [
	^viewAspect
]

{ #category : #accessing }
TAvatarReplica >> viewAspect: aNumber [
	viewAspect := aNumber
]

{ #category : #accessing }
TAvatarReplica >> yaw: y [

	super yaw: y.

]
