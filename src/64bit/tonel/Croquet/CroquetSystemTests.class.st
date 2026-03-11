"
A test suite to ensure some system-wide properties for Croquet.
"
Class {
	#name : #CroquetSystemTests,
	#superclass : #TestCase,
	#category : #'Croquet-Kernel-Tests'
}

{ #category : #sanity }
CroquetSystemTests >> isPackageCategoryCovered: catName [
	"Answer true if this category is covered by an MC package"
	| map cat idx |
	map := MCWorkingCopy registry.
	cat := catName.
	[map includesKey: (MCPackage named: cat)] whileFalse:[
		idx := cat lastIndexOf: $- ifAbsent:[^false].
		cat := cat copyFrom: 1 to: idx-1.
	].
	^true
]

{ #category : #'compiled methods' }
CroquetSystemTests >> testCompiledMethodsAreNew [
	"ensure all compiled methods have their MethodProperties"
	CompiledMethod allInstancesDo:[:cm|
		self assert: (cm properties isKindOf: MethodProperties).
	].
]

{ #category : #'compiled methods' }
CroquetSystemTests >> testCompiledMethodsHaveMethodClass [
	"ensure all compiled methods have their methodClass"
	CompiledMethod allInstancesDo:[:cm|
		self assert: (cm methodClass notNil).
	].
]

{ #category : #'compiled methods' }
CroquetSystemTests >> testCompiledMethodsHaveSelector [
	"ensure all compiled methods have their selector"
	CompiledMethod allInstancesDo:[:cm|
		self assert: (cm selector notNil).
	].
]

{ #category : #sanity }
CroquetSystemTests >> testNoLooseExtensionMethods [
	"Ensure we have no loose extension methods hanging around"
	Smalltalk allClassesDo:[:cls|
		cls organization categories do:[:cat|
			(cat at: 1) = $* ifTrue:["extension category"
				self assert: (self isPackageCategoryCovered: cat allButFirst).
			].
		].
	].
]

{ #category : #sanity }
CroquetSystemTests >> testNoLooseSystemCategories [
	"Ensure we have no loose system categories around"
	SystemOrganization categories do:[:cat|
		self assert: (self isPackageCategoryCovered: cat).
	].
]
