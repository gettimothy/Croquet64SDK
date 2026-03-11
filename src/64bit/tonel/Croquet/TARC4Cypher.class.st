"
I represent the RC4 stream cypher.
"
Class {
	#name : #TARC4Cypher,
	#superclass : #Object,
	#instVars : [
		'm',
		'x',
		'y'
	],
	#category : #'Croquet-Kernel-Support'
}

{ #category : #'instance creation' }
TARC4Cypher class >> key: aKey [
	^self new key: aKey
]

{ #category : #'instance creation' }
TARC4Cypher class >> key: aKey drop: numBytes [
	^(self new)
		key: aKey ;
		drop: numBytes ;
		yourself
]

{ #category : #tests }
TARC4Cypher class >> test [
	"ARC4 tests vectors from OpenSSL (crypto/rc4/rc4test.c)"
	"TRC4Cypher test"
	| keys inputs outputs buffer cypher |
	keys := #(
		(16r01 16r23 16r45 16r67 16r89 16rAB 16rCD 16rEF)
		(16r01 16r23 16r45 16r67 16r89 16rAB 16rCD 16rEF)
		(16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00)
		(16rEF 16r01 16r23 16r45)
		(16r01 16r23 16r45 16r67 16r89 16rAB 16rCD 16rEF)
		(16rEF 16r01 16r23 16r45)
	).
	inputs := #(
		(16r01 16r23 16r45 16r67 16r89 16rAB 16rCD 16rEF)
		(16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00)
		(16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00)
		(16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00 
		 16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00
		 16r00 16r00 16r00 16r00)
		(16r12 16r34 16r56 16r78 16r9A 16rBC 16rDE 16rF0
		 16r12 16r34 16r56 16r78 16r9A 16rBC 16rDE 16rF0
		 16r12 16r34 16r56 16r78 16r9A 16rBC 16rDE 16rF0
		 16r12 16r34 16r56 16r78)
		(16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00 16r00)
	).
	outputs := #(
		(16r75 16rB7 16r87 16r80 16r99 16rE0 16rC5 16r96)
		(16r74 16r94 16rC2 16rE7 16r10 16r4B 16r08 16r79)
		(16rDE 16r18 16r89 16r41 16rA3 16r37 16r5D 16r3A)
		(16rD6 16rA1 16r41 16rA7 16rEC 16r3C 16r38 16rDF
		 16rBD 16r61 16r5A 16r11 16r62 16rE1 16rC7 16rBA
		 16r36 16rB6 16r78 16r58)
		(16r66 16rA0 16r94 16r9F 16r8A 16rF7 16rD6 16r89
		 16r1F 16r7F 16r83 16r2B 16rA8 16r33 16rC0 16r0C
		 16r89 16r2E 16rBE 16r30 16r14 16r3C 16rE2 16r87
		 16r40 16r01 16r1E 16rCF)
		(16rD6 16rA1 16r41 16rA7 16rEC 16r3C 16r38 16rDF 16rBD 16r61)
	).
	1 to: keys size do:[:i|
		buffer := (inputs at: i) copy.
		cypher := self key: (keys at: i).
		cypher process: buffer.
		buffer = (outputs at: i) ifFalse:[self error: 'Encryption failure'].
		cypher := self key: (keys at: i).
		cypher process: buffer.
		buffer = (inputs at: i) ifFalse:[self error: 'Decryption failure'].
	].
]

{ #category : #cypher }
TARC4Cypher >> drop: numBytes [

	self next: numBytes
]

{ #category : #cypher }
TARC4Cypher >> initKey: key [
	| j k a keyLen |
	keyLen := key size.
	x := y := 0.
	m := ByteArray new: 256.
	0 to: 255 do:[:i| m at: i+1 put: i].
	j := k := 0.
	0 to: 255 do:[:i|
		a := m at: i+1.
		j := (j + a + (key at: k + 1)) bitAnd: 255.
		m at: i+1 put: (m at: j+1). m at: j+1 put: a.
		(k := k + 1) >= keyLen ifTrue:[k := 0].
	].

]

{ #category : #cypher }
TARC4Cypher >> key: key [
	| buffer |
	self initKey: key.
	"Always strip off the first 1024 bytes of the key stream since they are 
	non-uniformely distributed and can been used to attack the cypher."
	buffer := ByteArray new: 32.
	1 to: 32 do:[:i| self process: buffer from: 1 to: buffer size].
]

{ #category : #streaming }
TARC4Cypher >> next [
	"Answer the next byte from this random stream"
	^(self nextInto: (ByteArray new: 1)) at: 1
]

{ #category : #streaming }
TARC4Cypher >> next: nBytes [
	"Store the next n bytes from the random key stream in aCollection"
	^self next: nBytes into: (ByteArray new: nBytes) startingAt: 1
]

{ #category : #streaming }
TARC4Cypher >> next: nBytes into: aCollection [
	"Store the next n bytes from the random key stream in aCollection"
	^self next: nBytes into: aCollection startingAt: 1
]

{ #category : #streaming }
TARC4Cypher >> next: n into: aCollection startingAt: start [
	"Store the next n bytes from the random key stream in aCollection"
	^self process: aCollection from: start to: start + n - 1
]

{ #category : #streaming }
TARC4Cypher >> nextInto: aCollection [
	"Store the next n bytes from the random key stream in aCollection"
	^self next: aCollection size into: aCollection startingAt: 1
]

{ #category : #streaming }
TARC4Cypher >> nextInto: aCollection startingAt: start [
	"Store the next n bytes from the random key stream in aCollection"
	^self next: aCollection size - start + 1 into: aCollection startingAt: start
]

{ #category : #cypher }
TARC4Cypher >> primitiveARC4Process: buffer from: startIndex to: stopIndex m: mm x: xx y: yy [
	"Run the primitive. If successful, the return value is x@y"
	<primitive: 'primitiveARC4Transform' module: 'CroquetPlugin'>
	^nil "indicates failure"

]

{ #category : #cypher }
TARC4Cypher >> process: buffer [
	^self process: buffer from: 1 to: buffer size
]

{ #category : #cypher }
TARC4Cypher >> process: buffer from: startIndex to: stopIndex [
	"Process the given buffer"
	| a b mask xAtY |
	"Try the primitive first"
	xAtY := self primitiveARC4Process: buffer from: startIndex to: stopIndex m: m x: x y: y.
	xAtY ifNotNil:[
		x := xAtY x.
		y := xAtY y.
		^buffer
	].
	startIndex to: stopIndex do:[:i|
		x := (x + 1) bitAnd: 255.
		a := m at: x+1.
		y := (y + a) bitAnd: 255.
		b := m at: y+1.
		m at: x+1 put: b.
		m at: y+1 put: a.
		mask := m at: ((a + b) bitAnd: 255) + 1.
		buffer at: i put: ((buffer at: i) bitXor: mask).
	].
	^buffer
]

{ #category : #streaming }
TARC4Cypher >> seedVector: aByteArray [
	"Seed the random key vector with aByteArray"
	^self key: aByteArray
]
