Extension { #name : #Vector }

{ #category : #'*Croquet' }
Vector >> dot: aFloatVector [
	"Primitive. Return the dot product of the receiver and the argument.
	Fail if the argument is not of the same size as the receiver."

	| result |
	<primitive: 'primitiveDotProduct' module: 'Float64ArrayPlugin'>
	self size = aFloatVector size ifFalse:[^self error:'Must be equal size'].
	result := 0.0.
	1 to: self size do:[:i|
		result := result + ((self at: i) * (aFloatVector at: i)).
	].
	^result
]

{ #category : #'*Croquet' }
Vector >> primAddArray: floatArray [

	<primitive: 'primitiveAddFloat64Array' module: 'Float64ArrayPlugin'>
	self isOfSameSizeCheck: floatArray.
	1 to: self size do:[:i| self at: i put: (self at: i) + (floatArray at: i)].
]

{ #category : #'*Croquet' }
Vector >> primAddScalar: scalarValue [

	<primitive: 'primitiveAddScalar' module: 'Float64ArrayPlugin'>
	1 to: self size do:[:i| self at: i put: (self at: i) + scalarValue].
]

{ #category : #'*Croquet' }
Vector >> primDivArray: floatArray [

	<primitive: 'primitiveDivFloat64Array' module: 'Float64ArrayPlugin'>
	self isOfSameSizeCheck: floatArray.
	1 to: self size do:[:i| self at: i put: (self at: i) / (floatArray at: i)].
]

{ #category : #'*Croquet' }
Vector >> primDivScalar: scalarValue [

	<primitive: 'primitiveDivScalar' module: 'Float64ArrayPlugin'>
	1 to: self size do:[:i| self at: i put: (self at: i) / scalarValue].
]

{ #category : #'*Croquet' }
Vector >> primMulArray: floatArray [

	<primitive: 'primitiveMulFloat64Array' module: 'Float64ArrayPlugin'>
	self isOfSameSizeCheck: floatArray.
	1 to: self size do:[:i| self at: i put: (self at: i) * (floatArray at: i)].
]

{ #category : #'*Croquet' }
Vector >> primMulScalar: scalarValue [

	<primitive: 'primitiveMulScalar' module: 'Float64ArrayPlugin'>
	1 to: self size do:[:i| self at: i put: (self at: i) * scalarValue].
]

{ #category : #'*Croquet' }
Vector >> primSubArray: floatArray [

	<primitive: 'primitiveSubFloat64Array' module: 'Float64ArrayPlugin'>
	self isOfSameSizeCheck: floatArray.
	1 to: self size do:[:i| self at: i put: (self at: i) - (floatArray at: i)].
]

{ #category : #'*Croquet' }
Vector >> primSubScalar: scalarValue [

	<primitive: 'primitiveSubScalar' module: 'Float64ArrayPlugin'>
	1 to: self size do:[:i| self at: i put: (self at: i) - scalarValue].
]

{ #category : #'*Croquet' }
Vector >> sum [

	<primitive: 'primitiveSum' module: 'Float64ArrayPlugin'>
	^ super sum
]
