"
I am a Croquet message with associated time value, message id, and sequence number.
"
Class {
	#name : #TMessageSend,
	#superclass : #MessageSend,
	#instVars : [
		'time',
		'msgId',
		'sid'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #utilities }
TMessageSend >> carrierProcess [
	"Answer the carrier process associated with this message"
	^nil
]

{ #category : #accessing }
TMessageSend >> id [
	^msgId
]

{ #category : #accessing }
TMessageSend >> id: aTObjectID [
	msgId := aTObjectID
]

{ #category : #utilities }
TMessageSend >> scriptStopped: carrierScript [
	"Notify the receiver that the carrierScript just stopped executing this message"
]

{ #category : #accessing }
TMessageSend >> sequenceNumber [
	^sid
]

{ #category : #accessing }
TMessageSend >> sequenceNumber: aNumber [
	sid := aNumber
]

{ #category : #accessing }
TMessageSend >> time [
	^time
]

{ #category : #accessing }
TMessageSend >> time: aTime [
	time := aTime
]
