"
I represent a single message (datagram).

Instance variables:
	receiver	<TObjectID>	The receiver's id.
	selector		<Symbol>	The message selector.
	arguments	<ByteArray>	The message arguments (encoded!)
	sender		<TObjectID>	The sender's (machine) id.
	msgId		<TObjectID>	The id for this message (to be signaled upon completion)
	time		<Float>		The time (in seconds) when this message should be run
	sid			<Integer>	The sequence id for this message
"
Class {
	#name : #TMessageData,
	#superclass : #Object,
	#instVars : [
		'receiver',
		'selector',
		'arguments',
		'sender',
		'msgId',
		'time',
		'sid'
	],
	#category : #'Croquet-Kernel-Messages'
}

{ #category : #islands }
TMessageData class >> howToPassAsArgument [
	^#passByClone:
]

{ #category : #comparing }
TMessageData >> <= other [
	^ self sid <= other sid
]

{ #category : #comparing }
TMessageData >> = other [
	^ (self sid = other sid
		and: [self time = other time]
		and: [self id = other id]
		and: [self sender = other sender])
		and: [self receiver = other receiver]
		and: [self selector = other selector]
		and: [self arguments = other arguments]

]

{ #category : #accessing }
TMessageData >> arguments [
	^arguments
]

{ #category : #accessing }
TMessageData >> arguments: args [
	arguments := args
]

{ #category : #'read/write' }
TMessageData >> asByteArray [
	"Convert me into a datagram"
	| strm |
	strm := WriteStream on: (ByteArray new: arguments size + 64).
	self writeOn: strm.
	^strm contents
]

{ #category : #comparing }
TMessageData >> hash [
	^ ((((((self sid hash
		bitXor: self time hash)
		bitXor: self id hash)
		bitXor: self sender hash)
		bitXor: self receiver hash)
		bitXor: self selector hash)
		bitXor: self arguments hash)

]

{ #category : #accessing }
TMessageData >> id [
	^msgId
]

{ #category : #accessing }
TMessageData >> id: tid [
	msgId := tid
]

{ #category : #initialize }
TMessageData >> initialize [
	sid := 0.
	time := 0.0.
	msgId := TObjectID nilObjectID.
]

{ #category : #'read/write' }
TMessageData >> readFrom: aStream [
	| count |
	receiver := aStream nextInto: (TObjectID nilObjectID).
	count := aStream nextNumber: 4.
	selector := (aStream next: count) asString asSymbol.
	count := aStream nextNumber: 4.
	arguments := aStream next: count.
	sender := aStream nextInto: (TObjectID nilObjectID).
	msgId := aStream nextInto: (TObjectID nilObjectID).
	time := Float basicNew: 2.
	time basicAt: 1 put: (aStream nextNumber: 4).
	time basicAt: 2 put: (aStream nextNumber: 4).
	sid := aStream nextNumber: 4.
]

{ #category : #accessing }
TMessageData >> receiver [
	^receiver
]

{ #category : #accessing }
TMessageData >> receiver: rcvr [
	receiver := rcvr.
]

{ #category : #accessing }
TMessageData >> selector [
	^selector
]

{ #category : #accessing }
TMessageData >> selector: aSymbol [
	selector := aSymbol.
]

{ #category : #accessing }
TMessageData >> sender [
	^sender
]

{ #category : #accessing }
TMessageData >> sender: aTObjectID [
	sender := aTObjectID
]

{ #category : #accessing }
TMessageData >> sid [
	^sid
]

{ #category : #accessing }
TMessageData >> sid: aNumber [
	sid := aNumber.
]

{ #category : #accessing }
TMessageData >> time [
	^time
]

{ #category : #accessing }
TMessageData >> time: msecs [
	time := msecs asFloat.
]

{ #category : #'read/write' }
TMessageData >> writeOn: aStream [
	aStream nextPutAll: receiver.
	aStream nextNumber: 4 put: selector size.
	aStream nextPutAll: selector asByteArray.
	aStream nextNumber: 4 put: arguments size.
	aStream nextPutAll: arguments.
	aStream nextPutAll: sender.
	aStream nextPutAll: msgId.
	aStream nextNumber: 4 put: (time basicAt: 1).
	aStream nextNumber: 4 put: (time basicAt: 2).
	aStream nextNumber: 4 put: sid.

]
