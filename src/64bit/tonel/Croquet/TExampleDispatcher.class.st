"
(c) 2006 Qwaq Inc. An example connection dispatcher. Uses a set of existing routers or creates new example routers.

Instance variables:
	routers		<Dictionary>		Maps session IDs to routers.
	autoCreate	<Boolean>		If true, create new routers on demand.
	defaultRouterClass	<Behavior>	The default router class to use.

"
Class {
	#name : #TExampleDispatcher,
	#superclass : #TConnectionDispatcher,
	#instVars : [
		'routers',
		'autoCreate',
		'defaultRouterClass'
	],
	#category : #'Croquet-Router-Example'
}

{ #category : #accessing }
TExampleDispatcher >> addRouter: aRouter id: aSessionID [
	"May overlap with connection attempt"
	mutex critical:[routers at: aSessionID put: aRouter].
]

{ #category : #accessing }
TExampleDispatcher >> autoCreate [
	"auto create routers"
	^autoCreate
]

{ #category : #accessing }
TExampleDispatcher >> autoCreate: aBool [
	autoCreate := aBool.
]

{ #category : #dispatching }
TExampleDispatcher >> autoCreateNewRouter [
	| router |
	autoCreate ifFalse:[^self error: 'Cannot create new routers'].
	router := defaultRouterClass new.
	router autoStop: true. "for auto routers we destroy them programmatically, too"
	^router
]

{ #category : #accessing }
TExampleDispatcher >> defaultRouterClass [
	^defaultRouterClass
]

{ #category : #accessing }
TExampleDispatcher >> defaultRouterClass: aClass [
	defaultRouterClass := aClass
]

{ #category : #initialize }
TExampleDispatcher >> destroy [
	routers do:[:each| each destroy].
	super destroy.
]

{ #category : #dispatching }
TExampleDispatcher >> dispatchConnection: aSocket sessionID: aSessionID [
	| router |
	mutex critical:[
		router := routers at: aSessionID ifAbsentPut:[self autoCreateNewRouter].
		router futureAcceptConnectionFrom: aSocket.
	].
]

{ #category : #initialize }
TExampleDispatcher >> initialize [
	super initialize.
	routers := Dictionary new.
	autoCreate := true.
]

{ #category : #accessing }
TExampleDispatcher >> routers [
	^routers
]

{ #category : #accessing }
TExampleDispatcher >> routers: aDictionary [
	routers := aDictionary
]
