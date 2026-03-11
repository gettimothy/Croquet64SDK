"
TSimpleRouterTests buildSuite run.
"
Class {
	#name : #TSimpleRouterTests,
	#superclass : #TMessageRouterTests,
	#category : #'Croquet-Router-Simple'
}

{ #category : #setup }
TSimpleRouterTests >> newController [
	^TSimpleController new
]

{ #category : #setup }
TSimpleRouterTests >> setUp [
	"Create the dispatcher"
	super setUp.
	router := TSimpleRouter new.
	router logStream: log.
	router addUserName: self adminLogin password: self adminPassword.
	router addUserName: self memberLogin password: self memberPassword.
	router addUserName: self guestLogin password: self guestPassword.

	dispatcher := TExampleDispatcher new.
	dispatcher autoCreate: false.
	dispatcher defaultRouterClass: TSimpleRouter.
	dispatcher addRouter: router id: self sessionID.
	dispatcher listenOn: TSimpleController defaultPort.
]

{ #category : #tests }
TSimpleRouterTests >> testMasterStage1 [
	"Create a controller; connect to new router"
	super testMasterStage1.
	self assert: dispatcher routers size = 1.
	self assert: router clients size = 1.
]
