Extension { #name : #Object }

{ #category : #'*Croquet-Kernel' }
Object >> croquetFork: aSelector at: aPriority [
	| aProcess |
	aProcess :=  [self perform: aSelector] croquetForkAt: aPriority.
	aProcess name: self class name,'>>', aSelector.
	^aProcess
]

{ #category : #'*Croquet-Copier' }
Object >> exportOnIslandCopier: copier [
	^copier exportObject: self
]

{ #category : #'*Croquet-Copier' }
Object >> exportReferenceOnIslandCopier: byteStream classMap: classMap [
	byteStream nextNumber: 4 put: 0.
	byteStream nextNumber: 4 put: (classMap at: self class).
	self exportLiteralOnIslandCopier: byteStream.
]

{ #category : #'*Croquet-Kernel' }
Object >> fork: aSelector [
	^self fork: aSelector at: Processor activePriority
]

{ #category : #'*Croquet-Kernel' }
Object >> fork: aSelector at: aPriority [
	| aProcess |
	aProcess :=  [self perform: aSelector] forkAt: aPriority.
	aProcess name: self class name,'>>', aSelector.
	^aProcess
]

{ #category : #'*Croquet-Kernel' }
Object >> future [
	^(TFutureMaker new) 
		setDeltaMSecs: 0.0 target: self
]

{ #category : #'*Croquet-Kernel' }
Object >> future: deltaMSecs [
	^(TFutureMaker new)
		setDeltaMSecs: deltaMSecs target: self
]

{ #category : #'*Croquet-Kernel' }
Object >> futureDo: aSelector at: deltaMSecs args: args [
	"Send a message deltaSeconds into the future"
	| msgSend |
	msgSend := (TMessageSend new)
		receiver: self;
		selector: aSelector;
		arguments: args.
	Processor activeIsland scheduleMessage: msgSend future: deltaMSecs.
	^nil
]

{ #category : #'*Croquet-Kernel' }
Object >> futureSend: aSelector at: deltaMSecs args: args [
	"As an interim measure we will not allow internal future messages to create promises. It is *not* certain if that's the right thing to do or not but it avoids some nasty representation issues, such as the magical conversion from promise to value. For external futures this is okay because the promise is represented as far ref and resolving it simply fills in the value but for internal futures we would need an extra promise representation (TPromise comes to mind) which needs to be resolved explicitly (e.g., via become: or so). Since this is ugly we will try to avoid it."
	^self futureDo: aSelector at: deltaMSecs args: args

"The old code:
	| msgSend promise id |
	promise := TPromise new.
	promise id: (id := (TObjectID for: 'Promise').
	promise island: Processor activeIsland.
	promise register.
	promise runScript: #onResolved: when:{Processor activeIsland. id asSymbol}.
	msgSend := (TMessageSend new)
		receiver: self;
		selector: aSelector;
		arguments: args.
	msgSend id: id.
	Processor activeIsland scheduleMessage: msgSend future: deltaMSecs.
	^promise
"
]

{ #category : #'*Croquet-Copier' }
Object >> objectToExportOnIslandCopier [
    "Return an object to store on an external data stream."
    ^ self shallowCopy
]

{ #category : #'*Croquet-Copier' }
Object >> postImportFromIslandCopier: importer [
]

{ #category : #'*Croquet-Copier' }
Object >> prepareToExportOnIslandCopier: exporter [
]

{ #category : #'*Croquet-Kernel' }
Object >> send: aBlock [
	^aBlock value: self
]
