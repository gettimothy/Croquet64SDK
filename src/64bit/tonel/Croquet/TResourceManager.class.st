"
Placeholder class for future expansion of the cache/management subsystems. Currently it is kinda weak and we need something more structured along the lines of the OGRE resourece managers
"
Class {
	#name : #TResourceManager,
	#superclass : #Object,
	#classInstVars : [
		'default'
	],
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'as yet unclassified' }
TResourceManager class >> defaultFormPath [
	
	^FileDirectory fullPathForURI: 'resources/textures/', 'default.bmp'
]
