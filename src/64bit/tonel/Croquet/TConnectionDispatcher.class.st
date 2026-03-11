"
This class takes incoming Croquet connection requests and transfers them to the appropriate router. Subclasses must implement the specific mapping required.

Instance variables:
	socket		<Socket>		The server socket accepting the incoming connections.
	server		<Process>	The process handling incoming connections.
	mutex		<TMutex>	Mutex to get exclusive access to the dispatcher.
	sessions		<Dictionary>	The mapping from session ID to router.
	autoCreate	<Boolean>	If true, non-existing sessions are automatically created.

Class variables:
	Default		<TSessionDispatcher>	The default session dispatcher (if any)
	Port			<Integer>	The port for the default session dispatcher

"
Class {
	#name : #TConnectionDispatcher,
	#superclass : #Object,
	#instVars : [
		'socket',
		'server',
		'mutex'
	],
	#classVars : [
		'Default',
		'Port'
	],
	#category : #'Croquet-Router-Common'
}

{ #category : #ui }
TConnectionDispatcher class >> changePortFrom: aButton [
	| port |
	port := FillInTheBlank request: 'Enter port number' initialAnswer: Port printString.
	port isEmptyOrNil ifTrue:[^nil].
	Port := Number readFrom: port.
	aButton label: 'Port: ', Port printString.
]

{ #category : #accessing }
TConnectionDispatcher class >> default [
	"TSessionDispatcher default listenOn: 1234"
	^Default ifNil:[Default := self new]
]

{ #category : #accessing }
TConnectionDispatcher class >> reset [
	Default ifNotNil:[Default destroy].
	Default := nil
]

{ #category : #ui }
TConnectionDispatcher class >> startOrStopFrom: aButton [
	Default ifNil:["start default"
		Default := self new.
		Default listenOn: Port.
		aButton color: Color red.
		aButton label: 'Stop Dispatcher'.
	] ifNotNil:["stop default"
		Default destroy.
		Default := nil.
		aButton color: Color green.
		aButton label: 'Start Dispatcher'.
	].
]

{ #category : #server }
TConnectionDispatcher >> acceptConnectionFrom: aSocket [
	"Accept a new client socket"
	| count id |
	"Disable TCP delays"
	aSocket setOption: 'TCP_NODELAY' value: true.
	id := TObjectID nilObjectID.
	aSocket waitForData.
	count := 0.
	[count < id size] whileTrue:[
		aSocket isConnected ifFalse:[ConnectionClosed signal:'Connection closed'].
		count := count + (aSocket receiveDataInto: id startingAt: count+1).
	].
	self dispatchConnection: aSocket sessionID: id.
]

{ #category : #accessing }
TConnectionDispatcher >> address [
	"Note: This address might have to be different if you're behind a NAT"
	^NetNameResolver localHostAddress
]

{ #category : #server }
TConnectionDispatcher >> configureServer [
]

{ #category : #initialize }
TConnectionDispatcher >> destroy [
	"Destroy the session dispatcher"
	server ifNotNil:[
		server terminate.
		server := nil.
	].
	socket ifNotNil:[
		socket destroy.
		socket := nil.
	].
]

{ #category : #server }
TConnectionDispatcher >> dispatchConnection: aSocket sessionID: aSessionID [
	"Dispatch the socket to the appropriate router."
	^self subclassResponsibility
]

{ #category : #server }
TConnectionDispatcher >> futureAcceptConnectionFrom: aSocket [
	"Fork it off"
	[
		self log futureAcceptConnectionFrom: aSocket.
		[self acceptConnectionFrom: aSocket]
			on: Error do:[:ex| 
				self logError: ex.
				aSocket destroy.
				ex return.
			]
	] fork.
]

{ #category : #initialize }
TConnectionDispatcher >> initialize [
	"Initialize the receiver"
	super initialize.
	mutex := TMutex new.
]

{ #category : #initialize }
TConnectionDispatcher >> listenOn: aPort [
	"Start me on the given port"
	^self listenOn: aPort interface: nil
]

{ #category : #initialize }
TConnectionDispatcher >> listenOn: port interface: interface [
	"Start me on the given port/interface"
	^self listenOn: port interface: interface backlogSize: 8
]

{ #category : #initialize }
TConnectionDispatcher >> listenOn: port interface: interface backlogSize: backlog [
	"Start me on the given port/interface"
	socket := Socket newTCP.
	socket listenOn: port backlogSize: backlog.
	self startServer.
]

{ #category : #server }
TConnectionDispatcher >> logError: error [
	"Log an error"
	TLogger withLogFileDo:[:file|
		file nextPutAll: error description.
		error signalerContext errorReportOn: file.
	].
]

{ #category : #accessing }
TConnectionDispatcher >> port [
	^socket port
]

{ #category : #server }
TConnectionDispatcher >> runServer [
	"Run the server loop"
	| connectionSocket |
	self configureServer.
	[true] whileTrue:[
		connectionSocket := socket waitForAcceptFor: 60.
		"Fork this off since or else errors in acceptClient: kill the listener"
		connectionSocket ifNil: [socket isValid ifFalse: [^ self stopServer "Squeak just resumed after a suspend"]]
			ifNotNil:[self futureAcceptConnectionFrom: connectionSocket].
	].
]

{ #category : #server }
TConnectionDispatcher >> startServer [
	"Start the server process"
	self stopServer.
	server := self fork:  #runServer at: Processor lowIOPriority.
]

{ #category : #server }
TConnectionDispatcher >> stopServer [
	"Stop the server process"
	server ifNotNil:[server terminate].
	server := nil.
]
