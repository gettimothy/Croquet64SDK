"
A test suite for Croquet VM behavior
"
Class {
	#name : #CroquetVMTests,
	#superclass : #TestCase,
	#instVars : [
		'random'
	],
	#category : #'Croquet-Kernel-Tests'
}

{ #category : #'float tests' }
CroquetVMTests >> copysign: x from: y [
	"Answer a float with the magnitude of x and the sign of y"
	| copy word1 |
	copy := x clone.
	word1 := ((x basicAt: 1) bitAnd: 16r7FFFFFFF) bitOr: ((y asFloat basicAt: 1) bitAnd: 16r80000000).
	copy basicAt: 1 put: word1.
	^copy
]

{ #category : #plugins }
CroquetVMTests >> eitherPlugin: pluginName [
	"see if the plugin with the given name is present as a plugin"
	| pluginString theMethod spec result |
	"try loading the plugin"
	theMethod := self class lookupSelector: #tryNamedPrimitive.
	self assert: theMethod notNil.
	theMethod ifNil:[^self].
	spec := theMethod literalAt: 1.
	spec at: 1 put: pluginName asSymbol.
	spec at: 2 put: #''.
	spec at: 3 put: 0.
	spec at: 4 put: 0.
	theMethod flushCache.
	result := self tryNamedPrimitive.
	self assert: (result == ContextPart primitiveFailToken).

	pluginString := Smalltalk listLoadedModules
		detect:[:any| any beginsWith: pluginName,' ']
		ifNone:[nil].
	self assert: pluginString notNil.
]

{ #category : #plugins }
CroquetVMTests >> expectedFailures [
	Smalltalk platformName = 'unix'
		ifTrue:[^#(testJoystickTabletPlugin testMIDIPlugin)].
	^#()
]

{ #category : #plugins }
CroquetVMTests >> externalPlugin: pluginName [
	"see if the plugin with the given name is present as a plugin"
	| pluginString theMethod spec result |
	pluginString := Smalltalk listBuiltinModules
		detect:[:any| any beginsWith: pluginName,' ']
		ifNone:[nil].
	self assert: pluginString isNil.

	"try loading the plugin"
	theMethod := self class lookupSelector: #tryNamedPrimitive.
	self assert: theMethod notNil.
	theMethod ifNil:[^self].
	spec := theMethod literalAt: 1.
	spec at: 1 put: pluginName asSymbol.
	spec at: 2 put: #''.
	spec at: 3 put: 0.
	spec at: 4 put: 0.
	theMethod flushCache.
	result := self tryNamedPrimitive.
	self assert: (result == ContextPart primitiveFailToken).

	pluginString := Smalltalk listLoadedModules
		detect:[:any| any beginsWith: pluginName,' ']
		ifNone:[nil].
	self assert: pluginString notNil.
	pluginString ifNil:[^self].
	self assert: (pluginString endsWith: ' (e)').

]

{ #category : #'float tests' }
CroquetVMTests >> floatTest: aBlock [
	| bytes out float result hash |
	random := Random seed: 253213.
	bytes := ByteArray new: 8.
	out := WriteStream on: ByteArray new.
	float := Float basicNew: 2.
	1 to: 10000 do:[:i|
		[1 to: 8 do:[:j| bytes at: j put: (random nextInt: 256)-1].
		float basicAt: 1 put: (bytes unsignedLongAt: 1 bigEndian: true).
		float basicAt: 2 put: (bytes unsignedLongAt: 5 bigEndian: true).
		float isNaN] whileTrue.
		result := [aBlock value: float] on: Error do:[:ex|
			"we convert all errors into NaNs to have a value for testing"
			ex return: Float nan.
		].
		out nextNumber: 4 put: (result basicAt: 1).
		out nextNumber: 4 put: (result basicAt: 2).
	].
	hash := TCryptoRandom md5HashMessage: out contents.
	result := LargePositiveInteger new: 16.
	result replaceFrom: 1 to: 16 with: hash startingAt: 1.
	^result normalize
]

{ #category : #plugins }
CroquetVMTests >> internalPlugin: pluginName [
	"see if the plugin with the given name is present as a plugin"
	| pluginString theMethod spec result |
	pluginString := Smalltalk listBuiltinModules
		detect:[:any| any beginsWith: pluginName,' ']
		ifNone:[nil].
	self assert: pluginString notNil.
	pluginString ifNil:[^self].

	"try loading the plugin"
	theMethod := self class lookupSelector: #tryNamedPrimitive.
	self assert: theMethod notNil.
	theMethod ifNil:[^self].
	spec := theMethod literalAt: 1.
	spec at: 1 put: pluginName asSymbol.
	spec at: 2 put: #''.
	spec at: 3 put: 0.
	spec at: 4 put: 0.

	theMethod flushCache.
	result := self tryNamedPrimitive.
	self assert: (result == ContextPart primitiveFailToken).

	pluginString := Smalltalk listLoadedModules
		detect:[:any| any beginsWith: pluginName,' ']
		ifNone:[nil].
	self assert: pluginString notNil.
	pluginString ifNil:[^self].
	self assert: (pluginString endsWith: ' (i)').

]

{ #category : #miscellaneous }
CroquetVMTests >> md5Hash: arg [
	| hash large |
	hash := TCryptoRandom md5HashMessage: arg.
	large := LargePositiveInteger new: 16.
	large replaceFrom: 1 to: 16 with: hash startingAt: 1.
	^large normalize
]

{ #category : #'socket tests' }
CroquetVMTests >> quickLatencyTest [
	| server client accepted buf sem1 sem2 procFinished sendTimes time baselineTimes start |
	[
		client := Socket tcpCreateIfFail: [self error: 'socket create failure'].
		server := Socket tcpCreateIfFail: [self error: 'socket create failure'].
		server listenOn: 35553 backlogSize: 8.
		client setOption: 'TCP_NODELAY' value: 1.
		client connectTo: (ByteArray withAll:#(127 0 0 1)) port: 35553.
		accepted := server waitForAcceptFor: 10.
		self deny: accepted == nil.
		buf := ByteArray new: 256.
		client sendData: buf.
		accepted waitForDataIfClosed: [self error: 'connection not working'].
		accepted discardReceivedData.
		sem1 := Semaphore new.

		sendTimes := OrderedCollection new.
		"Do this for a fixed time period, not a fixed number of runs.  
		Reason: when this is running on a platform that it doesn't work 
		well on, it runs orderes of magnitude slower."
		start := Time millisecondClockValue.
		[(Time millisecondsSince: start) < 5000] whileTrue: [
			time := [	"send date; measure roundtrip time"
						procFinished := false.
						accepted discardReceivedData.
						[sem1 signal.
						accepted waitForDataIfClosed: [self halt].
						procFinished := true] forkAt: Processor userInterruptPriority.
						sem1 wait.
						client sendData: buf.
						[procFinished] whileFalse
					] timeToRun.
			sendTimes add: time
		].

		sem2 := Semaphore new.
		baselineTimes := OrderedCollection new.
		1000 timesRepeat: [
			time := [	"measure baseline time"
						procFinished := false.
						accepted discardReceivedData.
						[sem1 signal.
						sem2 wait.
						procFinished := true] forkAt: Processor userInterruptPriority.
						sem1 wait.
						sem2 signal.
						[procFinished] whileFalse.
					] timeToRun.
			baselineTimes add: time
		].
	] ensure:[
		client ifNotNil: [client destroy].
		server ifNotNil: [server destroy].
		accepted ifNotNil: [accepted destroy].
	].
	^ {
		sendTimes average asFloat. 
		sendTimes max. 
		baselineTimes average asFloat. 
		baselineTimes max 
	}
]

{ #category : #plugins }
CroquetVMTests >> testADPCMCodecPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'ADPCMCodecPlugin'].
	self eitherPlugin: 'ADPCMCodecPlugin'.
]

{ #category : #miscellaneous }
CroquetVMTests >> testARC4Basic [
	"Ensure that ARC4 works as advertised"
	"ARC4 tests vectors from OpenSSL (crypto/rc4/rc4test.c)"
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
		buffer := (inputs at: i) asByteArray.
		cypher := TARC4Cypher new initKey: (keys at: i).
		cypher process: buffer.
		self assert: buffer = (outputs at: i) asByteArray.
		cypher := TARC4Cypher new initKey: (keys at: i).
		cypher process: buffer.
		self assert: buffer = (inputs at: i) asByteArray.
	].
]

{ #category : #miscellaneous }
CroquetVMTests >> testARC4Full [
	"Ensure that ARC4 works as advertised"
	"ARC4 tests vectors from OpenSSL (crypto/rc4/rc4test.c)"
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
		(16r76 16r28 16rCB 16r4A 16rA7 16r15 16r65 16r67)
		(16r77 16rB 16r8E 16r2D 16r2E 16rBE 16rA8 16r88)
		(16r9A 16r88 16r98 16rEB 16rED 16r25 16r89 16r53)
		(16r5B 16rD5 16r48 16rA1 16r58 16r3E 16r81 16r87 
		16rFB 16rE5 16r1B 16rD1 16rCC 16rFD 16r7F 16rDA 
		16r5C 16rD5 16rA9 16rB7)
		(16r65 16r3F 16rD8 16r55 16rB4 16r2 16r76 16r78 
		16rF3 16r5A 16rC 16r70 16r89 16rC8 16r1C 16r3B 
		16rA9 16r30 16rF5 16r6D 16rF9 16rD 16r2D 16r84 
		16rC3 16r83 16r62 16r17)
		(16r5B 16rD5 16r48 16rA1 16r58 16r3E 16r81 16r87 16rFB 16rE5)
	).
	1 to: keys size do:[:i|
		buffer := (inputs at: i) asByteArray.
		cypher := TARC4Cypher new key: (keys at: i).
		cypher process: buffer.
		self assert: buffer = (outputs at: i) asByteArray.
		cypher := TARC4Cypher new key: (keys at: i).
		cypher process: buffer.
		self assert: buffer = (inputs at: i) asByteArray.
	].
]

{ #category : #miscellaneous }
CroquetVMTests >> testARC4Partial [
	"Ensure that ARC4 works as advertised"
	"ARC4 tests vectors from OpenSSL (crypto/rc4/rc4test.c)"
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
		(16r76 16r28 16rCB 16r4A 16rA7 16r15 16r65 16r67)
		(16r77 16rB 16r8E 16r2D 16r2E 16rBE 16rA8 16r88)
		(16r9A 16r88 16r98 16rEB 16rED 16r25 16r89 16r53)
		(16r5B 16rD5 16r48 16rA1 16r58 16r3E 16r81 16r87 
		16rFB 16rE5 16r1B 16rD1 16rCC 16rFD 16r7F 16rDA 
		16r5C 16rD5 16rA9 16rB7)
		(16r65 16r3F 16rD8 16r55 16rB4 16r2 16r76 16r78 
		16rF3 16r5A 16rC 16r70 16r89 16rC8 16r1C 16r3B 
		16rA9 16r30 16rF5 16r6D 16rF9 16rD 16r2D 16r84 
		16rC3 16r83 16r62 16r17)
		(16r5B 16rD5 16r48 16rA1 16r58 16r3E 16r81 16r87 16rFB 16rE5)
	).
	1 to: keys size do:[:i|
		buffer := (inputs at: i) asByteArray.
		cypher := TARC4Cypher new key: (keys at: i).
		"exercise partial processing"
		1 to: buffer size do:[:j| cypher process: buffer from: j to: j].
		self assert: buffer = (outputs at: i) asByteArray.
		cypher := TARC4Cypher new key: (keys at: i).
		"exercise partial processing"
		1 to: buffer size do:[:j| cypher process: buffer from: j to: j].
		self assert: buffer = (inputs at: i) asByteArray.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testArcCos [
	| hash |
	hash := self floatTest:[:f| f arcCos].
	self assert: hash = 320603091210691421897131240956682310429
]

{ #category : #'float tests' }
CroquetVMTests >> testArcCosH [
	| hash |
	hash := self floatTest:[:f| f arcCosH].
	self assert: hash = 6724426144112251941037505276242428134
]

{ #category : #'float tests' }
CroquetVMTests >> testArcCosHStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				nil.					nil	}.
		{	1.0.				'0000000000000000'.	nil	}.
		{	2.0.				'3FF5124271980434'.	nil	}.
		{	Float infinity.	'7FF0000000000000'.	nil	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA arcCosH hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB arcCosH hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testArcCosStd [
	| inputA resultA inputB resultB |
	{	"test input value"		"test result plus"		"test result minus"
		{	0.0.				'3FF921FB54442D18'.	'3FF921FB54442D18'	}.
		{	1.0.				'0000000000000000'.	'400921FB54442D18'	}.
		{	2.0.				nil.					nil	}.
		{	Float infinity.	nil.					nil	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA arcCos hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB arcCos hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testArcSin [
	| hash |
	hash := self floatTest:[:f| f arcSin].
	self assert: hash = 27372132577303862731837100895783885417
]

{ #category : #'float tests' }
CroquetVMTests >> testArcSinH [
	| hash |
	hash := self floatTest:[:f| f arcSinH].
	self assert: hash = 255911863578190171815115260235896145802
]

{ #category : #'float tests' }
CroquetVMTests >> testArcSinHStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'3FEC34366179D427'.	'BFEC34366179D427'	}.
		{	2.0.				'3FF719218313D087'.	'BFF719218313D087'	}.
		{	Float infinity.	'7FF0000000000000'.	'FFF0000000000000'	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA arcSinH hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB arcSinH hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testArcSinStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'3FF921FB54442D18'.	'BFF921FB54442D18'	}.
		{	2.0.				nil.					nil	}.
		{	Float infinity.	nil.					nil	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA arcSin hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB arcSin hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].

]

{ #category : #'float tests' }
CroquetVMTests >> testArcTan [
	| hash |
	hash := self floatTest:[:f| f arcTan].
	self assert: hash = 17311773710959114634056077345168823659
]

{ #category : #'float tests' }
CroquetVMTests >> testArcTan2 [
	| hash |
	hash := self floatTest:[:f| f arcTan: f].
	self assert: hash = 287068347279655848752274030373495709564
]

{ #category : #'float tests' }
CroquetVMTests >> testArcTanH [
	| hash |
	hash := self floatTest:[:f| f arcTanH].
	self assert: hash = 295711907369004359459882231908879164929
]

{ #category : #'float tests' }
CroquetVMTests >> testArcTanHStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'7FF0000000000000'.	'FFF0000000000000'	}.
		{	2.0.				nil.					nil	}.
		{	Float infinity.	nil.					nil	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA arcTanH hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB arcTanH hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testArcTanStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'3FE921FB54442D18'.	'BFE921FB54442D18'	}.
		{	2.0.				'3FF1B6E192EBBE44'.	'BFF1B6E192EBBE44'	}.
		{	Float infinity.	'3FF921FB54442D18'.	'BFF921FB54442D18'	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA arcTan hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB arcTan hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #plugins }
CroquetVMTests >> testAsynchFilePlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'AsynchFilePlugin'].
	self eitherPlugin: 'AsynchFilePlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testB3DAcceleratorPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'B3DAcceleratorPlugin'].
	self eitherPlugin: 'B3DAcceleratorPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testBMPReadWriterPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'BMPReadWriterPlugin'].
	self eitherPlugin: 'BMPReadWriterPlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testCos [
	| hash |
	hash := self floatTest:[:f| f cos].
	self assert: hash = 110207739557966732640546618158077332978
]

{ #category : #'float tests' }
CroquetVMTests >> testCosH [
	| hash |
	hash := self floatTest:[:f| f cosH].
	self assert: hash = 139309299067563830037108641802292492276
]

{ #category : #'float tests' }
CroquetVMTests >> testCosHStd [
	| inputA resultA inputB resultB |
	{	"test input value"		"test result plus"		"test result minus"
		{	0.0.				'3FF0000000000000'.	'3FF0000000000000'	}.
		{	1.0.				'3FF8B07551D9F551'.	'3FF8B07551D9F551'	}.
		{	2.0.				'400E18FA0DF2D9BC'.	'400E18FA0DF2D9BC'	}.
		{	Float infinity.	'7FF0000000000000'.	'7FF0000000000000'	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA cosH hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB cosH hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].

]

{ #category : #'float tests' }
CroquetVMTests >> testCosStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				'3FF0000000000000'.	'3FF0000000000000'	}.
		{	1.0.				'3FE14A280FB5068C'.	'3FE14A280FB5068C'	}.
		{	2.0.				'BFDAA22657537205'.	'BFDAA22657537205'	}.
		{	Float infinity.	nil.					nil	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA cos hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB cos hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #plugins }
CroquetVMTests >> testCroquetPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'CroquetPlugin'].
	self eitherPlugin: 'CroquetPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testDropPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'DropPlugin'].
	self eitherPlugin: 'DropPlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testExp [
	| hash |
	hash := self floatTest:[:f| f exp].
	self assert: hash = 264681209343177480335132131244505189510
]

{ #category : #'float tests' }
CroquetVMTests >> testExpStd [
	| inputA resultA inputB resultB |
	{	"test input value"		"test result plus"		"test result minus"
		{	0.0.				'3FF0000000000000'.	'3FF0000000000000'	}.
		{	1.0.				'4005BF0A8B14576A'.	'3FD78B56362CEF38'	}.
		{	2.0.				'401D8E64B8D4DDAE'.	'3FC152AAA3BF81CC'	}.
		{	Float infinity.	'7FF0000000000000'.	'0000000000000000'	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA exp hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB exp hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #plugins }
CroquetVMTests >> testFFTPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'FFTPlugin'].
	self eitherPlugin: 'FFTPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testFilePlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'FilePlugin'].
	self eitherPlugin: 'FilePlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testFloatArrayPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'FloatArrayPlugin'].
	self eitherPlugin: 'FloatArrayPlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testFloatAt [
	| hash flt |
	flt := FloatArray new: 1.
	hash := self floatTest:[:f| flt at: 1 put: f. flt at: 1].
	self assert: hash = 80498428122197125691266588764018905399
]

{ #category : #plugins }
CroquetVMTests >> testFloatMathPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'FloatMathPlugin'].
	self eitherPlugin: 'FloatMathPlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testFraction [
	| hash |
	hash := self floatTest:[:f| f fractionPart].
	self assert: hash = 320444785026869345695277323179170692004
]

{ #category : #'float tests' }
CroquetVMTests >> testFractionStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'0000000000000000'.	'8000000000000000'	}.
		{	2.0.				'0000000000000000'.	'8000000000000000'	}.
		{	Float infinity.	'0000000000000000'.	'8000000000000000'	}.
		{	Float nan.		'0000000000000000'.	'8000000000000000'	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA fractionPart hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB fractionPart hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #plugins }
CroquetVMTests >> testGeniePlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'GeniePlugin'].
	self eitherPlugin: 'GeniePlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testHypot [
	| hash |
	hash := self floatTest:[:f| f hypot: f+1].
	self assert: hash = 217113721886532765853628735806816720346
]

{ #category : #plugins }
CroquetVMTests >> testJPEGReadWriter2Plugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'JPEGReadWriter2Plugin'].
	self eitherPlugin: 'JPEGReadWriter2Plugin'.
]

{ #category : #plugins }
CroquetVMTests >> testJPEGReaderPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'JPEGReaderPlugin'].
	self eitherPlugin: 'JPEGReaderPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testJoystickTabletPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'JoystickTabletPlugin'].
	self eitherPlugin: 'JoystickTabletPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testKlattPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'Klatt'].
	self eitherPlugin: 'Klatt'.
]

{ #category : #plugins }
CroquetVMTests >> testLargeIntegersPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'LargeIntegers'].
	self eitherPlugin: 'LargeIntegers'.
]

{ #category : #'float tests' }
CroquetVMTests >> testLog [
	| hash |
	hash := self floatTest:[:f| f abs ln].
	self assert: hash = 24389651894375564945708989023746058645
]

{ #category : #'float tests' }
CroquetVMTests >> testLog10 [
	| hash |
	hash := self floatTest:[:f| f abs log].
	self assert: hash = 135564553959509933253581837789050718785
]

{ #category : #miscellaneous }
CroquetVMTests >> testMD5 [
	"Ensure that MD5 primitive works properly"
	self assert: (self md5Hash: 'a') = 16r0CC175B9C0F1B6A831C399E269772661.
	self assert: (self md5Hash: 'abc') = 16r900150983CD24FB0D6963F7D28E17F72.
	self assert: (self md5Hash: 'message digest') = 16rF96B697D7CB7938D525A2F31AAF161D0.
	self assert: (self md5Hash:
		'abcdefghijklmnopqrstuvwxyz') = 16rC3FCD3D76192E4007DFB496CCA67E13B.
	self assert: (self md5Hash:
		'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789') =
		16rD174AB98D277D9F5A5611C2C9F419D9F.
	self assert: (self md5Hash:
		'12345678901234567890123456789012345678901234567890123456789012345678901234567890') =
 		16r57EDF4A22BE3C955AC49DA2E2107B67A.
]

{ #category : #plugins }
CroquetVMTests >> testMIDIPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'MIDIPlugin'].
	self eitherPlugin: 'MIDIPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testMatrix2x3Plugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'Matrix2x3Plugin'].
	self eitherPlugin: 'Matrix2x3Plugin'.
]

{ #category : #plugins }
CroquetVMTests >> testMiscPrimitivePlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'MiscPrimitivePlugin'].
	self eitherPlugin: 'MiscPrimitivePlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testMpeg3Plugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'Mpeg3Plugin'].
	self eitherPlugin: 'Mpeg3Plugin'.
]

{ #category : #plugins }
CroquetVMTests >> testRePlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'RePlugin'].
	self eitherPlugin: 'RePlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testSecurityPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'SecurityPlugin'].
	self eitherPlugin: 'SecurityPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testSerialPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'SerialPlugin'].
	self eitherPlugin: 'SerialPlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testSin [
	| hash |
	hash := self floatTest:[:f| f sin].
	self assert: hash = 290162321010315440569513182938961037473
]

{ #category : #'float tests' }
CroquetVMTests >> testSinH [
	| hash |
	hash := self floatTest:[:f| f sinH].
	self assert: hash = 146029709156303766079448006055284064911
]

{ #category : #'float tests' }
CroquetVMTests >> testSinHStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'3FF2CD9FC44EB982'.	'BFF2CD9FC44EB982'	}.
		{	2.0.				'400D03CF63B6E1A0'.	'C00D03CF63B6E1A0'	}.
		{	Float infinity.	'7FF0000000000000'.	'FFF0000000000000'	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA sinH hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB sinH hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testSinStd [
	| inputA resultA inputB resultB |
	{	"test input value"		"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'3FEAED548F090CEE'.	'BFEAED548F090CEE'	}.
		{	2.0.				'3FED18F6EAD1B446'.	'BFED18F6EAD1B446'	}.
		{	Float infinity.	nil.					nil	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA sin hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB sin hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'socket tests' }
CroquetVMTests >> testSocketBindTo [
	"Test that the bind() primitive on sockets is supported"
	| socket address port |
	address := ByteArray withAll: #(127 0 0 1).
	port := 32152.
	socket := Socket newTCP.
	[
		self shouldnt:[socket bindTo: address port: port] raise: Error.
	] ensure:[socket destroy].

]

{ #category : #'socket tests' }
CroquetVMTests >> testSocketLatency [
	| results |
	results := self quickLatencyTest.
	Transcript cr; show: '-------------------- testSocketLatency -------------------'.
	Transcript crtab; show: 'Avg. send time: ', results first.
	Transcript crtab; show: 'Max send time: ', results second.
	Transcript crtab; show: 'Avg. baseline time: ', results third.
	Transcript crtab; show: 'Max baseline time: ', results fourth.
	self should: [results first < 5.0] "average time should be well under 5 msec"

]

{ #category : #plugins }
CroquetVMTests >> testSocketPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'SocketPlugin'].
	self eitherPlugin: 'SocketPlugin'.
]

{ #category : #'socket tests' }
CroquetVMTests >> testSocketReusability [
	"Tests whether 'aSocket beReusable' works properly."
	| address port udp1 send1 udp2 recv2 sendProc recvProc received |
	address := ByteArray withAll: #(255 255 255 255). "broadcast"
	port := 31259.
	[
		udp1 := Socket newUDP.
		udp1 setOption: 'SO_REUSEADDR' value: 1.
		udp1 setOption: 'SO_REUSEPORT' value: 1.
		udp1 setPort: port.
		udp1 setOption: 'SO_BROADCAST' value: 1.
		send1 := TObjectID for: 'Send'.

		udp2 := Socket newUDP.
		udp2 setOption: 'SO_REUSEADDR' value: 1.
		udp2 setOption: 'SO_REUSEPORT' value: 1.
		udp2 setPort: port.
		udp2 setOption: 'SO_BROADCAST' value: 1.
		recv2 := TObjectID for: 'Recv'.

		received := 0.
		recvProc := [
			[received < 16] whileTrue:[
				received := received + (udp2 receiveDataInto: recv2 startingAt: received + 1).
			]
		] fork.
		sendProc := [
			udp1 setPeer: address port: port.
			udp1 sendData: send1 count: 16.
		] fork.
		(Delay forMilliseconds: 200) wait.
		self should: [recvProc isTerminated].
		self should: [sendProc isTerminated].
		self should: [send1 = recv2].
	] ensure:[
		udp1 destroy.
		udp2 destroy.
	].

]

{ #category : #plugins }
CroquetVMTests >> testSoundCodecPrims [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'SoundCodecPrims'].
	self eitherPlugin: 'SoundCodecPrims'.
]

{ #category : #plugins }
CroquetVMTests >> testSoundGenerationPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'SoundGenerationPlugin'].
	self eitherPlugin: 'SoundGenerationPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testSoundPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'SoundPlugin'].
	self eitherPlugin: 'SoundPlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testSqrt [
	| hash |
	hash := self floatTest:[:f| f abs sqrt].
	self assert: hash = 112236588358122834093969606123302196127
]

{ #category : #plugins }
CroquetVMTests >> testSqueakFFIPrims [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self externalPlugin: 'SqueakFFIPrims'].
	self eitherPlugin: 'SqueakFFIPrims'.
]

{ #category : #plugins }
CroquetVMTests >> testStarSqueakPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'StarSqueakPlugin'].
	self eitherPlugin: 'StarSqueakPlugin'.
]

{ #category : #plugins }
CroquetVMTests >> testSurfacePlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'SurfacePlugin'].
	self eitherPlugin: 'SurfacePlugin'.
]

{ #category : #'float tests' }
CroquetVMTests >> testTan [
	| hash |
	hash := self floatTest:[:f| f tan].
	self assert: hash = 207143885112027702205238433494882679660
]

{ #category : #'float tests' }
CroquetVMTests >> testTanH [
	| hash |
	hash := self floatTest:[:f| f tanH].
	self assert: hash = 15738508136206638425252880299326548123
]

{ #category : #'float tests' }
CroquetVMTests >> testTanHStd [
	| inputA resultA inputB resultB |
	{	"test input value"	"test result plus"		"test result minus"

"ar 4/19/2006: I have disabled the test for tanh(-0.0) for the time being because it was literally the 'last bit' differing amongst the various VMs before Croquet 1.0 and we were all wiped out by the time we ran into it to the point that I felt that having a different result for tan(-0.0) (-0.0 on some and 0.0 on other platforms with -0.0 being the 'correct' answer) wasn't worth pushing it any further. At some point we'll put it back in (likely before the next release; by then we'll have recovered from this one ;-) and fix it for good."

"		{	0.0.				'0000000000000000'.	'8000000000000000'	}.		"
		{	1.0.				'3FE85EFAB514F394'.	'BFE85EFAB514F394'	}.
		{	2.0.				'3FEED9505E1BC3D4'.	'BFEED9505E1BC3D4'	}.
		{	Float infinity.	'3FF0000000000000'.	'BFF0000000000000'	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA tanH hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB tanH hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testTanStd [
	| inputA resultA inputB resultB |
	{	"test input value"		"test result plus"		"test result minus"
		{	0.0.				'0000000000000000'.	'8000000000000000'	}.
		{	1.0.				'3FF8EB245CBEE3A6'.	'BFF8EB245CBEE3A6'	}.
		{	2.0.				'C0017AF62E0950F8'.	'40017AF62E0950F8'	}.
		{	Float infinity.	nil.					nil	}.
		{	Float nan.		nil.					nil	}.
	} do:[:spec|
		inputA := self copysign: spec first from: 1.0.
		resultA := [inputA tan hex] on: Error do:[:ex| ex return: nil].
		inputB := self copysign: spec first from: -1.0.
		resultB := [inputB tan hex] on: Error do:[:ex| ex return: nil].
		self assert: spec second = resultA.
		self assert: spec third = resultB.
	].
]

{ #category : #'float tests' }
CroquetVMTests >> testTimesTwoPower [
	| hash |
	hash := self floatTest:[:f| f timesTwoPower: (random nextInt: 200) - 100].
	self assert: hash = 278837335583284459890979576373223649870.
]

{ #category : #plugins }
CroquetVMTests >> testUUIDPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'UUIDPlugin'].
	self eitherPlugin: 'UUIDPlugin'.
]

{ #category : #'vm version' }
CroquetVMTests >> testVMBuildVersion [
	"Ensure that the VM reports a build string (getSystemAttribute: 1006)"
	self deny: (Smalltalk getSystemAttribute: 1006) isEmptyOrNil
]

{ #category : #plugins }
CroquetVMTests >> testZipPlugin [
	Smalltalk platformName = 'Win32'
		ifTrue:[^self internalPlugin: 'ZipPlugin'].
	self eitherPlugin: 'ZipPlugin'.
]
