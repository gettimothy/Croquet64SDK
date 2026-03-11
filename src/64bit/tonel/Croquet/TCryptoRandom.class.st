"
I am a cryptographically strong random number generator. My implementation is based on code found at http://www.cs.berkeley.edu/~daw/rnd/linux-rand.
"
Class {
	#name : #TCryptoRandom,
	#superclass : #Object,
	#instVars : [
		'pool',
		'entropy',
		'rotate',
		'poolIndex',
		'lastTick',
		'lastDelta'
	],
	#classVars : [
		'Default',
		'PoolBits',
		'PoolMask',
		'PoolWords',
		'TAP1',
		'TAP2',
		'TAP3',
		'TAP4',
		'TAP5',
		'TwistTable'
	],
	#category : #'Croquet-Kernel-Support'
}

{ #category : #arc4 }
TCryptoRandom class >> arc4: input key: key [
	| output |
	output := input shallowCopy.
	(TARC4Cypher key: key) process: output.
	^output
]

{ #category : #arc4 }
TCryptoRandom class >> arc4Test [
	"ARC4 tests vectors from OpenSSL (crypto/rc4/rc4test.c)"
	"self arc4Test"
	| keys inputs outputs result |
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
		result := self arc4: (inputs at: i) key: (keys at: i).
		result = (outputs at: i) ifFalse:[self error: 'Encryption failure'].
		result := self arc4: result key: (keys at: i).
		result = (inputs at: i) ifFalse:[self error: 'Decryption failure'].
	].
]

{ #category : #accessing }
TCryptoRandom class >> default [
	^Default ifNil:[Default := self new].
]

{ #category : #accessing }
TCryptoRandom class >> default: aRandom [
	Default := aRandom.
]

{ #category : #entropy }
TCryptoRandom class >> gatherEntropy: aByteArray [
	"Fill buffer's worth of data with entropy. Return true if a high-quality source of entropy has been used, false if we had to fall back to a low-quality source."
	<primitive: 'primitiveGatherEntropy' module: 'CroquetPlugin'>
	self default nextInto: aByteArray.
	^false
]

{ #category : #'secure hash' }
TCryptoRandom class >> hashMessage: aStringOrByteArray [
	"This is an entry vector which we can use to dispatch to various hash algorithms"
	^self md5HashMessage: aStringOrByteArray
]

{ #category : #'secure hash' }
TCryptoRandom class >> hashStream: aStream [
	"This is an entry vector which we can use to dispatch to various hash algorithms"
	^self md5HashStream: aStream
]

{ #category : #'class initialization' }
TCryptoRandom class >> initialize [
	"TCryptoRandom initialize"
	PoolWords := 128.    "Power of 2 - note that this is 32-bit words"
	PoolMask := PoolWords-1.
	PoolBits := PoolWords * 32.

	"The pool is stirred with a primitive polynomial of degree 128
	over GF(2), namely x^128 + x^99 + x^59 + x^31 + x^9 + x^7 + 1."
	TAP1 := 99.     "The polynomial taps"
	TAP2 := 59.
	TAP3 := 31.
	TAP4 := 9.
	TAP5 := 7.

	TwistTable := #(
		16r00000000	16r3B6E20C8	16r76DC4190	16r4DB26158
		16rEDB88320	16rD6D6A3E8	16r9B64C2B0	16rA00AE278
	).

	Default := self new.

]

{ #category : #md5 }
TCryptoRandom class >> md5HashMessage: aStringOrByteArray [
	"TCryptoRandom md5HashMessage: 'foo'"
	^ self md5HashStream: (ReadStream on: aStringOrByteArray asByteArray)

]

{ #category : #md5 }
TCryptoRandom class >> md5HashStream: aStream [
	"TCryptoRandom md5HashStream: (ReadStream on: 'foo')"
	| start buffer bytes sz n words hash |
	hash := WordArray with: 16r67452301 with: 16rEFCDAB89 with: 16r98BADCFE with: 16r10325476.
	words := WordArray new: 16.
	buffer := ByteArray new: 64.
	start := aStream position.
	[aStream atEnd] whileFalse: [
		bytes := aStream nextInto: buffer.
		(bytes size < 64 or:[aStream atEnd]) ifTrue:[
			sz := bytes size.
			buffer replaceFrom: 1 to: sz with: bytes startingAt: 1.
			buffer from: sz+1 to: buffer size put: 0.
			sz < 56 ifTrue:[
				buffer at: sz + 1 put: 128. "trailing bit"
			] ifFalse:[
				"not enough room for the length, so just pad this one, then..."
				sz < 64 ifTrue:[buffer at: sz + 1 put: 128].
				1 to: 16 do:[:i| words at: i put: (buffer unsignedLongAt: i*4-3 bigEndian: false)].
				self md5Transform: words hash: hash.
				"process one additional block of padding ending with the length"
				buffer atAllPut: 0.
				sz = 64 ifTrue: [buffer at: 1 put: 128].
			].
			"Fill in the final 8 bytes with the 64-bit length in bits."
			n := (aStream position - start) * 8.
			7 to: 0 by: -1 do:[:i| buffer at: (buffer size - i) put: ((n bitShift: 7-i*-8) bitAnd: 255)].
		].
		1 to: 16 do:[:i| words at: i put: (buffer unsignedLongAt: i*4-3 bigEndian: false)].
		self md5Transform: words hash: hash.
	].
	bytes := TObjectID nilObjectID.
	bytes unsignedLongAt: 1 put: (hash at: 4) bigEndian: true.
	bytes unsignedLongAt: 5 put: (hash at: 3) bigEndian: true.
	bytes unsignedLongAt: 9 put: (hash at: 2) bigEndian: true.
	bytes unsignedLongAt: 13 put: (hash at: 1) bigEndian: true.
	^bytes
]

{ #category : #md5 }
TCryptoRandom class >> md5Test [
	"TCryptoRandom md5Test"
	(self md5HashMessage: 'a') asInteger = 16r0CC175B9C0F1B6A831C399E269772661
		ifFalse: [ self error: 'failed'].
	(self md5HashMessage: 'abc') asInteger = 16r900150983CD24FB0D6963F7D28E17F72
		ifFalse: [ self error: 'failed'].
	(self md5HashMessage: 'message digest') asInteger = 16rF96B697D7CB7938D525A2F31AAF161D0
		ifFalse: [ self error: 'failed'].
	(self md5HashMessage:
		'abcdefghijklmnopqrstuvwxyz') asInteger = 16rC3FCD3D76192E4007DFB496CCA67E13B
		ifFalse: [ self error: 'failed'].
	(self md5HashMessage:
	'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789') asInteger =
		16rD174AB98D277D9F5A5611C2C9F419D9F
		ifFalse: [ self error: 'failed'].
	(self md5HashMessage:
	'12345678901234567890123456789012345678901234567890123456789012345678901234567890') asInteger = 		16r57EDF4A22BE3C955AC49DA2E2107B67A
		ifFalse: [ self error: 'failed'].

]

{ #category : #md5 }
TCryptoRandom class >> md5Transform: in hash: hash [
	"This adds the incoming words to the existing hash"
	| a b c d |
	<primitive: 'primitiveMD5Transform' module: 'CroquetPlugin'>
	a := hash at: 1.
	b := hash at: 2.
	c := hash at: 3.
	d := hash at: 4.

	a := self step1: a x: b y: c z: d data: (in at:  1) add: 16rD76AA478 shift: 7.
	d := self step1: d x: a y: b z: c data: (in at:  2) add: 16rE8C7B756 shift: 12.
	c := self step1: c x: d y: a z: b data: (in at:  3) add: 16r242070DB shift: 17.
	b := self step1: b x: c y: d z: a data: (in at:  4) add: 16rC1BDCEEE shift: 22.
	a := self step1: a x: b y: c z: d data: (in at:  5) add: 16rF57C0FAF shift:  7.
	d := self step1: d x: a y: b z: c data: (in at:  6) add: 16r4787C62A shift: 12.
	c := self step1: c x: d y: a z: b data: (in at:  7) add: 16rA8304613 shift: 17.
	b := self step1: b x: c y: d z: a data: (in at:  8) add: 16rFD469501 shift: 22.
	a := self step1: a x: b y: c z: d data: (in at:  9) add: 16r698098D8 shift:  7.
	d := self step1: d x: a y: b z: c data: (in at: 10) add: 16r8B44F7AF shift: 12.
	c := self step1: c x: d y: a z: b data: (in at: 11) add: 16rFFFF5BB1 shift: 17.
	b := self step1: b x: c y: d z: a data: (in at: 12) add: 16r895CD7BE shift: 22.
	a := self step1: a x: b y: c z: d data: (in at: 13) add: 16r6B901122 shift:  7.
	d := self step1: d x: a y: b z: c data: (in at: 14) add: 16rFD987193 shift: 12.
	c := self step1: c x: d y: a z: b data: (in at: 15) add: 16rA679438E shift: 17.
	b := self step1: b x: c y: d z: a data: (in at: 16) add: 16r49B40821 shift: 22.

	a := self step2: a x: b y: c z: d data: (in at:  2) add: 16rF61E2562 shift:  5.
	d := self step2: d x: a y: b z: c data: (in at:  7) add: 16rC040B340 shift:  9.
	c := self step2: c x: d y: a z: b data: (in at: 12) add: 16r265E5A51 shift: 14.
	b := self step2: b x: c y: d z: a data: (in at:  1) add: 16rE9B6C7AA shift: 20.
	a := self step2: a x: b y: c z: d data: (in at:  6) add: 16rD62F105D shift:  5.
	d := self step2: d x: a y: b z: c data: (in at: 11) add: 16r02441453 shift:  9.
	c := self step2: c x: d y: a z: b data: (in at: 16) add: 16rD8A1E681 shift: 14.
	b := self step2: b x: c y: d z: a data: (in at:  5) add: 16rE7D3FBC8 shift: 20.
	a := self step2: a x: b y: c z: d data: (in at: 10) add: 16r21E1CDE6 shift:  5.
	d := self step2: d x: a y: b z: c data: (in at: 15) add: 16rC33707D6 shift:  9.
	c := self step2: c x: d y: a z: b data: (in at:  4) add: 16rF4D50D87 shift: 14.
	b := self step2: b x: c y: d z: a data: (in at:  9) add: 16r455A14ED shift: 20.
	a := self step2: a x: b y: c z: d data: (in at: 14) add: 16rA9E3E905 shift:  5.
	d := self step2: d x: a y: b z: c data: (in at:  3) add: 16rFCEFA3F8 shift:  9.
	c := self step2: c x: d y: a z: b data: (in at:  8) add: 16r676F02D9 shift: 14.
	b := self step2: b x: c y: d z: a data: (in at: 13) add: 16r8D2A4C8A shift: 20.

	a := self step3: a x: b y: c z: d data: (in at:  6) add: 16rFFFA3942 shift:  4.
	d := self step3: d x: a y: b z: c data: (in at:  9) add: 16r8771F681 shift: 11.
	c := self step3: c x: d y: a z: b data: (in at: 12) add: 16r6D9D6122 shift: 16.
	b := self step3: b x: c y: d z: a data: (in at: 15) add: 16rFDE5380C shift: 23.
	a := self step3: a x: b y: c z: d data: (in at:  2) add: 16rA4BEEA44 shift:  4.
	d := self step3: d x: a y: b z: c data: (in at:  5) add: 16r4BDECFA9 shift: 11.
	c := self step3: c x: d y: a z: b data: (in at:  8) add: 16rF6BB4B60 shift: 16.
	b := self step3: b x: c y: d z: a data: (in at: 11) add: 16rBEBFBC70 shift: 23.
	a := self step3: a x: b y: c z: d data: (in at: 14) add: 16r289B7EC6 shift:  4.
	d := self step3: d x: a y: b z: c data: (in at:  1) add: 16rEAA127FA shift: 11.
	c := self step3: c x: d y: a z: b data: (in at:  4) add: 16rD4EF3085 shift: 16.
	b := self step3: b x: c y: d z: a data: (in at:  7) add: 16r04881D05 shift: 23.
	a := self step3: a x: b y: c z: d data: (in at: 10) add: 16rD9D4D039 shift:  4.
	d := self step3: d x: a y: b z: c data: (in at: 13) add: 16rE6DB99E5 shift: 11.
	c := self step3: c x: d y: a z: b data: (in at: 16) add: 16r1FA27CF8 shift: 16.
	b := self step3: b x: c y: d z: a data: (in at:  3) add: 16rC4AC5665 shift: 23.

	a := self step4: a x: b y: c z: d data: (in at:  1) add: 16rF4292244 shift:  6.
	d := self step4: d x: a y: b z: c data: (in at:  8) add: 16r432AFF97 shift: 10.
	c := self step4: c x: d y: a z: b data: (in at: 15) add: 16rAB9423A7 shift: 15.
	b := self step4: b x: c y: d z: a data: (in at:  6) add: 16rFC93A039 shift: 21.
	a := self step4: a x: b y: c z: d data: (in at: 13) add: 16r655B59C3 shift:  6.
	d := self step4: d x: a y: b z: c data: (in at:  4) add: 16r8F0CCC92 shift: 10.
	c := self step4: c x: d y: a z: b data: (in at: 11) add: 16rFFEFF47D shift: 15.
	b := self step4: b x: c y: d z: a data: (in at:  2) add: 16r85845DD1 shift: 21.
	a := self step4: a x: b y: c z: d data: (in at:  9) add: 16r6FA87E4F shift:  6.
	d := self step4: d x: a y: b z: c data: (in at: 16) add: 16rFE2CE6E0 shift: 10.
	c := self step4: c x: d y: a z: b data: (in at:  7) add: 16rA3014314 shift: 15.
	b := self step4: b x: c y: d z: a data: (in at: 14) add: 16r4E0811A1 shift: 21.
	a := self step4: a x: b y: c z: d data: (in at:  5) add: 16rF7537E82 shift:  6.
	d := self step4: d x: a y: b z: c data: (in at: 12) add: 16rBD3AF235 shift: 10.
	c := self step4: c x: d y: a z: b data: (in at:  3) add: 16r2AD7D2BB shift: 15.
	b := self step4: b x: c y: d z: a data: (in at: 10) add: 16rEB86D391 shift: 21.

	a := (a + (hash at: 1)) bitAnd: 16rFFFFFFFF. hash at: 1 put: a.
	b := (b + (hash at: 2)) bitAnd: 16rFFFFFFFF. hash at: 2 put: b.
	c := (c + (hash at: 3)) bitAnd: 16rFFFFFFFF. hash at: 3 put: c.
	d := (d + (hash at: 4)) bitAnd: 16rFFFFFFFF. hash at: 4 put: d.

	^hash
]

{ #category : #md5 }
TCryptoRandom class >> rotate: value by: amount [
	"Rotate value left by amount"
	| lowMask highMask |
	lowMask := (1 bitShift: 32-amount) - 1.
	highMask := 16rFFFFFFFF - lowMask.
	^((value bitAnd: lowMask) bitShift: amount) + 
		((value bitAnd: highMask) bitShift: amount-32)
]

{ #category : #md5 }
TCryptoRandom class >> step1: w x: x y: y z: z data: data add: add shift: s [
	"First step in MD5 transformation"
	| f result |
	f := z bitXor: (x bitAnd: (y bitXor: z)).
	result := w + f + data + add.
	result := self rotate: result by: s.
	^result + x bitAnd: 16rFFFFFFFF
]

{ #category : #md5 }
TCryptoRandom class >> step2: w x: x y: y z: z data: data add: add shift: s [
	"First step in MD5 transformation"
	| f result |
	f := y bitXor: (z bitAnd: (x bitXor: y)).
	result := w + f + data + add.
	result := self rotate: result by: s.
	^result + x bitAnd: 16rFFFFFFFF
]

{ #category : #md5 }
TCryptoRandom class >> step3: w x: x y: y z: z data: data add: add shift: s [
	"First step in MD5 transformation"
	| f result |
	f := (x bitXor: y) bitXor: z.
	result := w + f + data + add.
	result := self rotate: result by: s.
	^result + x bitAnd: 16rFFFFFFFF
]

{ #category : #md5 }
TCryptoRandom class >> step4: w x: x y: y z: z data: data add: add shift: s [
	"First step in MD5 transformation"
	| f result |
	f := y bitXor: (x bitOr: (z  bitXor: 16rFFFFFFFF)).
	result := w + f + data + add.
	result := self rotate: result by: s.
	^result + x bitAnd: 16rFFFFFFFF
]

{ #category : #accessing }
TCryptoRandom >> addEntropyWord: value [
	"This method adds a word to the entropy pool."
	| w mask |
	w := self rotate: value by: rotate.
	poolIndex := poolIndex - 1.
	poolIndex > 0 ifTrue:[
		rotate := (rotate + 7) bitAnd: 31.
	] ifFalse:[
		"At the beginning of the pool, add an extra 7 bits
		rotation, so that successive passes spread the
		input bits across the pool evenly."
		rotate := (rotate + 14) bitAnd: 31.
		poolIndex := PoolWords.
	].
	"XOR in the various taps"
	mask := PoolMask.
	w := w bitXor: (pool at: (poolIndex + TAP1 bitAnd: mask) + 1).
	w := w bitXor: (pool at: (poolIndex + TAP2 bitAnd: mask) + 1).
	w := w bitXor: (pool at: (poolIndex + TAP3 bitAnd: mask) + 1).
	w := w bitXor: (pool at: (poolIndex + TAP4 bitAnd: mask) + 1).
	w := w bitXor: (pool at: (poolIndex + TAP5 bitAnd: mask) + 1).
	w := w bitXor: (pool at: poolIndex).
	pool at: poolIndex put: ((w bitShift: -3) bitXor: (TwistTable at: (w bitAnd: 7) + 1)).

]

{ #category : #accessing }
TCryptoRandom >> addTimerRandomness: value [
	"Add entropy to the pool by using timing delays"
	^self addTimerRandomness: value ticks: Processor activeIsland millisecondClockValue.
]

{ #category : #accessing }
TCryptoRandom >> addTimerRandomness: value ticks: nextTick [
	"Add entropy to the pool by using timing delays"
	| delta delta2 bits |

	self addEntropyWord: nextTick.
	self addEntropyWord: value.

	"Calculate the number of bits randomness we probably added"

	delta := nextTick - lastTick.	lastTick := nextTick.
	delta2 := delta - lastDelta.	lastDelta := delta.

	delta < 0 ifTrue:[delta := 0 - delta].
	delta2 < 0 ifTrue:[delta2 := 0 - delta2].
	delta > delta2 ifTrue:[delta := delta2].

	bits := (delta bitShift: -1) highBit min: 12.
	entropy := entropy + bits.
	entropy > PoolBits ifTrue:[entropy := PoolBits].
]

{ #category : #initialize }
TCryptoRandom >> initialize [
	super initialize.
	pool := WordArray new: PoolWords.
	poolIndex := 1.
	rotate := 0.
	entropy := 0.
	lastTick := 0.
	lastDelta := 0.
	self addTimerRandomness: Processor activeIsland totalSeconds.

]

{ #category : #accessing }
TCryptoRandom >> next [
	"Answer the next byte from this random stream"
	^(self nextInto: (ByteArray new: 1)) at: 1
]

{ #category : #accessing }
TCryptoRandom >> next: nBytes [
	^self next: nBytes into: (ByteArray new: nBytes) startingAt: 1
]

{ #category : #accessing }
TCryptoRandom >> next: nBytes into: aCollection [
	^self next: nBytes into: aCollection startingAt: 1
]

{ #category : #accessing }
TCryptoRandom >> next: nBytes into: aCollection startingAt: startIndex [
	"This is the heart of the matter. Fetch nBytes of random input."
	| hash words buf n sz index |
	buf := ByteArray new: 16.
	n := nBytes.
	index := startIndex.
	[n > 0] whileTrue:[
		"Start the md5 hash tail"
		hash := WordArray with: 16r67452301 with: 16rEFCDAB89 with: 16r98BADCFE with: 16r10325476.
		words := WordArray new: 16.
		1 to: PoolWords by: 16 do:[:i|
			words replaceFrom: 1 to: 16 with: pool startingAt: i.
			TCryptoRandom md5Transform: words hash: hash.
		].
		"Modify pool so next hash will produce different results"
		self addEntropyWord: (hash at: 1).
		self addEntropyWord: (hash at: 2).
		self addEntropyWord: (hash at: 3).
		self addEntropyWord: (hash at: 4).
		"Run the MD5 Transform one more time, since we want
		to add at least minimal obscuring of the inputs to addEntropyWord:"
		TCryptoRandom md5Transform: pool hash: hash.
		buf unsignedLongAt: 1 put: (hash at: 1) bigEndian: false.
		buf unsignedLongAt: 5 put: (hash at: 2) bigEndian: false.
		buf unsignedLongAt: 9 put: (hash at: 3) bigEndian: false.
		buf unsignedLongAt: 13 put: (hash at: 4) bigEndian: false.
		sz := n min: 16. n := n - sz.
		aCollection replaceFrom: index to: index + sz-1 with: buf startingAt: 1.
		index := index + sz.
	].
	^aCollection
]

{ #category : #accessing }
TCryptoRandom >> nextInto: aCollection [
	^self next: aCollection size into: aCollection startingAt: 1
]

{ #category : #accessing }
TCryptoRandom >> nextInto: aCollection startingAt: start [
	^self next: aCollection size - start + 1 into: aCollection startingAt: start
]

{ #category : #private }
TCryptoRandom >> rotate: value by: amount [
	"Rotate value left by amount"
	| lowMask highMask |
	lowMask := (1 bitShift: 32-amount) - 1.
	highMask := 16rFFFFFFFF - lowMask.
	^((value bitAnd: lowMask) bitShift: amount) + 
		((value bitAnd: highMask) bitShift: amount-32)
]
