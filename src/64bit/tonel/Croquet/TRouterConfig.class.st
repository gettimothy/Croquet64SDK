"
Abstract top-level class for croquet router/dispatcher configuration still in progress
"
Class {
	#name : #TRouterConfig,
	#superclass : #Object,
	#category : #'Croquet-Router-Session'
}

{ #category : #'as yet unclassified' }
TRouterConfig class >> example [

	^(self new)
	
]

{ #category : #'as yet unclassified' }
TRouterConfig >> dispatcherClass [

	^TExampleDispatcher
]
