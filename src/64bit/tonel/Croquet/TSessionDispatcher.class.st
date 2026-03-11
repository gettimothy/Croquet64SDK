"
I'm a connection dispatcher combining TExampleDispatcher and the KSDKDispatcher. 
I use session id's to determine the router to dispatch to, one router per session id.
I use a set of existing routers or I'll creates new routers as I see new session ids.
I also have a start at a logging protocol.
This is intended to be a production dispatcher, not sample code.

Instance variables:
	routers		<Dictionary>		Maps session IDs to routers.
	autoCreate	<Boolean>		If true, create new routers on demand.
	defaultRouterClass	<Behavior>	The default router class to use.
	log <stream>		If non nil log message to this stream.

"
Class {
	#name : #TSessionDispatcher,
	#superclass : #TConnectionDispatcher,
	#instVars : [
		'routers',
		'autoCreate',
		'defaultRouterClass',
		'logStream'
	],
	#category : #'Croquet-Router-Session'
}

{ #category : #accessing }
TSessionDispatcher >> addRouter: aRouter id: aSessionID [
	"May overlap with connection attempt"
	mutex critical:[routers at: aSessionID put: aRouter].
]

{ #category : #accessing }
TSessionDispatcher >> autoCreate [
	^autoCreate
]

{ #category : #accessing }
TSessionDispatcher >> autoCreate: aBool [
	autoCreate := aBool.
]

{ #category : #dispatching }
TSessionDispatcher >> autoCreateNewRouterFor: aSocket sessionID: aSessionID [
	| router |
	self autoCreate ifFalse:[^self errorNoNewRouterFor: aSocket sessionID: aSessionID].
	router := self defaultRouterClass new.
	router autoStop: true. "for auto routers we destroy them programmatically, too"
	router dispatcher: self.
	^router
]

{ #category : #accessing }
TSessionDispatcher >> defaultRouterClass [
	^defaultRouterClass
]

{ #category : #accessing }
TSessionDispatcher >> defaultRouterClass: aClass [
	defaultRouterClass := aClass
]

{ #category : #initialize }
TSessionDispatcher >> destroy [
	routers do:[:each| each destroy].
	super destroy.
]

{ #category : #dispatching }
TSessionDispatcher >> dispatchConnection: aSocket sessionID: aSessionID [
	| router |
	mutex critical:[
		router := routers at: aSessionID ifAbsentPut:[self autoCreateNewRouterFor: aSocket sessionID: aSessionID].
		router futureAcceptConnectionFrom: aSocket.
	].
]

{ #category : #dispatching }
TSessionDispatcher >> errorNoNewRouterFor: aSocket sessionID: aSessionID [
	self error: 'Attempt to create router for ', aSocket remotePrettyString, '.'.

]

{ #category : #server }
TSessionDispatcher >> futureAcceptConnectionFrom: aSocket [
	self logMessage: 'Connection from ', aSocket remotePrettyString, '.'.
	super futureAcceptConnectionFrom: aSocket.
]

{ #category : #initialize }
TSessionDispatcher >> initialize [
	super initialize.
	routers := Dictionary new.
	self autoCreate: true.
]

{ #category : #server }
TSessionDispatcher >> logError: error [
	logStream ifNil: [super logError: error] ifNotNil: [self logMessage: error description].

]

{ #category : #server }
TSessionDispatcher >> logMessage: aString [
	| mtime |
	logStream ifNotNil: [
		mtime := DateAndTime now.
		logStream cr.
		mtime printYMDOn: logStream.
		logStream nextPut: $T.
		mtime printHMSOn: logStream.
		logStream
			nextPutAll: ' : 	';
			nextPutAll: aString;
			flush
	].
]

{ #category : #accessing }
TSessionDispatcher >> logStream [
	^logStream
]

{ #category : #accessing }
TSessionDispatcher >> logStream: aStream [
	logStream := aStream
]

{ #category : #accessing }
TSessionDispatcher >> routers [
	^routers
]

{ #category : #accessing }
TSessionDispatcher >> routers: aDictionary [
	routers := aDictionary
]
