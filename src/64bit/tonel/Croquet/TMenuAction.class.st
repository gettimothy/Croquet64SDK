"
(c) 2006 Qwaq Inc. TMenuAction is a message taking an extra argument (the event firing the action) for evaluation.
"
Class {
	#name : #TMenuAction,
	#superclass : #MessageSend,
	#category : #'Croquet-Menus'
}

{ #category : #evaluating }
TMenuAction >> fireWithEvent: anEvent [
	"Fire this message with the given event"
	| nArgs args |
	nArgs := selector numArgs.
	args := self arguments ifNil:[#()].
	nArgs = arguments size ifTrue:[
		^receiver perform: selector withArguments: args].
	nArgs = (arguments size + 1) ifTrue:[
		^receiver perform: selector withArguments: (args copyWith: anEvent)].
	"For now, raise an error. We can always extend it later."
	^self error: 'Invalid number of arguments'
]
