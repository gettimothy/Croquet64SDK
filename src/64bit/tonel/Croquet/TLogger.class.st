"
TLogger logs important messages to a file named 'Croquet.log'.
"
Class {
	#name : #TLogger,
	#superclass : #Object,
	#classInstVars : [
		'mutex'
	],
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'class initialization' }
TLogger class >> initialize [
	"TLogger initialize"
	mutex := TMutex new.
]

{ #category : #logging }
TLogger class >> log: aString [
	"Log aString"
	| mtime |
	self withLogFileDo:[:file|
		mtime := DateAndTime now.
		file cr.
		mtime printYMDOn: file.
		file nextPut: $T.
		mtime printHMSOn: file.
		file
			nextPutAll: ' : 	'.
		file cr; nextPutAll: aString.
		file flush.
	].
]

{ #category : #logging }
TLogger class >> withLogFileDo: aBlock [
	| file filePath |
	filePath := FileDirectory pathFrom: {FileDirectory default pathName . 'log'. 'Croquet.log' }.
	mutex critical:[
		file := [FileStream fileNamed: filePath] 
			on: Error
			do:[:ex| ex return: nil].
		file
			ifNotNil:[
				[
					[
						file setToEnd.
						aBlock value: file
					]
						on: Error
						do:[:ex| ex return]
				] ensure:[file close]
			].
	].

]
