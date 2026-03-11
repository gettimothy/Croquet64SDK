"
I am a trivial little contact point for Croquet. I broadcast a single port that another Croquet system can use to connect itself to. I am NOT an industrial strength rendevouz server.
"
Class {
	#name : #TContactPoint,
	#superclass : #Object,
	#instVars : [
		'broadcastContacts',
		'udpSocket',
		'udpListener',
		'mutex',
		'broadcaster',
		'listener',
		'contactsByName',
		'contactsByID'
	],
	#classVars : [
		'DefaultPort'
	],
	#category : #'Croquet-Contacts'
}

{ #category : #'class initialization' }
TContactPoint class >> initialize [
	"TContactPoint initialize"
	DefaultPort := 43215.
]

{ #category : #accessing }
TContactPoint >> addBroadcast: bc [

	broadcastContacts add: bc.

]

{ #category : #accessing }
TContactPoint >> addContact: cc [ 
	contactsByName at: cc name ifAbsentPut:[ cc ].
	contactsByID at: cc id ifAbsentPut:[ cc ].
]

{ #category : #accessing }
TContactPoint >> contactsByID [
	^contactsByID
]

{ #category : #accessing }
TContactPoint >> contactsByName [
	^contactsByName
]

{ #category : #initialize }
TContactPoint >> destroy [
	self stopUdpListener.
	self stopBroadcaster.
	udpSocket ifNotNil:[udpSocket destroy].
	udpSocket := nil.
]

{ #category : #initialize }
TContactPoint >> initialize [
	super initialize.
	mutex := TMutex new.
	contactsByName := Dictionary new.
	contactsByID := Dictionary new.
	broadcastContacts := OrderedCollection new.
	udpSocket := Socket newUDP.
	udpSocket setOption: 'SO_REUSEADDR' value: 1.
	udpSocket setOption: 'SO_REUSEPORT' value: 1.
	udpSocket setPort: DefaultPort.   "magic listening port"
	udpSocket setOption: 'SO_BROADCAST' value: 1.
	self startUdpListener.
	self startBroadcaster.
]

{ #category : #broadcaster }
TContactPoint >> runBroadcaster [
	| delay address |
	address := ByteArray with: 255 with: 255 with: 255 with: 255. "broadcast"
	delay := Delay forSeconds: 5.

	[true] whileTrue:[
		broadcastContacts do:[:bc |
			self sendPacket: bc buffer size: bc buffer size address: address port: DefaultPort.
		].
		delay wait.
	].
]

{ #category : #'udp listener' }
TContactPoint >> runUdpListener [
	| buffer count address port cc |
	buffer := ByteArray new: 2048.
	[true] whileTrue:[
	
		udpSocket waitForData.
		"Note: The following is an oddity in the Squeak socket implementation. 
		The remote (peer) address/port will be set if a datagram has been received."
		mutex critical:[
			self halt.
			count := [udpSocket receiveSomeDataInto: buffer startingAt: 1]
				on: Error do:[:ex| ex return: -1].
			address := udpSocket remoteAddress.
			port := udpSocket remotePort.
		].
		count > 40 ifTrue:[
			(buffer copyFrom:1 to:4) asString = 'CRQT' ifTrue:[
				"Grab the port"
				port := buffer unsignedShortAt: 5 bigEndian: true.
				" is this one of mine?"
				(broadcastContacts findFirst:[:bc | bc port = port]) = 0 ifTrue:[ 
					cc := TContact new address: address buffer: buffer count: count.
					contactsByName at: cc name ifAbsentPut:[ cc ].
					contactsByID at: cc id ifAbsentPut:[ cc ].
				].
			].
		].
	].
]

{ #category : #broadcaster }
TContactPoint >> sendPacket: data size: size address: address port: port [
	| count |

	mutex critical:[
		udpSocket setPeer: address port: port.
		count := [udpSocket sendSomeData: data startIndex: 1 count: size] 
			on: Error do:[:ex| 
				ex return: -1].
	].
	^count
]

{ #category : #broadcaster }
TContactPoint >> startBroadcaster [
	self stopBroadcaster.
	broadcaster := self fork: #runBroadcaster at: Processor userInterruptPriority.
]

{ #category : #'udp listener' }
TContactPoint >> startUdpListener [
	self stopUdpListener.
	udpListener := self fork: #runUdpListener at: Processor userInterruptPriority.
]

{ #category : #broadcaster }
TContactPoint >> stopBroadcaster [
	broadcaster ifNotNil:[broadcaster terminate].
	broadcaster := nil.
]

{ #category : #'udp listener' }
TContactPoint >> stopUdpListener [
	udpListener ifNotNil:[udpListener terminate].
	udpListener := nil.
]
