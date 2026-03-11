"
I represent the RC4 stream cypher with the first n bytes dropped to avoid a weak key attack.
SCAN database name: RC4-drop(n). 
"
Class {
	#name : #TARC4DropNCypher,
	#superclass : #TARC4Cypher,
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'as yet unclassified' }
TARC4DropNCypher class >> conservativeKey: aKey [
	"3072 is named the conservative drop size in the SCAN entry for RC4-drop(n)"

	^self key: aKey drop: 3072
]

{ #category : #'as yet unclassified' }
TARC4DropNCypher class >> key: aKey [
	"768 is the default drop size in the SCAN entry for RC4-drop(n)"

	^self key: aKey drop: 768
]
