"
I am a trivial little contact point for Croquet. I broadcast a single port that another Croquet system can use to connect itself to. I am NOT an industrial strength rendevouz server.

Based on WebSockets
"
Class {
	#name : #TContactPointWS,
	#superclass : #Object,
	#instVars : [
		'broadcastContacts',
		'udpSocket',
		'udpListener',
		'broadcaster',
		'listener',
		'contactsByName',
		'contactsByID',
		'wsListener',
		'wsBroadcaster',
		'mutex',
		'hostName'
	],
	#classVars : [
		'DefaultPort'
	],
	#category : #'Croquet-Contacts'
}

{ #category : #'class initialization' }
TContactPointWS class >> initialize [
	"TContactPoint initialize"
	DefaultPort := 43215.
]

{ #category : #accessing }
TContactPointWS >> addBroadcast: bc [

	broadcastContacts add: bc.

]

{ #category : #accessing }
TContactPointWS >> addContact: cc [ 
	contactsByName at: cc name ifAbsentPut:[ cc ].
	contactsByID at: cc id ifAbsentPut:[ cc ].
]

{ #category : #accessing }
TContactPointWS >> contactsByID [
	^contactsByID
]

{ #category : #accessing }
TContactPointWS >> contactsByName [
	^contactsByName
]

{ #category : #initialize }
TContactPointWS >> destroy [
	self stopUdpListener.
	self stopBroadcaster.

]

{ #category : #accessing }
TContactPointWS >> hostName [
	^hostName
]

{ #category : #accessing }
TContactPointWS >> hostName: aName [
	hostName := aName
]

{ #category : #initialize }
TContactPointWS >> initialize [

	super initialize.
	mutex := TMutex new.
	contactsByName := Dictionary new.
	contactsByID := Dictionary new.
	broadcastContacts := OrderedCollection new.
	
	self hostName: 'http://localhost:8080/broadcast'
	
]

{ #category : #broadcaster }
TContactPointWS >> runBroadcaster [
	| delay |
	
	"wsBroadcaster := WebClient webSocketTo: 'http://localhost:8080/broadcast'."
	delay := Delay forSeconds: 5.

	[true] whileTrue:[
		broadcastContacts do:[:bc |
			|obj sendObj ws |
			
			ws := WebClient webSocketTo: self hostName "'http://localhost:8080/broadcast'".
			sendObj := Dictionary new.
			sendObj  at: 'msg' put: 'CRQT';
							at: 'id' put: bc id hex;
							at: 'name' put: bc name;
							at: 'address' put:  bc address hex;
							at: 'port' put: bc port;
							yourself.
							
				obj :=	WebUtils jsonEncode: sendObj.
				"Transcript show: 'send contact'; cr. "
				ws send: obj.
				ws close.
	].

		delay wait.
	].
]

{ #category : #'udp listener' }
TContactPointWS >> runUdpListener [

	wsListener := WebClient webSocketTo: self hostName "'http://localhost:8080/broadcast'".
	wsListener onMessage:[:data| 
		
		|decode cc|

		decode := WebUtils jsonDecode: data readStream.
		
					"Transcript show: 'get contact - ', decode; cr."
		
					cc := TContact new fromData: decode.
					contactsByName at: cc name ifAbsentPut:[ cc ].
					contactsByID at: cc id ifAbsentPut:[ cc ].
		].
	
		wsListener run


]

{ #category : #initialize }
TContactPointWS >> start [

	self startBroadcaster.
	self startUdpListener.
	
]

{ #category : #broadcaster }
TContactPointWS >> startBroadcaster [
	self stopBroadcaster.
	broadcaster := self fork: #runBroadcaster at: Processor userInterruptPriority."lowIOPriority".
]

{ #category : #'udp listener' }
TContactPointWS >> startUdpListener [
	self stopUdpListener.
	udpListener := self fork: #runUdpListener at: Processor userInterruptPriority. "lowIOPriority."

]

{ #category : #broadcaster }
TContactPointWS >> stopBroadcaster [
	broadcaster ifNotNil:[
		wsBroadcaster ifNotNil:[wsBroadcaster close].
		broadcaster terminate].
	broadcaster := nil.
]

{ #category : #'udp listener' }
TContactPointWS >> stopUdpListener [
	udpListener ifNotNil:[
		wsListener ifNotNil:[wsListener close.].
		udpListener terminate].
	udpListener := nil.
]
