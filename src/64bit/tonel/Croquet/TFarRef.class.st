"
A Croquet specific FarRef. Does ->NOT<- allow immediate messages to pass through automatically. Use only in conjunction with #future or #send, e.g.,
	ref := island send avatar.
	ref future translation: 100@0@100.
	trans := ref send:[:obj| obj translation]. ""<- this will likely NOT be 100@0@100""

"
Class {
	#name : #TFarRef,
	#superclass : #Object,
	#instVars : [
		'myIsland',
		'myValue',
		'myName',
		'myController',
		'destroyed'
	],
	#classVars : [
		'AllFarRefs'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #'class initialization' }
TFarRef class >> allFarRefs [
	^AllFarRefs
]

{ #category : #accessing }
TFarRef class >> destroyRefsForController: controller [
]

{ #category : #accessing }
TFarRef class >> howToPassAsArgument [
	"passByProxy: by definition"
	^#passByProxy:
]

{ #category : #'class initialization' }
TFarRef class >> initialize [
	"TFarRef initialize"
	AllFarRefs := TFarRefRegistry new.
	AllFarRefs addAll: self allSubInstances.
]

{ #category : #comparing }
TFarRef >> = anObject [
	"Answer a SmallInteger whose value is related to the receiver's identity.
	May be overridden, and should be overridden in any classes that define = "
	^self == anObject
]

{ #category : #accessing }
TFarRef >> asFarRef [

	^ self.
]

{ #category : #copying }
TFarRef >> clone [
	"Do not allow generically copying far refs"
	^self
]

{ #category : #'future sends' }
TFarRef >> color [

	^ self send:[ :sp | sp color.].

]

{ #category : #accessing }
TFarRef >> controller [

	"pvtController may answer a FarRef to the currently active island, which is incorrect; sync sending yourself will resolve the invalid FarRef if so, and do nothing if not."
	^self pvtController yourself
]

{ #category : #copying }
TFarRef >> copy [
	"Do not allow generically copying far refs"
	^self
]

{ #category : #private }
TFarRef >> debuggingIsland [

	^myIsland
]

{ #category : #initialize }
TFarRef >> destroy [

	myIsland := nil.
	myValue := nil.
	myName := nil.
]

{ #category : #'*Croquet-Copier' }
TFarRef >> exportOnIslandCopier: copier [
	^copier exportTFarRef: self
]

{ #category : #private }
TFarRef >> exportOnIslandWriter: writer [
	^writer exportFarRef: self
]

{ #category : #'message sends' }
TFarRef >> futureDo: aSelector at: deltaMSecs args: args [
	"Send a message deltaSeconds into the future"
	| msgData encoder |
	deltaMSecs = 0 ifFalse:[^self error:'Cannot send timed external messages'].
	myName ifNil:[^self error: 'This object has no name'].
	msgData := TMessageData new.
	msgData receiver: myName.
	msgData selector: aSelector.
	encoder := TMessageEncoder new.
	encoder island: self island.
	encoder nextPut: args.
	msgData arguments: encoder contents.
	msgData time: deltaMSecs.
	self pvtController sendMessage: msgData.
	^nil
]

{ #category : #'message sends' }
TFarRef >> futureSend: aSelector at: deltaMSecs args: args [
	"Send a message deltaSeconds into the future"
	| msgData encoder id promised | 

	deltaMSecs = 0 ifFalse:[^self error:'Cannot send timed external messages'].
	myName ifNil:[^self error: 'This object has no name'].
	id := (TObjectID for: aSelector).
	promised := TFarRef new.
	promised privateValue: promised island: myIsland.
	"@@@@: Check this - is this a potential race condition??? @@@@"
	myIsland register: promised name: id shallowCopy.
	msgData := TMessageData new.
	msgData receiver: myName.
	msgData selector: aSelector.
	encoder := TMessageEncoder new.
	encoder island: self island.
	encoder nextPut: args.
	msgData arguments: encoder contents.
	msgData id: id.
	msgData time: deltaMSecs.
	self pvtController sendMessage: msgData.
	^promised
]

{ #category : #'message sends' }
TFarRef >> get: aSymbol [

	"Shorthand version of foo send:[:x| x aSymbol].
	Returns nil on any error (usually indicates absence of the field.)
	Note: this differs from Object/CObject get: in that
	the selector is invoked, rather than treated as an instance variable name."

	[[
		^ self syncSend: aSymbol withArguments: #()
	 ] on: MessageNotUnderstood do: [ :ex |

		"Silently return nil - there's no such selector."
		ex return

	]] on: Error do: [ :ex |

		"Something's wrong... report the problem, nondisruptively,
          since we don't want to pollute this Island with other's problems."

		Transcript cr; show: 'Error in TFarRef#get: ', ex description.
		ex return
	].
	^nil
]

{ #category : #'future sends' }
TFarRef >> globalMatrixOut [

	^ self send:[ :vp | vp globalMatrixOut.].

]

{ #category : #comparing }
TFarRef >> hasIsland: otherMyIsland [

	^myIsland = otherMyIsland
]

{ #category : #comparing }
TFarRef >> hash [
	"Answer a SmallInteger whose value is related to the receiver's identity.
	May be overridden, and should be overridden in any classes that define = "
	^self identityHash
]

{ #category : #initialize }
TFarRef >> initialize [
	AllFarRefs add: self.
]

{ #category : #accessing }
TFarRef >> isFarRef [
	^true
]

{ #category : #testing }
TFarRef >> isResolved [
	"Answer whether this far ref is resolved"
	^myValue ~~ self "e.g., as long as I am unresolved I represent myself"
]

{ #category : #'future sends' }
TFarRef >> isSpace [

	^ self send:[ :vp | vp isSpace.].

]

{ #category : #accessing }
TFarRef >> island [
	"Answer the receiver's island"
	^(myIsland asFarRef: myIsland) valueOn: Processor activeIsland
]

{ #category : #private }
TFarRef >> myName [
	^myName
]

{ #category : #private }
TFarRef >> myName: aString [
	myName := aString
]

{ #category : #private }
TFarRef >> objectForDataStream: refStream [
    "Return an object to store on an external data stream."
	myName ifNil:[^self error: 'This object has no name'].
"@@@@@//@@@@@ Should we unpack them into farrefs if the proxy is for another island?"
	(refStream sameIslandAs: self)
		ifFalse: [self log warn: ('{Potential problem with TFarRef serialization: island mismatch: ' , myName printString , '}')].
    ^(TObjectProxy new: 16)
		replaceFrom: 1 to: 16 with: myName startingAt: 1;
		yourself
]

{ #category : #scripting }
TFarRef >> on: eventName notify: anObserver [
	"Relay events from my target to any observers"
	^self syncSend: #on:notify: withArguments: {eventName. anObserver}
]

{ #category : #scripting }
TFarRef >> on: eventName unNotify: anObserver [
	"Relay events from my target to any observers"
	^self syncSend: #on:unNotify: withArguments: {eventName. anObserver}
]

{ #category : #private }
TFarRef >> printOn: aStream [
	super printOn: aStream.
	aStream nextPut:$(.
		self isResolved
			ifTrue:[aStream nextPutAll: (self get: #printString)]
			ifFalse:[aStream nextPutAll: 'unresolved'].
	aStream nextPut:$).
]

{ #category : #private }
TFarRef >> privateValue: anObject island: anIsland [
	(myIsland == nil or:[myIsland == anIsland])
		ifFalse:[^self error:'Cannot change farRef island'].
	(myValue == nil or:[myValue == self or:[myValue == anObject]]) 
		ifFalse:[^self error:'Cannot change farRef value'].
	myValue := anObject.
	myIsland := anIsland.
	self pvtController.
]

{ #category : #private }
TFarRef >> pvtController [

	^myController
		ifNil: [
			(myController := myIsland controller)
		]
]

{ #category : #'future sends' }
TFarRef >> rearrange: ogl [

	^ self send:[ :vp | vp rearrange: ogl.].

]

{ #category : #'future sends' }
TFarRef >> renderAsOverlay: ogl [

	^ self send:[ :vp | vp renderAsOverlay: ogl.].

]

{ #category : #'future sends' }
TFarRef >> renderSpace: ogl port: portal depth: depth ghostFrame: ghost [

	^ self send:[ :sp | sp renderSpace: ogl port: portal depth: depth ghostFrame: ghost.].

]

{ #category : #'future sends' }
TFarRef >> renderSubspace: ogl [

	^ self send:[ :space | space renderSubspace: ogl.].

]

{ #category : #'future sends' }
TFarRef >> renderView: ogl overlay: ov [

	^ self send:[ :vp | vp renderView: ogl overlay: ov.].

]

{ #category : #'future sends' }
TFarRef >> root [

	^ self send:[ :vp | vp root.].

]

{ #category : #comparing }
TFarRef >> sameIslandAs: aTFarRef [

	^aTFarRef hasIsland: myIsland 
]

{ #category : #'message sends' }
TFarRef >> send: aBlock [
	"Evaluate aBlock with a FarRef to the receiver which allows relaying immediate messages"
	^aBlock value: (TMessageMaker new setTarget: self)
]

{ #category : #copying }
TFarRef >> shallowCopy [
	"Do not allow generically copying far refs"
	^self
]

{ #category : #private }
TFarRef >> syncReturn: result from: dstIsland to: srcIsland [
	^(IslandArgumentCopier new from: dstIsland to: srcIsland) pass: result.
]

{ #category : #'message sends' }
TFarRef >> syncSend: aMessage [
	^self syncSend: aMessage selector withArguments: aMessage arguments
]

{ #category : #private }
TFarRef >> syncSend: selector withArguments: arguments [ 
	"Send the selector, aSymbol, to the receiver with arguments in arguments."
	| copier args dstIsland srcIsland result pp arg |
	myValue == self ifTrue:[^self error:'Cannot send sync messages to unresolved far refs'].
	srcIsland := Processor activeIsland.
	dstIsland := myIsland.
	srcIsland == dstIsland 
		ifTrue:[^myValue perform: selector withArguments: arguments].

	copier := nil.
	args := arguments shallowCopy.
	1 to: arguments size do:[:i|
		arg := arguments at: i.
		(IslandArgumentCopier isPassByIdentity: arg) ifFalse:[
			copier ifNil:[copier := IslandArgumentCopier new from:  srcIsland to: dstIsland].
			arg := copier pass: arg.
		].
		args at: i put: arg.
	].
	
	result := Processor activeProcess activateIslandWithEscape: myIsland
		during: [myValue perform: selector withArguments: args].
	^self syncReturn: result from: dstIsland to: srcIsland
	
	"pp := Processor activeProcess.

	pp island: myIsland.
	[[
		result := myValue perform: selector withArguments: args]
		ensure:[pp island: srcIsland]]
		on: Exception do: [:ex |
			pp island: srcIsland. ex outer.
			pp island: dstIsland. ex resume].
	^self syncReturn: result from: dstIsland to: srcIsland"
]

{ #category : #accessing }
TFarRef >> value [
	^self syncReturn: myValue from: myIsland to: Processor activeIsland
]

{ #category : #accessing }
TFarRef >> valueOn: anIsland [
	"Answer the object/value I would have on the given island"
	anIsland == myIsland ifTrue:[^myValue] ifFalse:[^self].
]

{ #category : #accessing }
TFarRef >> varValueOn: anIsland [
	"Answer the object/value I would have on the given island.
	This version is specific for variables handling copy on read."
	anIsland == myIsland ifTrue:[^myValue].
	"Do a quick check for #passByProxy: ... "
	myValue class howToPassAsArgument == #passByProxy: ifTrue:[^self].
	" ... but otherwise use slow, generic mechanism."
	anIsland isFarRef ifTrue:[^self error: 'Cannot compute value on far island'].
	^self syncReturn: myValue from: myIsland to: anIsland
]

{ #category : #waiting }
TFarRef >> wait [
	"Wait unconditionally for this reference to resolve."
	| sema |
	sema := Semaphore new.
	self whenResolved:[sema signal].
	sema wait.
]

{ #category : #waiting }
TFarRef >> waitTimeoutMSecs: msecs [
	"Wait for at most the given number of milliseconds for this promise to resolve. Answer true if it is resolved, false otherwise."
	| sema |
	sema := Semaphore new.
	self whenResolved:[sema signal].
	Delay timeoutSemaphore: sema afterMSecs: msecs.
	^self isResolved
]

{ #category : #initialize }
TFarRef >> whenResolved: aBlock [
	"Evaluate aBlock when I am resolved"
	| script |
	aBlock numArgs <= 1 ifFalse:[self error: 'Must be zero or one argument block'].
	self isResolved ifTrue:[
		aBlock numArgs = 0 ifTrue:[^aBlock value].
		aBlock numArgs = 1 ifTrue:[^aBlock value: self].
	].
	script := self island runScript:[
		aBlock numArgs = 0 ifTrue:[aBlock value].
		aBlock numArgs = 1 ifTrue:[aBlock value: self].
		self island stopScript: script.
	] when: {self island. myName asSymbol}.
]
