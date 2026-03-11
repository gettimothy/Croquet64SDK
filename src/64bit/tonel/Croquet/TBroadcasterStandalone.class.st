"
Broadcaster based on WebSockets
"
Class {
	#name : #TBroadcasterStandalone,
	#superclass : #Object,
	#instVars : [
		'broadcaster',
		'webserver',
		'mutex',
		'sockets'
	],
	#classVars : [
		'Default',
		'DefaultPort'
	],
	#category : #'Croquet-Contacts'
}

{ #category : #'as yet unclassified' }
TBroadcasterStandalone class >> default [
	"A default WebServer instance. Mostly for the examples."

	^Default ifNil:[Default := self new].
]

{ #category : #'class initialization' }
TBroadcasterStandalone class >> initialize [
	"TContactPoint initialize"
	DefaultPort := 8080.
]

{ #category : #'as yet unclassified' }
TBroadcasterStandalone class >> reset [		"WebServer reset"
	"Reset the default WebServer instance."

	Default ifNotNil:[
		Default destroy.
		Default := nil.
	].
]

{ #category : #initialize }
TBroadcasterStandalone >> destroy [

	webserver ifNotNil:[
		webserver destroy.
		webserver := nil
	].

]

{ #category : #initialize }
TBroadcasterStandalone >> initialize [
	super initialize.
	mutex := TMutex new.
	sockets := OrderedCollection new.

	self startBroadcaster.
]

{ #category : #websocket }
TBroadcasterStandalone >> runBroadcaster [

	webserver := WebServer new.
	webserver listenOn: 8080 "interface: (NetNameResolver addressFromString: '10.0.1.6')".

	webserver addService: '/' action:[:req|
		req send200Response: '<div>Croquet TContactPoint broadcaster</div>' contentType: 'text/html'.
	].
	
	webserver addService: '/broadcast' action:[:req |
		|ws|	
		"Implements the WebSocket broadcaster"
		ws := req asWebSocket.
		ws timeout: 45.
		Transcript cr; show: 'New ', ws.

		ws onMessage:[:data|
			
			mutex critical:[sockets do:[:s| s send: data]].
		].
		ws onClose:[
			Transcript cr; show: 'Closing ', ws.
			mutex critical:[sockets remove: ws ifAbsent:[]].
		].
		ws onError:[:ex|

			Transcript cr; show: ws.
			Transcript cr; show: ex description.
			Transcript cr; show: ex signalerContext longStack.
		].
	
		mutex critical:[sockets add: ws].
		ws run
		
]
]

{ #category : #'as yet unclassified' }
TBroadcasterStandalone >> startBroadcaster [
	self stopBroadcaster.
	broadcaster := self fork: #runBroadcaster at: Processor lowIOPriority.

]

{ #category : #'as yet unclassified' }
TBroadcasterStandalone >> stopBroadcaster [

	broadcaster ifNotNil:[
		self destroy.
		broadcaster terminate].
	broadcaster := nil.
]
