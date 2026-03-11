"
A simple cache manager looking in a particular directory for some cached resource.

Instance variables:
	mutex	<TMutex>	Mutex for concurrent access.
	location	<String>		Relative uri (using forward slashes) for the cache location.
"
Class {
	#name : #TFileCacheManager,
	#superclass : #TResourceManager,
	#instVars : [
		'mutex',
		'location'
	],
	#category : #'Croquet-Kernel-Support'
}

{ #category : #searching }
TFileCacheManager >> cache: data to: fileName [
	"Find the file with the given resource id"
	| file |
	mutex critical:[
		file := [self directory forceNewFileNamed: fileName] on: Error do:[:ex| ex return: nil].
		file ifNotNil:[
			[file binary.
			file nextPutAll: data] ensure:[file close].
		].
	].
	^data
]

{ #category : #accessing }
TFileCacheManager >> directory [
	| dir |
	dir := FileDirectory on: (FileDirectory default pathFromURI: location).
	dir assureExistence.
	^dir
]

{ #category : #searching }
TFileCacheManager >> find: fileName [
	"Find the file with the given resource id"
	| file data |
	mutex critical:[
		file := [self directory readOnlyFileNamed: fileName] on: Error do:[:ex| ex return: nil].
		file ifNotNil:[
			[file binary.
			data := file contents] ensure:[file close].
		].
	].
	^data
]

{ #category : #initialize }
TFileCacheManager >> initialize [
	super initialize.
	mutex := TMutex new.
	location := 'cache'
]

{ #category : #accessing }
TFileCacheManager >> location [
	^location
]

{ #category : #accessing }
TFileCacheManager >> location: aString [
	location := aString
]

{ #category : #searching }
TFileCacheManager >> readOnlyFileNamed: fileName [
	"Find the file with the given resource id"
	| file |
	mutex critical:[
		file := [self directory readOnlyFileNamed: fileName] on: Error do:[:ex| ex return: nil].
	].
	^file
]
