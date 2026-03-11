"
TPostCard is used to find a Croquet router. The method it uses is:

Looks up the routerAddress. If this is a valid address, it will initiate a connection. If it is nil, it will look for the router matching the routerName/routerID on the LAN.

Once the router has been discovered, the Island is synced.

These instance variables MUST be left as references. Every element in them must exist inside of an Island that may be replicated. There can be no controllers or FarRefs placed into this object. The standin must be constructed by the containing Island.

routerAddress
routerID - the routerID is a unique ID associated with a single Island with which it should share the same ID and name.
routerName - the routerName is a user created name that can describe the Island/Router group and help the user find the router again.
viewpointName - the name of an entry point into the island. This will typically be a TFrame of some sort.
viewpointIndex - this is a name constructed of (routerID,viewpointName) and is used to index into a dictionary of viewpoints when rendering. It is a unique name that can be replicated.
standin
"
Class {
	#name : #TPostcard,
	#superclass : #Object,
	#instVars : [
		'routerAddress',
		'routerID',
		'routerName',
		'viewpointName',
		'viewpointID',
		'standin'
	],
	#category : #'Croquet-Contacts'
}

{ #category : #'as yet unclassified' }
TPostcard class >> howToPassAsArgument [
	^#passByClone:
]

{ #category : #testing }
TPostcard >> isFrame [

	^ false.
]

{ #category : #testing }
TPostcard >> isPortal [

	^ false.
]

{ #category : #testing }
TPostcard >> isPostcard [

	^ true.
]

{ #category : #testing }
TPostcard >> isTexture [
	^ false
]

{ #category : #copying }
TPostcard >> postCopy [
	routerAddress := routerAddress copy.
	routerID := routerID copy.
	routerName := routerName copy.
	viewpointName := viewpointName copy.
	viewpointID := viewpointID copy.
	standin := standin copy.
]

{ #category : #printing }
TPostcard >> printOn: aStream [

	super printOn: aStream.
	routerAddress ifNotNil:[ aStream print: routerAddress; nextPutAll: ' : '.].
	aStream
		print: routerID;
		nextPutAll: ':';
		print: routerName;
		nextPutAll: '-';
		print: viewpointName.

]

{ #category : #resolve }
TPostcard >> resolveViewpoint: ogl [

	^(ogl harness findViewpointByPostcard: self) ifNil:[ standin ].
]

{ #category : #accessing }
TPostcard >> routerAddress [

	^ routerAddress.
]

{ #category : #initialize }
TPostcard >> routerAddress: address id: id name: name viewpointID: vpid [

	routerAddress:= address.
	viewpointName := nil.
	viewpointID := vpid.
	routerName := name.
	routerID := id.
			

]

{ #category : #initialize }
TPostcard >> routerAddress: address id: id name: name viewpointName: vpn [

	routerAddress:= address.
	viewpointName := vpn.
	viewpointID := nil.
	routerName := name.
	routerID := id.
			

]

{ #category : #accessing }
TPostcard >> routerID [

	^ routerID.
]

{ #category : #accessing }
TPostcard >> routerName [

	^ routerName.
]

{ #category : #'as yet unclassified' }
TPostcard >> standin: stndin [

	standin := stndin.
]

{ #category : #accessing }
TPostcard >> viewpointID [

	^ viewpointID.
]

{ #category : #accessing }
TPostcard >> viewpointName [

	^ viewpointName.
]
