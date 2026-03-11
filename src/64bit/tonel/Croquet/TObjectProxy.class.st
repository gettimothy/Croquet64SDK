"
I am a serializable name for an object reference.
"
Class {
	#name : #TObjectProxy,
	#superclass : #ByteArray,
	#type : #bytes,
	#category : #'Croquet-Kernel-Support'
}

{ #category : #accessing }
TObjectProxy >> comeFullyUpOnReload: refStream [
    | oid |
    refStream class == TMessageEncoder ifTrue:[
        oid := TObjectID new: 16.
        oid replaceFrom: 1 to: 16 with: self startingAt: 1.
        ^refStream island lookup: oid ifAbsent:[refStream island errorNoSuchObject: oid].
    ].
]

{ #category : #accessing }
TObjectProxy >> species [
	^ByteArray
]
