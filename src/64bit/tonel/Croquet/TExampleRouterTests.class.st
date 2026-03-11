"
(c) 2006 Qwaq Inc. TExampleRouterTests buildSuite run.
"
Class {
	#name : #TExampleRouterTests,
	#superclass : #TMessageRouterTests,
	#category : #'Croquet-Router-Example'
}

{ #category : #setup }
TExampleRouterTests >> newController [
	^TExampleController new
]

{ #category : #setup }
TExampleRouterTests >> setUp [
	"Create the dispatcher"
	super setUp.
	router := TExampleRouter new.
	router logStream: log.
	dispatcher := TExampleDispatcher new.
	dispatcher defaultRouterClass: TExampleRouter.
	dispatcher autoCreate: false.
	dispatcher addRouter: router id: self sessionID.
	dispatcher listenOn: TExampleController defaultPort.
]

{ #category : #tests }
TExampleRouterTests >> testDispatcherAutoCreateFail [
	"Make sure the example dispatcher does not create new routers unless asked"
	dispatcher autoCreate: false.
	self deny: dispatcher autoCreate.
	self assert: dispatcher routers size = 1.
	controller := TExampleController new.
	controller 
		connectTo: NetNameResolver localHostAddress 
		port: dispatcher port
		sessionID: (TObjectID for: 'Dispatch Test').
	(Delay forMilliseconds: 200) wait.
	self assert: controller status == #invalid.
	self assert: dispatcher routers size = 1.
]

{ #category : #tests }
TExampleRouterTests >> testDispatcherAutoCreateSuccess [
	"Make sure the example dispatcher does create new routers when asked"
	dispatcher autoCreate: true.
	self assert: dispatcher autoCreate.
	self assert: dispatcher routers size = 1.
	controller := TExampleController new.
	controller 
		connectTo: NetNameResolver localHostAddress 
		port: dispatcher port
		sessionID: (TObjectID for: 'Dispatch Test').
	(Delay forMilliseconds: 200) wait.
	self assert: controller status == #connected.
	self assert: dispatcher routers size = 2.
]

{ #category : #tests }
TExampleRouterTests >> testMasterStage1 [
	"Create a controller; connect to new router"
	super testMasterStage1.
	self assert: dispatcher routers size = 1.
	self assert: router clients size = 1.
]
