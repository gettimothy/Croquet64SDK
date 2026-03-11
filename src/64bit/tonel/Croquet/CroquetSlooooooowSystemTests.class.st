"
Those tests that you do NOT want to run casually.
"
Class {
	#name : #CroquetSlooooooowSystemTests,
	#superclass : #TestCase,
	#category : #'Croquet-Kernel-Tests'
}

{ #category : #tests }
CroquetSlooooooowSystemTests >> testDecompileAll [
	"Make sure we can decompile all methods"
	CompiledMethod allInstances do:[:cm| 
		self shouldnt:[cm methodNode] raise: Error.
	].
]

{ #category : #tests }
CroquetSlooooooowSystemTests >> testRetrieveAllSources [
	"Make sure we can retrieve the source code of all methods"
	CompiledMethod allInstances do:[:cm| 
		self shouldnt:[cm getSourceFromFile] raise: Error.
	].
]

{ #category : #tests }
CroquetSlooooooowSystemTests >> testRetrieveAllTimestamps [
	"Make sure we can retrieve the source code of all methods"
	CompiledMethod allInstances do:[:cm| 
		self shouldnt:[cm timeStamp notNil] raise: Error.
	].
]
