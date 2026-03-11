"
A base class for dealing with some unpleasantness of registries etc.

Instance variables:
	myProperties	<TObjectProperties>	The extra properties for this object.

"
Class {
	#name : #TObject,
	#superclass : #Object,
	#instVars : [
		'myProperties',
		'myCobaltObjectProperties'
	],
	#category : #'Croquet-Kernel-Objects'
}

{ #category : #accessing }
TObject >> extraProperties [
	"This will always create the properties if they do not exist"
	^myProperties ifNil:[myProperties := self newExtraProperties].
]

{ #category : #private }
TObject >> myEventMap [
	^myProperties ifNotNil:[myProperties eventMap]
]

{ #category : #private }
TObject >> myEventMap: aMap [
	self extraProperties eventMap: aMap.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectAssembled [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectAssembled.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectAssembled:anObjectProperty [
	

	|  |
	self objectProperties at: #objectAssembled put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectAttractionRepulsion [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectAttractionRepulsion.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectAttractionRepulsion:anObjectProperty [
	

	|  |
	self objectProperties at: #objectAttractionRepulsion put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectCollisions [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectCollisions.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectCollisions:oc [
	"comment stating purpose of message"

	|  |
	self objectProperties at: #objectCollisions put: oc..
]

{ #category : #'properties dictionary access' }
TObject >> myObjectComponents [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectComponents.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectComponents:anObjectProperty [
	

	|  |
	self objectProperties at: #objectComponents put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectCreator [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectCreator.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectCreator:anObjectProperty [
	

	|  |
	self objectProperties at: #objectCreator put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectElasticity [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectElasticity.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectElasticity:anObjectProperty [
	

	|  |
	self objectProperties at: #objectElasticity put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectInteractivityClass [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectInteractivityClass.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectInteractivityClass:anObjectProperty [
	

	|  |
	self objectProperties at: #objectInteractivityClass put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectKeyWords [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectKeyWords.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectKeyWords:anObjectProperty [
	

	|  |
	self objectProperties at: #objectKeyWords put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectLoopSound [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectLoopSound.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectLoopSound:anObjectProperty [
	

	|  |
	self objectProperties at: #objectLoopSound put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMakeGroupable [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectMakeGroupable.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMakeGroupable:anObjectProperty [
	"comment stating purpose of message"

	|  |
	self objectProperties at: #objectMakeGroupable put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMakeMovable [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectMakeMovable.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMakeMovable:anObjectProperty [
	"comment stating purpose of message"

	|  |
	self objectProperties at: #objectMakeMovable put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMass [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectMass.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMass:anObjectProperty [
	

	|  |
	self objectProperties at: #objectMass put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMotion [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectMotion.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectMotion:anObjectProperty [
	

	|  |
	self objectProperties at: #objectMotion put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectPermissions [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectPermissions.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectPermissions:anObjectProperty [
	

	|  |
	self objectProperties at: #objectPermissions put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectPhysics [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectPhysics.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectPhysics:anObjectProperty [
	

	|  |
	self objectProperties at: #objectPhysics put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSound [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectSound.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSound:anObjectProperty [
	

	|  |
	self objectProperties at: #objectSound put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSoundOnClick [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectSoundOnClick.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSoundOnClick:anObjectProperty [
	

	|  |
	self objectProperties at: #objectSoundOnClick put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSoundOnCollision [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectSoundOnCollision.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSoundOnCollision:anObjectProperty [
	

	|  |
	self objectProperties at: #objectSoundOnCollision put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSoundVolume [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectSoundVolume.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSoundVolume:anObjectProperty [
	

	|  |
	self objectProperties at: #objectSoundVolume put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSpeed [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectSpeed.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSpeed:anObjectProperty [
	

	|  |
	self objectProperties at: #objectSpeed put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSurfaceFriction [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectSurfaceFriction.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectSurfaceFriction:anObjectProperty [
	

	|  |
	self objectProperties at: #objectSurfaceFriction put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectTexture [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectTexture.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectTexture:anObjectProperty [
	"comment stating purpose of message"

	|  |
	self objectProperties at: #objectTexture put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectThingDescription [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectThingDescription.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectThingDescription:anObjectProperty [
	

	|  |
	self objectProperties at: #objectThingDescription put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectThingName [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectThingName.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectThingName:anObjectProperty [
	

	|  |
	self objectProperties at: #objectThingName put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectType [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectType.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectType:anObjectProperty [
	

	|  |
	self objectProperties at: #objectType put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectURL [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectURL.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectURL:anObjectProperty [
	

	|  |
	self objectProperties at: #objectURL put: anObjectProperty.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectWindFriction [
	"comment stating purpose of message"

	|  |
	^self objectProperties at: #objectWindFriction.
]

{ #category : #'properties dictionary access' }
TObject >> myObjectWindFriction:anObjectProperty [
	

	|  |
	self objectProperties at: #objectWindFriction put: anObjectProperty.
]

{ #category : #private }
TObject >> myScripts [
	^(myProperties ifNotNil:[myProperties scripts]) ifNil:[#()]
]

{ #category : #private }
TObject >> myScripts: scripts [
	self extraProperties scripts: scripts.
]

{ #category : #private }
TObject >> newCobaltObjectProperties [
	"Create new extra properties for this object"
	^CobaltObjectPropertiesDictionary new.
]

{ #category : #private }
TObject >> newExtraProperties [
	"Create new extra properties for this object"
	^TObjectProperties new.
]

{ #category : #accessing }
TObject >> objectProperties [
	"This will always create the properties if they do not exist"
	^myCobaltObjectProperties ifNil:[myCobaltObjectProperties := self newCobaltObjectProperties].
]
