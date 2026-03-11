Class {
	#name : #TObjectIslandProxy,
	#superclass : #TObjectProxy,
	#type : #bytes,
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'as yet unclassified' }
TObjectIslandProxy >> comeFullyUpOnReload: refStream [
	"Reconstitute me"
self halt.
	refStream class == TMessageEncoder
		ifTrue:[
			^refStream island
				lookup: self
				ifAbsent:[refStream island errorNoSuchObject: self].
		]	.
]
