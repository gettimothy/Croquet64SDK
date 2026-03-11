Class {
	#name : #T3DSParseNode,
	#superclass : #Link,
	#instVars : [
		'name',
		'value'
	],
	#category : #'Croquet-Import'
}

{ #category : #'as yet unclassified' }
T3DSParseNode class >> name: nme value: val [
	"Create a LinkList node with name value pairs"

	| node |
	node := self new.
	node name: nme.
	node value: val.
	^node.
]

{ #category : #'as yet unclassified' }
T3DSParseNode >> asLink [

	^ self
]

{ #category : #'as yet unclassified' }
T3DSParseNode >> name [
	"Return the name"

	|  |
	^name.
]

{ #category : #'as yet unclassified' }
T3DSParseNode >> name: nme [
	"Set the name"

	|  |
	name := nme.
]

{ #category : #'as yet unclassified' }
T3DSParseNode >> value [
	"Return the value"

	|  |
	^value.
]

{ #category : #'as yet unclassified' }
T3DSParseNode >> value: val [
	"Set the value"

	|  |
	value := val.
]
