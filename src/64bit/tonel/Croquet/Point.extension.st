Extension { #name : #Point }

{ #category : #'*Croquet-Misc' }
Point >> area [
	^x*y
]

{ #category : #'*Croquet-Misc' }
Point >> asLargerPowerOfTwo [
	^x asLargerPowerOfTwo @ y asLargerPowerOfTwo
]

{ #category : #'*Croquet-Misc' }
Point >> asSmallerPowerOfTwo [
	^x asSmallerPowerOfTwo @ y asSmallerPowerOfTwo
]

{ #category : #'*Croquet-Misc' }
Point >> maxDimension [
	"Answer the larger of the two dimensions."

	^x max: y.
]

{ #category : #'*Croquet-Misc' }
Point >> minDimension [
	"Answer the larger of the two dimensions."

	^x min: y.
]
