"
I represent a promise being used when a client needs the result of a future message. In that situation the client can use the promise to execute code when the message is actually executed.
Note that this implementation assumes one consumer of the promise.  If you wait twice on the promise one of the consumers will wait forever. Similarly for whenComplete: - i you try to add 2 when complete blocks, only the last one added will work.

Instance variables:
	myIsland	<>	
	myName	<>
	myScripts	<Array>		Cached script registry for delayed execution
	resolved	<Boolean>	True if the message has been resolved.
	broken		<Boolean>	True if the message has been broken.
	result		<Object>		The result of the promise (often a FarRef), or the exception, if broken
	resolver	<Block>		The code to be executed when the promise completes.
	resolvers	<Array of Block>		The code to be executed when the promise completes.
	handlers	<Array of Block>		The code to be executed when the promise completes.

Example:
	island := TIsland new.					""creates a new island""
	promise := island future new: Point.		""creates a promise representing the #new: message""
	promise whenComplete:[:result|			""code being executed when promise completed""
		result future x: 1.
		result future y: 2.
	].


"
Class {
	#name : #TPromise,
	#superclass : #Object,
	#instVars : [
		'myIsland',
		'myName',
		'myScripts',
		'resolved',
		'broken',
		'result',
		'resolver',
		'resolvers',
		'handlers'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #accessing }
TPromise >> id [
	^myName
]

{ #category : #accessing }
TPromise >> id: aTObjectID [
	myName := aTObjectID
]

{ #category : #testing }
TPromise >> isResolved [
	^resolved == true
]

{ #category : #accessing }
TPromise >> island [
	^myIsland
]

{ #category : #accessing }
TPromise >> island: anIsland [
	myIsland := anIsland
]

{ #category : #accessing }
TPromise >> myScripts [
	^myScripts ifNil:[#()]
]

{ #category : #accessing }
TPromise >> myScripts: anArray [
	myScripts := anArray
]

{ #category : #resolving }
TPromise >> onResolved: aBoolean [
	"This could possibly be to block? I do not know"
	"Let us try this:"
	self assert: self isResolved not.
	self resolve: aBoolean
	"
CobaltController>>recvFacets:from:facet: 
shows:
loginPromise resolve: true."
]

{ #category : #initialize }
TPromise >> register [
	"register me"
	Processor activeIsland at: myName put: self. "Eeek!"

]

{ #category : #resolving }
TPromise >> resolve: arg [
	"Resolve this promise"
	self unregister.
	result := arg.
	resolver ifNotNil:[
		resolver numArgs = 0 ifTrue:[resolver value].
		resolver numArgs = 1 ifTrue:[resolver value: arg].
		resolver := nil.
	].
	resolved := true.
]

{ #category : #accessing }
TPromise >> result [
	^result
]

{ #category : #initialize }
TPromise >> unregister [
	Processor activeIsland globals removeKey: myName ifAbsent:[]. "eeek!!!"
	self pauseScript: #resolve:.
]

{ #category : #accessing }
TPromise >> value [
	^result
]

{ #category : #waiting }
TPromise >> wait [
	"Wait unconditionally for this promise to resolve."
	| sema |
	sema := Semaphore new.
	self whenComplete:[sema signal].
	sema wait.
]

{ #category : #waiting }
TPromise >> waitTimeoutMSecs: msecs [
	"Wait for at most the given number of milliseconds for this promise to resolve. Answer true if it is resolved, false otherwise."
	| sema |
	sema := Semaphore new.
	self whenComplete:[sema signal].
	Delay timeoutSemaphore: sema afterMSecs: msecs.
	^self isResolved
]

{ #category : #resolving }
TPromise >> whenComplete: aBlock [
	"Evaluate aBlock when I am resolved"
	aBlock numArgs <= 2 ifFalse:[self error: 'Must be less than three argument block'].
	resolver := aBlock.
	self isResolved ifTrue:[self resolve: result].
]
