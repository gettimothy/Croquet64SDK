"
Current representation for a Croquet island. Currently undergoing changes.

Comment from sendMessage: on an important ongoing problem:
	""@@@@@FIXME: We have a potential problem here...sometimes this can be
	reached when the controller is nil, because a snapshot is in progress. There
	is a mutex that is in play during the snapshot, but it is in the controller....so
	we can't reach it. And even if we could, the datapath for sending the message
	is completely independent of the sync...it would just be a meaningless delay.
	Until we can come up with a better plan, we busy wait with a delay until we
	have a controller, then forward the message. We wait 100 ms as that
	seems to be close to a lower limit on the sync time.""
	""This is one of those places where I'm not sure how it ever worked for more than
	5 min in a row....""
	""Possible better plans: have farrefs refer to the controller rather than the
	island, or maybe both. Have an islandID->controller lookup table someplace
	public in case the controller ivar is nil ""

"
Class {
	#name : #TIsland,
	#superclass : #Island,
	#instVars : [
		'controller',
		'id',
		'messageQueue',
		'time',
		'sequence',
		'nameMap',
		'mutex'
	],
	#classVars : [
		'ShouldLog'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #'class initialization' }
TIsland class >> initialize [
	"TIsland initialize"
	| seed |
	seed := ByteArray new: 128.
	TCryptoRandom gatherEntropy: seed.
	Island default random: Random new.
	Island default randomStream: TARC4Cypher new.
	Island default randomStream key: seed.
	ShouldLog := nil.
]

