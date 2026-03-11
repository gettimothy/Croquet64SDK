Class {
	#name : #TFarRefRegistryTests,
	#superclass : #TestCase,
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'as yet unclassified' }
TFarRefRegistryTests >> testAdding [

	| reg |
	reg := TFarRefRegistry new.
	reg add: 'thingy'.
	reg add: 'bar'.
	reg inspect.

]

{ #category : #'as yet unclassified' }
TFarRefRegistryTests >> testCreation [

	| reg |
	reg := TFarRefRegistry new.
	self assert: (reg isKindOf: TFarRefRegistry).
	self assert: (reg asArray isEmpty).

]
