"
A simple Morph used to manage a minimal version of Croquet.
"
Class {
	#name : #CroquetMaster,
	#superclass : #CroquetParticipant,
	#instVars : [
		'contactBroadcaster'
	],
	#category : #'Croquet-Harness'
}

{ #category : #'parts bin' }
CroquetMaster class >> descriptionForPartsBin [
	^ self partName:	'Croquet(Master)'
		categories:		#('Croquet')
		documentation:	'Croquet Master Browser - this creates a new Croquet world'
		sampleImageForm: self defaultForm.

]

{ #category : #'as yet unclassified' }
CroquetMaster >> delete [
	super delete.
	contactBroadcaster ifNotNil:[
		contactBroadcaster stopBroadcaster
		].
]

{ #category : #initialization }
CroquetMaster >> setup [

	harness := CroquetHarness new.
	contactBroadcaster := TBroadcasterStandalone reset default.
	harness setupMaster.
	harness addOverlay: self.
]
