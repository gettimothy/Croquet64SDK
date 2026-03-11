"
I relay messages on a socket.

Instance variables:
	address		<ByteArray>			The ip address of the connection.
	port			<Integer>			The port for the connection.
	socket		<Socket>				The relay socket.
	stream		<SocketStream>		The socket stream for easier decoding.
	buffer		<ByteArray>			The buffer for send operations.
	eventQueue	<SharedQueue>		The queue for scheduling further messages.
	outQueue	<SharedQueue>		The queue for outgoing messages.
	reader		<Process>			The reader process
	writer		<Process>			The writer process
	recvCypher	<StreamCypher>		The stream cypher for receiving messages
	sendCypher	<StreamCypher>		The stream cypher for sending messages
	facets		<Dictionary>			The facets defined for this relay.
	recvCount	<Integer>			Number of messages received.
	sendCount	<Integer>			Number of messages sent.
	recvAmount	<Integer>			Overall number of bytes received.
	sendAmount	<Integer>			Overall number of bytes sent.

"
Class {
	#name : #TMessageRelay,
	#superclass : #Object,
	#instVars : [
		'address',
		'port',
		'socket',
		'buffer',
		'eventQueue',
		'outQueue',
		'reader',
		'writer',
		'recvCypher',
		'sendCypher',
		'facets',
		'recvCount',
		'sendCount',
		'recvAmount',
		'sendAmount',
		'isRecording',
		'messageRecorder'
	],
	#classVars : [
		'LargePackets',
		'SmallPackets'
	],
	#category : #'Croquet-Router-Common'
}

