"
The contact for a Croquet island.
"
Class {
	#name : #TContact,
	#superclass : #Object,
	#instVars : [
		'address',
		'port',
		'name',
		'id',
		'time',
		'buffer',
		'viewpoint',
		'viewpointName',
		'controller'
	],
	#category : #'Croquet-Contacts'
}

{ #category : #accessing }
TContact >> address [

	^address.
]

{ #category : #accessing }
TContact >> address: hostAddress [

	address := hostAddress.
	self flushBuffer.
]

{ #category : #accessing }
TContact >> address: hostAddress buffer: aByteArray count: count [

	address := hostAddress.
	buffer := aByteArray copy.
	port := buffer unsignedShortAt: 5 bigEndian: true.
	id := TObjectID readHexFrom: (buffer copyFrom: 7 to: 38) asString.
	name := (buffer copyFrom: 39 to: count) asString.
	controller := nil.
]

{ #category : #accessing }
TContact >> address: hostAddress port: hostPort id: uid name: aString [

	address := hostAddress.
	port := hostPort.
	id := uid.
	name:= aString.
	time := Time now.
	self flushBuffer.
]

{ #category : #accessing }
TContact >> buffer [
	^buffer ifNil:[buffer := self createNewBuffer]
]

{ #category : #accessing }
TContact >> controller [

	^ controller.
]

{ #category : #accessing }
TContact >> createNewBuffer [
	| buf |
	buf :=('CRQT','  ',id hex, name)asByteArray.
	buf unsignedShortAt: 5 put: port bigEndian: true.
	^buf
]

{ #category : #accessing }
TContact >> flushBuffer [
	buffer := nil.
]

{ #category : #accessing }
TContact >> fromData: data [

	address := ByteArray readHexFrom: (data at: 'address').
	port := data at: 'port'.
	id := TObjectID readHexFrom: (data at: 'id').
	name := data at: 'name'.
	controller := nil.
	self flushBuffer.
]

{ #category : #accessing }
TContact >> id [

	^ id.
]

{ #category : #accessing }
TContact >> id: uid [

	id := uid.
	self flushBuffer.
]

{ #category : #accessing }
TContact >> name [

	^ name.
]

{ #category : #accessing }
TContact >> name: aString [

	name := aString.
	self flushBuffer.
]

{ #category : #accessing }
TContact >> port [

	^ port.
]

{ #category : #accessing }
TContact >> port: hostPort [

	port := hostPort.
	self flushBuffer.
]

{ #category : #accessing }
TContact >> postcard [

	^TPostcard new address: address port: port id: id name: name viewpointName: viewpointName.
]

{ #category : #accessing }
TContact >> printOn: aStream [
	self address do:[:x| aStream print: x] separatedBy:[aStream nextPut: $.].
	aStream nextPut: $:.
	aStream print: self port.
	aStream print:' '.
	aStream print: self id.
	aStream nextPut: $:.
	aStream print: self name.


]

{ #category : #action }
TContact >> setupContact [
	| p  |
	controller ifNotNil:[ ^ self ].
	controller := TSimpleController new.
	controller connectTo: address port: port sessionID: id.

	p := controller login: 'foo' password: 'bar'.
	p wait.
	p := controller join. 	"request messages"
	p wait.
	p := controller sync. 	"request replicated state"
	p wait.
	controller install: p result.	"install replicated state"

	controller heartbeat: 20. "set heartbeat rate"

]

{ #category : #action }
TContact >> setupContact: vpn [
	| p  |
	controller ifNotNil:[ ^ self ].
	viewpointName := vpn.
	controller := TSimpleController new.
	controller connectTo: address port: port sessionID: id.

	p := controller login: 'foo' password: 'bar'.
	p wait.
	p := controller join. 	"request messages"
	p wait.
	p := controller sync. 	"request replicated state"
	p wait.
	controller install: p result.	"install replicated state"
	controller heartbeat: 20. "set heartbeat rate"
	p := controller island future at: viewpointName.
	p whenResolved:[:vp| viewpoint := vp].

]

{ #category : #accessing }
TContact >> viewpoint [

	^ viewpoint.
]

{ #category : #accessing }
TContact >> viewpoint: vp [

	viewpoint := vp.
]
