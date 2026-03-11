"
I represent 128 bit object IDs.
"
Class {
	#name : #TObjectID,
	#superclass : #ByteArray,
	#type : #bytes,
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #'instance creation' }
TObjectID class >> for: anObject [

	"Generate a TObjectID.  
	The result depends only on the active Island's random stream.
	If logging is enabled, anObject will be logged with the new ID.
	The argument anObject plays no role other than being logged."

	| result |
	true ifTrue: [
		^ self new: 16. 	"fast path - no logging"
	].

	result := self new:16.

	"If the fast path is disabled, the following code prints
	 a transcript of every Croquet TObjectID as it is generated.
	 Slow, but helpful for pinpointing problems with replication divergence.
	 We transcript only the ID's claimed in Croquet islands...
	 to cut noise from the controller/router messaging system."

	(Processor activeIsland isKindOf: TIsland) ifTrue: [
		Transcript cr; 
			show: result asString, ' for ', anObject, ' in ', (Processor activeIsland name).
	].
	^result

]

{ #category : #islands }
TObjectID class >> howToPassAsArgument [
	^#passByClone:
]

{ #category : #'instance creation' }
TObjectID class >> new [
	"Generate a TObjectID.  Deprecated; #for:anObject is preferred."

	^self for: 'Unattributed'
]

{ #category : #'instance creation' }
TObjectID class >> nilObjectID [
	^self basicNew: 16
]

{ #category : #'instance creation' }
TObjectID class >> readHexFrom: aStream [
	^self nilObjectID readHexFrom: (aStream isString 
		ifTrue:[aStream readStream] 
		ifFalse:[aStream])
]

{ #category : #'instance creation' }
TObjectID class >> readUIDFrom: aStream [
	^self nilObjectID readUIDFrom: (aStream isString 
		ifTrue:[aStream readStream] 
		ifFalse:[aStream])
]

{ #category : #converting }
TObjectID >> asByteArray [
	^(ByteArray new: self size)
		replaceFrom: 1 to: self size with: self startingAt: 1;
		yourself
]

{ #category : #converting }
TObjectID >> asInteger [
	| large |
	large := LargePositiveInteger new: 16.
	1 to: 16 do:[:i| large digitAt: i put: (self at: i)].
	^large normalize
]

{ #category : #converting }
TObjectID >> asString [
	^self printString
]

{ #category : #converting }
TObjectID >> asSymbol [
	^Symbol intern: self hex
]

{ #category : #printing }
TObjectID >> asUIDString [
	^String streamContents:[:s| self printUIDOn: s].
]

{ #category : #accessing }
TObjectID >> bitXor: mask [
	"XOR the receiver and mask"
	| result |
	result := self class nilObjectID.
	1 to: self size do:[:i|
		result at: i put: ((self at: i) bitXor: (mask at: i)).
	].
	^result
]

{ #category : #printing }
TObjectID >> hex [
	"Answer a hexa decimal representation of the receiver"
	| string v index map |
	map := '0123456789abcdef'.
	string := String new: self size * 2. "hex"
	index := 0.
	1 to: self size do:[:i| 
		v := self at: i.
		string at: (index := index + 1) put: (map at: (v bitShift: -4) + 1). 
		string at: (index := index + 1) put: (map at: (v bitAnd: 15) + 1).
	].
	^string
]

{ #category : #initialize }
TObjectID >> initialize [
	"Initialize the receiver"
	Processor activeIsland randomStream next: self size into: self startingAt: 1.

]

{ #category : #testing }
TObjectID >> isZero [
	1 to: self size do:[:i| (self at: i) = 0 ifFalse:[^false]].
	^true
]

{ #category : #printing }
TObjectID >> printHexAt: index on: aStream [
	| map v |
	map := '0123456789abcdef'.
	v := self at: index.
	aStream nextPut: (map at: (v bitShift: -4) + 1). 
	aStream nextPut: (map at: (v bitAnd: 15) + 1).

]

{ #category : #printing }
TObjectID >> printOn: aStream [
	aStream nextPutAll: 'OID:['.
	aStream nextPutAll: self hex.
	aStream nextPut: $].
]

{ #category : #printing }
TObjectID >> printUIDOn: aStream [
	1 to: 4 do:[:i| self printHexAt: i on: aStream].
	aStream nextPut: $-.
	5 to: 6 do:[:i| self printHexAt: i on: aStream].
	aStream nextPut: $-.
	7 to: 8 do:[:i| self printHexAt: i on: aStream].
	aStream nextPut: $-.
	9 to: 10 do:[:i| self printHexAt: i on: aStream].
	aStream nextPut: $-.
	11 to: 16 do:[:i| self printHexAt: i on: aStream].

]

{ #category : #converting }
TObjectID >> readFrom: aStream [
	| map v ch value |
	map := '0123456789abcdef'.
	(aStream peekFor: $( ) ifFalse:[^self error: 'Not an object id'].
	1 to: self size do:[:i|
		ch := aStream next.
		v := (map indexOf: ch) - 1.
		(v between: 0 and: 15) ifFalse:[^self error: 'Not an object id'].
		value := v bitShift: 4.
		ch := aStream next.
		v := (map indexOf: ch) - 1.
		(v between: 0 and: 15) ifFalse:[^self error: 'Not an object id'].
		value := value + v.
		self at: i put: value.
	].
	(aStream peekFor: $) ) ifFalse:[^self error: 'Not an object id'].
]

{ #category : #printing }
TObjectID >> readHexAt: index from: aStream [
	| map v ch value |
	map := '0123456789abcdef'.
	ch := aStream next.
	v := (map indexOf: ch) - 1.
	(v between: 0 and: 15) ifFalse:[^self error: 'Not an object id'].
	value := v bitShift: 4.
	ch := aStream next.
	v := (map indexOf: ch) - 1.
	(v between: 0 and: 15) ifFalse:[^self error: 'Not an object id'].
	value := value + v.
	self at: index put: value.
]

{ #category : #printing }
TObjectID >> readHexFrom: aStream [
	| map v ch value |
	map := '0123456789abcdef'.
	1 to: self size do:[:i|
		ch := aStream next.
		v := (map indexOf: ch) - 1.
		(v between: 0 and: 15) ifFalse:[^self error: 'Not an object id'].
		value := v bitShift: 4.
		ch := aStream next.
		v := (map indexOf: ch) - 1.
		(v between: 0 and: 15) ifFalse:[^self error: 'Not an object id'].
		value := value + v.
		self at: i put: value.
	].
]

{ #category : #printing }
TObjectID >> readUIDFrom: aStream [
	1 to: 4 do:[:i| self readHexAt: i from: aStream].
	(aStream peekFor: $-) ifFalse:[^self error: 'Not an object id'].
	5 to: 6 do:[:i| self readHexAt: i from: aStream].
	(aStream peekFor: $-) ifFalse:[^self error: 'Not an object id'].
	7 to: 8 do:[:i| self readHexAt: i from: aStream].
	(aStream peekFor: $-) ifFalse:[^self error: 'Not an object id'].
	9 to: 10 do:[:i| self readHexAt: i from: aStream].
	(aStream peekFor: $-) ifFalse:[^self error: 'Not an object id'].
	11 to: 16 do:[:i| self readHexAt: i from: aStream].

]

{ #category : #copying }
TObjectID >> shallowCopy [
	^super shallowCopy
]

{ #category : #accessing }
TObjectID >> species [
	^ByteArray
]
