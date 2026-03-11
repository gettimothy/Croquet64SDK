"
I convert messages into future messages.
"
Class {
	#name : #TMessageMaker,
	#superclass : #ProtoObject,
	#instVars : [
		'myTarget'
	],
	#category : #'Croquet-Kernel-Messages'
}

{ #category : #comparing }
TMessageMaker >> = anObject [
	^self == anObject
]

{ #category : #accessing }
TMessageMaker >> basicAt: index [ 
	"Primitive. Assumes receiver is indexable. Answer the value of an 
	indexable element in the receiver. Fail if the argument index is not an 
	Integer or is out of bounds. Essential. Do not override in a subclass. See 
	Object documentation whatIsAPrimitive."

	<primitive: 60>
	index isInteger ifTrue: [self errorSubscriptBounds: index].
	index isNumber
		ifTrue: [^self basicAt: index asInteger]
		ifFalse: [self errorNonIntegerIndex]
]

{ #category : #accessing }
TMessageMaker >> basicAt: index put: value [ 
	"Primitive. Assumes receiver is indexable. Store the second argument 
	value in the indexable element of the receiver indicated by index. Fail 
	if the index is not an Integer or is out of bounds. Or fail if the value is 
	not of the right type for this kind of collection. Answer the value that 
	was stored. Essential. Do not override in a subclass. See Object 
	documentation whatIsAPrimitive."

	<primitive: 61>
	index isInteger
		ifTrue: [(index >= 1 and: [index <= self size])
					ifTrue: [self errorImproperStore]
					ifFalse: [self errorSubscriptBounds: index]].
	index isNumber
		ifTrue: [^self basicAt: index asInteger put: value]
		ifFalse: [self errorNonIntegerIndex]
]

{ #category : #accessing }
TMessageMaker >> basicSize [
	"Primitive. Answer the number of indexable variables in the receiver. 
	This value is the same as the largest legal subscript. Essential. Do not 
	override in any subclass. See Object documentation whatIsAPrimitive."

	<primitive: 62>
	"The number of indexable fields of fixed-length objects is 0"
	^0
]

{ #category : #debug }
TMessageMaker >> defaultLabelForInspector [
	"Answer the default label to be used for an Inspector window on the receiver."
	^self class name
]

{ #category : #accessing }
TMessageMaker >> doesNotUnderstand: aMessage [
	"Package up the message and send it"
	^myTarget syncSend: aMessage.
]

{ #category : #comparing }
TMessageMaker >> hash [
	^self identityHash
]

{ #category : #debug }
TMessageMaker >> inspectorClass [
	"Answer the class of the inspector to be used on the receiver.  Called by inspect; 
	use basicInspect to get a normal (less useful) type of inspector."

	^ Inspector
]

{ #category : #accessing }
TMessageMaker >> instVarAt: index [ 
	"Primitive. Answer a fixed variable in an object. The numbering of the 
	variables corresponds to the named instance variables. Fail if the index 
	is not an Integer or is not the index of a fixed variable. Essential. See 
	Object documentation whatIsAPrimitive."

	<primitive: 73>
	"Access beyond fixed variables."
	^self basicAt: index - self class instSize		
]

{ #category : #accessing }
TMessageMaker >> instVarAt: anInteger put: anObject [ 
	"Primitive. Store a value into a fixed variable in the receiver. The 
	numbering of the variables corresponds to the named instance variables. 
	Fail if the index is not an Integer or is not the index of a fixed variable. 
	Answer the value stored as the result. Using this message violates the 
	principle that each object has sovereign control over the storing of 
	values into its instance variables. Essential. See Object documentation 
	whatIsAPrimitive."

	<primitive: 74>
	"Access beyond fixed fields"
	^self basicAt: anInteger - self class instSize put: anObject
]

{ #category : #accessing }
TMessageMaker >> isKindOf: aClass [ 
	"--- needed for debugging ---"
	self class == aClass
		ifTrue: [^true]
		ifFalse: [^self class inheritsFrom: aClass]
]

{ #category : #accessing }
TMessageMaker >> isMemberOf: aClass [ 
	"Answer whether the receiver is an instance of the class, aClass."
	^self class == aClass
]

{ #category : #'as yet unclassified' }
TMessageMaker >> isMorph [
	"Too often used and abused. Implement it here to say shut up."
	^false
]

{ #category : #testing }
TMessageMaker >> isText [
	^false
]

{ #category : #printing }
TMessageMaker >> printOn: aStream [
	"Append to the argument, aStream, a sequence of characters that  
	identifies the receiver."
	| title |
	title := self class name.
	aStream
		nextPutAll: (title first isVowel ifTrue: ['an '] ifFalse: ['a ']);
		nextPutAll: title
]

{ #category : #printing }
TMessageMaker >> printString [
	"Answer a String whose characters are a description of the receiver. 
	If you want to print without a character limit, use fullPrintString."
	^ self printStringLimitedTo: 50000
]

{ #category : #printing }
TMessageMaker >> printStringLimitedTo: limit [
	"Answer a String whose characters are a description of the receiver.
	If you want to print without a character limit, use fullPrintString."
	| limitedString |
	limitedString := String streamContents: [:s | self printOn: s] limitedTo: limit.
	limitedString size < limit ifTrue: [^ limitedString].
	^ limitedString , '...etc...'
]

{ #category : #private }
TMessageMaker >> setTarget: aTarget [
	myTarget := aTarget.
]

{ #category : #private }
TMessageMaker >> size [
	^myTarget syncSend: (Message selector: #size arguments: #())
]
