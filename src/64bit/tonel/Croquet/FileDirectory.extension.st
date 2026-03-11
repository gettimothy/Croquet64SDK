Extension { #name : #FileDirectory }

{ #category : #'*Croquet-Misc' }
FileDirectory class >> addCroquetMimeTypes [
	#(
		(mpg	('video/mpeg' 'audio/mpeg'))
	) do:[:spec|
		StandardMIMEMappings at: spec first asString put: spec last.
	].
]

{ #category : #'*Croquet-Misc' }
FileDirectory class >> modificationTimeFor: fileName [

	| fileDir |
	fileDir := FileDirectory forFileName:  (FileDirectory pathFrom: {fileName}) .
	^(fileDir directoryEntryFor: fileName) modificationTime.
]

{ #category : #'*Croquet-Misc' }
FileDirectory class >> pathFrom: aCollection [
	"Take the given collection and make it into a full path"
	"
		FileDirectory pathFrom: #('foo' 'bar' 'baz').
		FileDirectory pathFrom: {FileDirectory default pathName. 'mumble'. 'frobler'}.
	"
	| skipSeparator |
	^String streamContents:[:s|
		"Macs are special"
		(self pathNameDelimiter = $:
			and: [(aCollection first beginsWith: FileDirectory default pathName) not]) ifTrue: [
				s nextPutAll: FileDirectory default pathName.
				s nextPut: self pathNameDelimiter].

		aCollection do:[:pathPart|
			s nextPutAll: pathPart.
			skipSeparator := pathPart size = 0 or:[pathPart last = self pathNameDelimiter].
		] separatedBy:[
			skipSeparator ifFalse:[s nextPut: self pathNameDelimiter].
		].
	].

]

{ #category : #'*Croquet-Misc' }
FileDirectory >> pathFromURI: aString [
	| localPath |
	aString class == Array ifTrue:["bullet-proofing"
		^FileDirectory pathFrom: {self pathName}, aString].
	localPath := aString.
	self slash = '/' ifFalse: [localPath := aString copyReplaceAll: '/' with: self slash].
	^ self fullNameFor: localPath
]

{ #category : #'*Croquet-Misc' }
FileDirectory class >> pathFromURI: aString [
	"
		FileDirectory pathFromURI: 'foo/bar/baz'.
		FileDirectory default pathFromURI: 'foo/bar/baz'.
	"
	^self default pathFromURI: aString
]