{ #category : #'event loop' }
TIsland >> advanceTo: nowTime [
	"Advance this island's simulation to nowTime"
	| msg msgTime |

	[msg := messageQueue firstOrNil.
	msg == nil or:[msg time > nowTime]] whileFalse:[
		msgTime := msg time.
		messageQueue removeFirst.
		msgTime < time ifTrue:[^self errorPastMessage: msg].
		time := msgTime.
		self execute: msg.
	].
	time := nowTime.

]

{ #category : #accessing }
TIsland >> asFarRef: anObject [
	"Answer the far ref for the given (near) object"
	anObject isFarRef ifTrue:[^anObject].
	^exports at: anObject ifAbsentPut:[
		| ref |
		ref := TFarRef new.
		anObject myFarRef: ref.
		ref].
]

{ #category : #accessing }
TIsland >> asFarRef: anObject put: farRef [
	"Answer the far ref for the given (near) object"
	anObject isFarRef ifTrue:[^anObject].
	^exports at: anObject ifAbsentPut:[
		anObject myFarRef: farRef.
		farRef].
]

{ #category : #accessing }
TIsland >> basicNew: aClass [
	^aClass basicNew
]

{ #category : #accessing }
TIsland >> basicNew: aClass size: sz [
	^aClass basicNew: sz
]

{ #category : #registry }
TIsland >> compactNameMap: refId [
	"Remove everything from nameMap that isn't reachable through globals.
	Guarnteed to break things if participants are doing someting."
	| ourFarRef |

	"We should probably also get rid of TForms that aren't referenced anywhere. Later. -H"

	nameMap := Dictionary new.
	globals do: [:root | root deepRegisterIntoIsland: self].
	ourFarRef := (self asFarRef: self).
	nameMap at: id put: ourFarRef.
	nameMap at: TObjectID nilObjectID put: ourFarRef.
	nameMap at: refId put: ourFarRef.

]

{ #category : #accessing }
TIsland >> controller [
	^controller
]

{ #category : #accessing }
TIsland >> controller: aController [
	controller := aController.
]

{ #category : #accessing }
TIsland >> controllerID [
	^controller senderID
]

{ #category : #'event loop' }
TIsland >> decode: aTMessage [
	| msg obj |
	msg := TMessageSend new.
	obj := aTMessage receiver.
	msg receiver: (self lookup: obj ifAbsent:[
		self register: Object new name: obj. "try to trigger race condition"
		self errorNoSuchObject: obj]).
	msg selector: aTMessage selector.
	msg arguments: (TMessageEncoder decode: aTMessage arguments in: self).
	msg time: aTMessage time.
	msg id: aTMessage id.
	msg id isZero ifTrue:[msg id: nil].
	^msg
]

{ #category : #'event loop' }
TIsland >> decodeScheduleAndExecute: aTMessage [
	"Decode, schedule, and execute all message up to the time specified in aTMessage."
	| msg |
	"Shoul make the error logging much more explicit @@@@"
	self flag: #jrd . 
	msg := [ self decode: aTMessage ] on: Error do: [:e | 
		self log error: 'Invalid TMessage ' , e description.
		^ self.
	].
	self scheduleMessage: msg at: msg time.
	self advanceTo: msg time.
]

{ #category : #registry }
TIsland >> errorNoSuchObject: aName [
"self break."
	self error: aName hex ,': No such object'.
	^nil




]

{ #category : #'event loop' }
TIsland >> errorPastMessage: msg [
	^self error: 'Past message encountered: ',msg selector
]

{ #category : #'event loop' }
TIsland >> execute: aTMessage [
	| result id promised |
	id := aTMessage id.
	result := aTMessage receiver 
		perform: aTMessage selector 
		withArguments: aTMessage arguments.
	id ifNotNil:[
		"Name the result accordingly"
		promised := nameMap at: id ifAbsentPut:[TFarRef new].
		promised privateValue: result island: self.
		"Recycle farRef if possible"
		self asFarRef: result put: promised.
		self signal: id asSymbol with: result.
	].

]

{ #category : #accessing }
TIsland >> id [
	^ id.

]

{ #category : #accessing }
TIsland >> id: i [
	id := i.
	self register: self name: id.
]

{ #category : #accessing }
TIsland >> id: i name: nm [
	id := i.
	self register: self name: id.
	name := nm.
]

{ #category : #initialize }
TIsland >> initialize [

	super initialize.
	mutex := TMutex new.
	messageQueue := TMessageQueue new.
	time := 0.0.
	sequence := 0.
	nameMap := Dictionary new.
	self initializeRandomGenerators.
	"Setup a temporary ID for the Island so that we can process messages.
	Also, required for local islands."
	self id: (TObjectID for: self).
	"Register myself under the known NULL object ID for messages from the router"
	nameMap at: TObjectID nilObjectID put: (self asFarRef: self).
]

{ #category : #initialize }
TIsland >> initializeRandom: seed [
	random := Random seed: seed.

]

{ #category : #initialize }
TIsland >> initializeRandomGenerators [

	| seed |
	self initializeRandom: Time totalSeconds.
	randomStream ifNil:["Could be initialized in superclass"
		seed := ByteArray new: 128.
		TCryptoRandom gatherEntropy: seed.
		self initializeRandomStream: seed.
	].

]

{ #category : #initialize }
TIsland >> initializeRandomSeeds: pair [

	self initializeRandom: pair first.
	self initializeRandomStream: pair second.

]

{ #category : #initialize }
TIsland >> initializeRandomStream: seed [

	randomStream := TARC4Cypher new.
	randomStream key: seed.


]

{ #category : #'event loop' }
TIsland >> logTMessage: msg [

	ShouldLog
		ifNotNil: [ self log:  (time printString , ' ' , (msg receiver class name) , ' ' , (msg selector)) ].

]

{ #category : #registry }
TIsland >> lookup: aName [
	^self lookup: aName ifAbsent:[nil]
]

{ #category : #registry }
TIsland >> lookup: aName ifAbsent: exceptionBlock [
	| ref |
	ref := mutex critical:[nameMap at: aName ifAbsent:[nil]].
	ref ifNil:[^exceptionBlock value].
	^ref valueOn: self
]

{ #category : #accessing }
TIsland >> make: aClass [
	| obj |
	obj := self new: aClass.
	self register: obj.
	^obj
]

{ #category : #'event loop' }
TIsland >> messageQueue [
	^messageQueue
]

{ #category : #'event loop' }
TIsland >> messageQueue: aTMessageQueue [
	^messageQueue := aTMessageQueue
]

{ #category : #accessing }
TIsland >> millisecondClockValue [
	"Answer the number of milliseconds since the millisecond clock was last reset or rolled over."
	^time truncated bitAnd: 16r3FFFFFFF
]

{ #category : #registry }
TIsland >> nameOf: anObject [
	^(self asFarRef: anObject) myName
]

{ #category : #registry }
TIsland >> newNameFor: anObject [
	^TObjectID for: anObject
]

{ #category : #registry }
TIsland >> register: anObject [
	^self register: anObject name: (self newNameFor: anObject)
]

{ #category : #registry }
TIsland >> register: anObject name: aName [
	| ref |
	true ifTrue:["@@@ Temporary sanity check @@@"
		ref := self lookup: aName ifAbsent:[nil].
		(ref == nil or:[(ref valueOn: self) == anObject]) 
			ifFalse:[self error: 'Duplicate ID'].
	].
	ref := anObject 
		isFarRef ifTrue:[anObject] 
		ifFalse:[self asFarRef: anObject].
	ref myName ifNil:[ref myName: aName].
	mutex critical:[nameMap at: aName put: ref].
	^ref
]

{ #category : #accessing }
TIsland >> roots [
	"Answer the roots for this island"
	| roots |
	self flag: #fixMe.
	"I don't quite understand why I have added the following GC but it does not work without it. I need to review it and either add a lengthy comment why we need it or (even better) add a comment explaining what needs to be fixed so we can get by withou it. There really doesn't seem to be much of a reason for it here."
	Smalltalk garbageCollect.
	roots := Array streamContents:[:s|
		s nextPut: self. "always myself first"
		exports do:[:each| s nextPut: each].
		nameMap do:[:each| s nextPut: each].
	].
	exports growTo: (Set sizeFor: roots size).
	^roots
]

{ #category : #comparing }
TIsland >> sameIslandAs: aTFarRef [

	^aTFarRef hasIsland: self
]

{ #category : #'event loop' }
TIsland >> scheduleMessage: msgSend at: timeStamp [
	"Schedule the given message deltaSeconds into the future"
	msgSend time: timeStamp.
	"FIXME: Wrapping below means that if we have an overflow messages scheduled after the overflow will be executed *before* messages scheduled earlier. It won't lead to any collisions (this would require wrap-around within a time slot) but it still is a problem since it may cause unpredictable effects on the code."
	msgSend sequenceNumber: (sequence := sequence + 1 bitAnd: 16r3FFFFFFF).
	messageQueue add: msgSend.
]

{ #category : #'event loop' }
TIsland >> scheduleMessage: msgSend future: deltaMSecs [
	"Schedule the given message deltaSeconds into the future"
	^self scheduleMessage: msgSend at: time + deltaMSecs
]

{ #category : #actions }
TIsland >> sendMessage: message [
	"@@@@@FIXME: We have a potential problem here...sometimes this can be
	reached when the controller is nil, because a snapshot is in progress. There
	is a mutex that is in play during the snapshot, but it is in the controller....so
	we can't reach it. And even if we could, the datapath for sending the message
	is completely independent of the sync...it would just be a meaningless delay.
	Until we can come up with a better plan, we busy wait with a delay until we
	have a controller, then forward the message. We wait 100 ms as that
	seems to be close to a lower limit on the sync time."
	"This is one of those places where I'm not sure how it ever worked for more than
	5 min in a row...."
	"Possible better plans: have farrefs refer to the controller rather than the
	island, or maybe both. Have an islandID->controller lookup table someplace
	public in case the controller ivar is nil "

	| ctrl |
	ctrl := controller.
	[ ctrl isNil ]
		whileTrue: [
			(Delay forMilliseconds: 100) wait.
			ctrl := controller
		].
	^ctrl sendMessage: message

]

{ #category : #accessing }
TIsland >> time [
	^time
]

{ #category : #accessing }
TIsland >> time: msecs [
	time := msecs.
]

{ #category : #accessing }
TIsland >> totalSeconds [
	"Answer the total seconds expired"
	^time asInteger // 1000
]

{ #category : #registry }
TIsland >> unregister: anObject [
	"exports is a weak dictionary, but nameMap is forever.
	Until we have garbage collection, we need a way to manually remove stuff.
	One example is #makePointer, which is just used in the dynamic extent of an event handler.
	"
	nameMap removeKey: (self asFarRef: anObject) myName ifAbsent: ["@@@@supicious"].

]

{ #category : #'event loop' }
TIsland >> unscheduleMessage: aMessage [
	"Unschedule the given message, e.g., remove it from the message queue."
	^(self unscheduleMessageMatching:[:msg| msg == aMessage]) notNil
]

{ #category : #'event loop' }
TIsland >> unscheduleMessageMatching: aBlock [
	"Unschedule any single message matching aBlock."
	1 to: messageQueue size do:[:i|
		(aBlock value: (messageQueue at: i)) ifTrue:[^messageQueue removeAt: i].
	].
	^nil
]