{ #category : #'class initialization' }
TMessageRelay class >> initialize [
	"TMessageRelay initialize"
	SmallPackets := 0.
	LargePackets := 0.
]

{ #category : #facets }
TMessageRelay >> addMessageFacet: aFacet [
	"Add the given message send as a facet under the provided 128 bit id"
	| fid msgSend |
	aFacet isSymbol 
		ifTrue:[msgSend := self messageFacetNamed: aFacet]
		ifFalse:[msgSend := aFacet].
	fid := TObjectID for: 'Facet'.
	facets at: fid put: msgSend.
	^fid
]

{ #category : #accessing }
TMessageRelay >> address [
	^address
]

{ #category : #connecting }
TMessageRelay >> address: hostName port: portNum [
	"Connect me to the router"
	hostName isString
		ifTrue:[address := NetNameResolver addressForName: hostName]
		ifFalse:[address := hostName asByteArray].
	port := portNum.

]

{ #category : #connecting }
TMessageRelay >> connect [
	"Connect to the router"
	socket := Socket newTCP.
	[socket connectTo: address port: port.
	socket waitForConnectionFor: 5] on: Error do:[:ex|
		socket destroy.
		socket := nil.
		ex return.
	].
	socket ifNil:[^false].
	socket isConnected ifFalse:[
		socket destroy.
		socket := nil.
		^false].
	"Disable TCP delays"
	socket setOption: 'TCP_NODELAY' value: true.
	self startUp.
	^true
]

{ #category : #connecting }
TMessageRelay >> connectTo: hostName port: portNum sessionID: sessionID [
	"Connect me to the router"
	| s |
	self address: hostName port: portNum.
	self connect.
	"If running via loopback failure can happen immediately so guard against it"
	(s := socket) ifNotNil:[s isConnected ifTrue:[
		self sendData: sessionID count: sessionID size.
	]].
]

{ #category : #crc }
TMessageRelay >> crcError: aString [
	^CRCError signal: aString
]

{ #category : #initialize }
TMessageRelay >> destroy [
	self stopReaderProcess.
	self stopWriterProcess.
	socket ifNotNil:[
		socket destroy.
		socket := nil.
	].

]

{ #category : #reader }
TMessageRelay >> errorNoSuchFacet: fid [
	"No facet with the given id exists. Raise an error, close the connection whatever."
	self error: 'No such facet: ', fid printString.

]

{ #category : #accessing }
TMessageRelay >> eventQueue [
	^eventQueue
]

{ #category : #accessing }
TMessageRelay >> eventQueue: aQueue [
	eventQueue := aQueue
]

{ #category : #accessing }
TMessageRelay >> facets [
	^facets
]

{ #category : #accessing }
TMessageRelay >> facets: aMap [
	facets := aMap
]

{ #category : #initialize }
TMessageRelay >> handleError: exception stack: longStack [

	self destroy.
]

{ #category : #initialize }
TMessageRelay >> initialize [
	super initialize.
	facets := Dictionary new.
	outQueue := SharedQueue new.
	buffer := ByteArray new: 512.
	recvCount := 0.
	sendCount := 0.
	recvAmount := 0.
	sendAmount := 0.
	isRecording := nil.
	messageRecorder := nil.

]

{ #category : #'as yet unclassified' }
TMessageRelay >> invokeFacet: msg with: data [
	"Invoke the given facet"
	eventQueue nextPut:(msg shallowCopy arguments: {data. self}).
]

{ #category : #reader }
TMessageRelay >> invokeFacet: msg with: data id: id [
	"Invoke the given facet"
	| arguments |
	arguments := {data. self. id shallowCopy} copyFrom: 1 to: msg selector numArgs.
	eventQueue nextPut: (msg shallowCopy arguments: arguments)
]

{ #category : #testing }
TMessageRelay >> isConnected [
	socket ifNil:[^false].
	^socket isConnected
]

{ #category : #facets }
TMessageRelay >> messageFacetNamed: aSelector [
	"Create and answer an invokable facet for the given selector"
	^MessageSend receiver: self selector: aSelector
]

{ #category : #recording }
TMessageRelay >> messageRecorder [
	^messageRecorder
]

{ #category : #recording }
TMessageRelay >> messageRecorder: mr [
	messageRecorder := mr
]

{ #category : #accessing }
TMessageRelay >> outQueue [
	^outQueue
]

{ #category : #accessing }
TMessageRelay >> outQueue: aSharedQueue [
	outQueue := aSharedQueue.
]

{ #category : #accessing }
TMessageRelay >> port [
	^port
]

{ #category : #reader }
TMessageRelay >> receiveDataInto: aBuffer [
	"Handled here since socket only provides partial data"
	| count |
	count := 0.
	[count < aBuffer size] whileTrue:[
		socket isConnected ifFalse:[ConnectionClosed signal:'Connection closed'].
		count := count + (socket receiveDataInto: aBuffer startingAt: count+1).
	].
	recvAmount := recvAmount + count.
]

{ #category : #statistics }
TMessageRelay >> recvAmount [
	"Answer the overall number of bytes received"
	^recvAmount
]

{ #category : #statistics }
TMessageRelay >> recvAmount: aNumber [
	"Set the overall number of bytes received"
	recvAmount := aNumber
]

{ #category : #statistics }
TMessageRelay >> recvCount [
	"Answer the overall number of messages received"
	^recvCount
]

{ #category : #statistics }
TMessageRelay >> recvCount: aNumber [
	"Set the overall number of messages received"
	recvCount := aNumber
]

{ #category : #accessing }
TMessageRelay >> recvCypher [
	^recvCypher
]

{ #category : #accessing }
TMessageRelay >> recvCypher: aCypher [
	recvCypher := aCypher.
]

{ #category : #facets }
TMessageRelay >> revokeMessageFacet: fid [
	"Revoke the facet with the given fid"
	facets removeKey: fid ifAbsent:[].
]

{ #category : #reader }
TMessageRelay >> runReaderProcess [
	"Wire protocol layout
		buf(byte * 8) - Note that this is not encrypted...is this a problem?
			sz (byte * 4) - size of data
			stored(byte * 4) - CRC of data after decryption
		fid(TObjectID * 1) - facetID
		data(byte * sz)
	"

	| fid facet buf sz data done stored crc |
	fid := TObjectID for: 'Facet'.
	buf := ByteArray new: 8.
	done := false.
	[done] whileFalse:[
		[
			buf atAllPut: 0. fid atAllPut: 0.
			socket waitForData.
			self receiveDataInto: buf.
			self receiveDataInto: fid.
			socket isConnected ifFalse:["connection closed"
				^eventQueue nextPut:(MessageSend receiver: self selector: #destroy)
			].
			sz := buf unsignedLongAt: 1 bigEndian: true. "network order"
			stored := buf unsignedLongAt: 5 bigEndian: true.
			data := ByteArray new: sz.
			sz > 0 ifTrue:[self receiveDataInto: data].
			recvCypher ifNotNil:["decrypt facet and actual message data"
				recvCypher process: fid.
				recvCypher process: data.
			].
			"Compute checksum for transmission"
			crc := 16rFFFFFFFF.
			crc := self updateCrc: crc from: 1 to: fid size in: fid.
			crc := self updateCrc: crc from: 1 to: data size in: data.
			crc := crc bitXor: 16rFFFFFFFF.
			stored = crc ifFalse:[self crcError: 'Checksum error'].
			facet := facets at: fid ifAbsent:[self errorNoSuchFacet: fid].
			
			"facet ifNotNil:[self invokeFacet: facet with: data]."
			
			isRecording
				ifNotNil: [messageRecorder recordSz: sz crc: stored fid: fid data: data facet: facet].
			facet ifNotNil:[self invokeFacet: facet with: data id: fid].
			recvCount := recvCount + 1.
		] on: Error do:[:ex|
			eventQueue nextPut:(MessageSend 
				receiver: self 
				selector: #handleError:stack: 
				arguments: (Array with: ex with: ex signalerContext longStack)).
			done := true.
			ex return.
		].
	].

]

{ #category : #writer }
TMessageRelay >> runWriterProcess [
	| datagram done |
	done := false.
	[done] whileFalse:[
		datagram := outQueue next.
		[self sendDatagram: datagram] on: Error do:[:ex|
			eventQueue nextPut:(MessageSend 
				receiver: self 
				selector: #handleError:stack: 
				arguments: (Array with: ex with: ex signalerContext longStack)).
			done := true.
		].
	].
]

{ #category : #statistics }
TMessageRelay >> sendAmount [
	"Answer the overall number of bytes sent"
	^sendAmount
]

{ #category : #statistics }
TMessageRelay >> sendAmount: aNumber [
	"Set the overall number of bytes sent"
	sendAmount := aNumber
]

{ #category : #statistics }
TMessageRelay >> sendCount [
	"Answer the overall number of messages sent"
	^sendCount
]

{ #category : #statistics }
TMessageRelay >> sendCount: aNumber [
	"Set the overall number of messages sent"
	sendCount := aNumber
]

{ #category : #accessing }
TMessageRelay >> sendCypher [
	^sendCypher
]

{ #category : #accessing }
TMessageRelay >> sendCypher: aCypher [
	sendCypher := aCypher
]

{ #category : #writer }
TMessageRelay >> sendData: aBuffer count: size [
	"Send a buffer worth of data"
	socket sendData: aBuffer count: size.
	sendAmount := sendAmount + size.
]

{ #category : #writer }
TMessageRelay >> sendDatagram: datagram [
	"Push the datagram down to the client"
	| facet data ba sz cryptData crc |
	facet := datagram facet.
	data := datagram data.
	"Compute checksum for transmission"
	crc := 16rFFFFFFFF.
	crc := self updateCrc: crc from: 1 to: facet size in: facet.
	crc := self updateCrc: crc from: 1 to: data size in: data.
	crc := crc bitXor: 16rFFFFFFFF.

	ba := ByteArray new: 8.
	ba unsignedLongAt: 1 put: data size bigEndian: true. "network order"
	ba unsignedLongAt: 5 put: crc bigEndian: true. "network order"
	buffer replaceFrom: 1 to: (sz := ba size) with: ba startingAt: 1.
	buffer replaceFrom: sz+1 to: (sz := sz + facet size) with: facet startingAt: 1.
	(facet size + data size + ba size <= buffer size) ifTrue:[
		"fits buffer; send as a single chunk"
		SmallPackets := SmallPackets + 1.
		buffer replaceFrom: sz+1 to: (sz := sz + data size) with: data startingAt: 1.
		sendCypher ifNotNil:[sendCypher process: buffer from: 9 to: sz].
		self sendData: buffer count: sz.
		buffer from: 1 to: sz put: 0.
	] ifFalse:[
		"doesn't fit - send as two chunks"
		LargePackets := LargePackets + 1.
		sendCypher ifNotNil:[sendCypher process: buffer from: 9 to: sz].
		self sendData: buffer count: sz.
		buffer from: 1 to: sz put: 0.
		sendCypher ifNil:[
			self sendData: data count: data size.
		] ifNotNil:[
			"It is unfortunate but we need a copy for the sent data here
			since it may be shared with other queues."
			cryptData := data shallowCopy.
			sendCypher process: cryptData.
			self sendData: cryptData count: cryptData size.
		].
	].
	sendCount := sendCount + 1.
	"Evaluate completion block"
	datagram complete value.
]

{ #category : #recording }
TMessageRelay >> shouldRecord [
	isRecording := true
]

{ #category : #recording }
TMessageRelay >> shouldntRecord [
	isRecording := nil
]

{ #category : #initialize }
TMessageRelay >> shutDown [
	self stopReaderProcess.
	self stopWriterProcess.
]

{ #category : #accessing }
TMessageRelay >> socket [
	^socket
]

{ #category : #accessing }
TMessageRelay >> socket: aSocket [
	socket := aSocket
]

{ #category : #reader }
TMessageRelay >> startReaderProcess [
	self stopReaderProcess.
	reader := self fork:  #runReaderProcess at: Processor lowIOPriority.
]

{ #category : #initialize }
TMessageRelay >> startUp [
	self startReaderProcess.
	self startWriterProcess.
]

{ #category : #writer }
TMessageRelay >> startWriterProcess [
	self stopWriterProcess.
	writer := self fork: #runWriterProcess at: Processor lowIOPriority.
]

{ #category : #reader }
TMessageRelay >> stopReaderProcess [
	reader ifNotNil:[reader terminate].
	reader := nil.
]

{ #category : #writer }
TMessageRelay >> stopWriterProcess [

	writer ifNotNil:[writer terminate].
	writer := nil.
]

{ #category : #crc }
TMessageRelay >> updateCrc: oldCrc from: start to: stop in: aCollection [
	^ZipWriteStream updateCrc: oldCrc from: start to: stop in: aCollection.
]
