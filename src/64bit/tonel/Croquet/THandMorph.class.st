Class {
	#name : #THandMorph,
	#superclass : #HandMorph,
	#category : #'Croquet-Embed-Morphic'
}

{ #category : #'as yet unclassified' }
THandMorph >> mouseTrailFrom: currentBuf [ 
	"Current event, a mouse event buffer, is about to be processed.  If there are other similar mouse events queued up, then drop them from the queue, and report the positions inbetween."

	^Array with: (currentBuf third @ currentBuf fourth)
]

{ #category : #'as yet unclassified' }
THandMorph >> processEventBuffer: evtBuf [
	| evt type |
	evt := nil.	"for unknown event types"
	type := evtBuf first.
	type = EventTypeMouse ifTrue: [
		evt := self generateMouseEvent: evtBuf.
	].
	type = EventTypeKeyboard 
		ifTrue: [evt := self generateKeyboardEvent: evtBuf].
	type = EventTypeDragDropFiles 
		ifTrue: [evt := self generateDropFilesEvent: evtBuf].
	"All other events are ignored"
	(type ~= EventTypeDragDropFiles and: [evt isNil]) ifTrue: [^self].
	evt ifNotNil:[self handleEvent: evt].
]

{ #category : #'as yet unclassified' }
THandMorph >> processEvents [

	" This is a noop"
]

{ #category : #'as yet unclassified' }
THandMorph >> restoreSavedPatchOn: aCanvas [

]

{ #category : #'as yet unclassified' }
THandMorph >> savePatchFrom: aCanvas [
	super restoreSavedPatchOn: aCanvas.
	^super savePatchFrom: aCanvas.
]

{ #category : #'as yet unclassified' }
THandMorph >> showHardwareCursor: aBool [
	"Ignored"
]
