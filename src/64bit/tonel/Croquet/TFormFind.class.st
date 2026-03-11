"
TFormFind is used to find an image file either locally in cache, or remotely in server, or from another user via the router. It is only used by the TFormManager and is created inside of TFormManager>>#resolve:distance:

sha - sha name used for caching files locally.
url - web based access of object
routerAddress, routerID - used to find the router to ask other users for file.
distance - distance from the camera, used to prioritize search.
bMipmap - is the result mipmapped?
bShrinkFit - is the result shrinkfitted?
extension - any extensions, such as color key?
"
Class {
	#name : #TFormFind,
	#superclass : #Object,
	#instVars : [
		'sha',
		'url',
		'distance',
		'routerAddress',
		'routerID',
		'bMipmap',
		'bShrinkFit',
		'extension',
		'controllerID'
	],
	#category : #'Croquet-Objects'
}

{ #category : #accessing }
TFormFind >> bMipmap [

	^ bMipmap.
]

{ #category : #accessing }
TFormFind >> bShrinkFit [

	^ bShrinkFit.
]

{ #category : #accessing }
TFormFind >> controllerID [
	^controllerID
]

{ #category : #accessing }
TFormFind >> controllerID: cid [
	controllerID := cid
]

{ #category : #accessing }
TFormFind >> distance [

	^distance.
]

{ #category : #accessing }
TFormFind >> distance: d [

	distance := d.
]

{ #category : #accessing }
TFormFind >> extension [

	^ extension.
]

{ #category : #initialize }
TFormFind >> initialize:thumb distance: dist [

	sha := thumb sha.
	url := thumb url.
	bMipmap := thumb bMipmap.
	bShrinkFit := thumb bShrinkFit.
	extension := thumb extension.
	distance := dist.
	" routerAddress := ? "
	" routerID := ? "
	

]

{ #category : #accessing }
TFormFind >> routerAddress [

	^routerAddress.
]

{ #category : #accessing }
TFormFind >> routerAddress: ra [

	routerAddress := ra.
]

{ #category : #accessing }
TFormFind >> routerID [

	^routerID.
]

{ #category : #accessing }
TFormFind >> routerID: rid [

	routerID := rid.
]

{ #category : #accessing }
TFormFind >> sha [

	^sha.
]

{ #category : #accessing }
TFormFind >> sha: s [

	sha := s.
]

{ #category : #accessing }
TFormFind >> url [

	^url.
]

{ #category : #accessing }
TFormFind >> url: u [

	url := u.
]
