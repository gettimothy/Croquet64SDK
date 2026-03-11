Extension { #name : #BlockClosure }

{ #category : #'*Croquet-Kernel' }
BlockClosure >> croquetForkAt: priority [ 
	"Create and schedule a Process running the code in the receiver at the given priority. Answer the newly created process."

	^ self croquetNewProcess
		priority: priority;
		resume
]

{ #category : #'*Croquet-Kernel' }
BlockClosure >> croquetNewProcess [
	"Answer a Process running the code in the receiver. The process is not 
	scheduled."
	<primitive: 19> "Simulation guard"
	
^Process
		forContext: 
			[self value.
			Processor terminateActive] asContext
		priority: Processor activePriority
]
