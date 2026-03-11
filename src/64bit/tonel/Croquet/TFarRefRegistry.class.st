"
A registry for managing TFarRefs
"
Class {
	#name : #TFarRefRegistry,
	#superclass : #Object,
	#instVars : [
		'array',
		'tally',
		'flag'
	],
	#category : #'Croquet-Kernel-Support'
}

{ #category : #accessing }
TFarRefRegistry >> add: anObject [
	"Include anObject as one of the receiver's elements, but only if
	not already present. Answer farRef."
	| index |
	anObject ifNil: [self error: 'Sets cannot meaningfully contain nil as an element'].
	index := self findElementOrFlag: anObject.
	(array at: index) == flag ifTrue:[self atNewIndex: index put: anObject].
	^anObject
]

{ #category : #accessing }
TFarRefRegistry >> addAll: aCollection [
	aCollection do:[:each| self add: each].
]

{ #category : #accessing }
TFarRefRegistry >> allForIsland: island do: block [

	self
		do: [ :each |
			(each sameIslandAs: island )
				ifTrue: [ block value: each ]
		].
]

{ #category : #converting }
TFarRefRegistry >> asArray [
	^Array streamContents:[:s| self do:[:ref| s nextPut: ref]].
]

{ #category : #private }
TFarRefRegistry >> atNewIndex: index put: anObject [
	array at: index put: anObject.
	tally := tally + 1.
	self fullCheck.
]

{ #category : #accessing }
TFarRefRegistry >> do: aBlock [
	| obj |
	tally = 0 ifTrue:[^self].
	1 to: array size do:[:i|
		((obj := array at: i) == nil or:[obj == flag]) ifFalse:[aBlock value: obj].
	].
]

{ #category : #private }
TFarRefRegistry >> findElementOrFlag: anObject [
	"Answer the index of a first slot containing either a nil (indicating an empty slot) or an element that matches the given object. Answer the index of that slot or zero. Fail if neither a match nor an empty slot is found."

	| index |
	[(index := self scanFor: anObject) = 0] whileTrue:[self grow].
	^index
]

{ #category : #private }
TFarRefRegistry >> fullCheck [
	"Keep array at least 1/4 free for decent hash behavior"
	| minFree nowFree |
	minFree := array size // 4 max: 1.
	nowFree := array size - tally.
	nowFree > minFree ifTrue:[^self].
	"Make some room by dumping niled out elements"
	self growTo: array size.
	nowFree := array size - tally.
	nowFree > minFree ifTrue:[
		"Try to shrink if we have very items"
		tally < minFree ifTrue:[self shrink].
		^self].
	"Really grow"
	self grow.
]

{ #category : #accessing }
TFarRefRegistry >> grow [
	"Grow the elements array and reinsert the old elements"
	self growTo: array size + self growSize
]

{ #category : #private }
TFarRefRegistry >> growSize [
	^ array size max: 2
]

{ #category : #private }
TFarRefRegistry >> growTo: anInteger [
	"Grow the elements array and reinsert the old elements"

	| oldElements |
	oldElements := array.
	array := WeakArray new: anInteger.
	array atAllPut: flag.
	tally := 0.
	oldElements do:[:obj |
		(obj == flag or: [obj == nil]) ifFalse: [
			array at: (self findElementOrFlag: obj ) put: obj.
			tally := tally + 1.
		]
	].
]

{ #category : #initialize }
TFarRefRegistry >> initialize [
	flag := Object new.
	tally := 0.
	array := WeakArray new: (Set sizeFor: 40).
	array atAllPut: flag.
]

{ #category : #accessing }
TFarRefRegistry >> rehash [
	self growTo: array size.
]

{ #category : #accessing }
TFarRefRegistry >> removeAllForIsland: island [
	"I'm not sure if I should use flag or nil to force remove the elements."

	| obj |
	tally = 0
		ifTrue:[^self].
	1
		to: array size
		do:[ :i |
			((obj := array at: i) == nil or:[obj == flag])
				ifFalse:[
					(obj sameIslandAs: island)
						ifTrue: [
							array at: i put: flag .
							tally := tally - 1.
						 ]
				].
		].
]

{ #category : #private }
TFarRefRegistry >> scanFor: anObject [
	"Scan the key array for the first slot containing either a _flag_ (indicating an empty slot) or an element that matches anObject. Answer the index of that slot or zero if no slot is found. This method will be overridden in various subclasses that have different interpretations for matching elements."
"Ignore nil elements...they are from the weak array finalization and will get cleaned up during the grow process"

	| finish hash start element |
	finish := array size.
	finish > 4096
		ifTrue: [hash := anObject identityHash * (finish // 4096)]
		ifFalse: [hash := anObject identityHash].
	start := (hash \\ array size) + 1.

	"Search from (hash mod size) to the end."
	start to: finish do:[:index | 
		(element := array at: index) ifNotNil:[
			(element == flag or: [element == anObject])
				ifTrue: [^ index ]]].

	"Search from 1 to where we started."
	1 to: start-1 do:[:index | 
		(element := array at: index) ifNotNil:[
			(element == flag or: [element == anObject])
				ifTrue: [^ index ]]].

	^ 0  "No match AND no empty slot"
]

{ #category : #accessing }
TFarRefRegistry >> shrink [
	"Shrink the elements array and reinsert the old elements"
	self growTo: (Set sizeFor: tally)
]
