"
(c) 2006 Qwaq Inc. The canonical 'Hello World' example as an embeddable Croquet app. It illustrates the basic steps one needs to take to embed a non-Croquet application into Croquet.

"
Class {
	#name : #THelloWorldApp,
	#superclass : #TEmbeddableApp,
	#category : #'Croquet-Embed'
}

{ #category : #'class initialization' }
THelloWorldApp class >> initialize [
	"THelloWorldApp initialize"
	TEmbeddedApp registerApp: self.
]

{ #category : #events }
THelloWorldApp >> onMouseEvent: evtBuf [
	"Handle mouse input only"
	| buttons |
	buttons := evtBuf at: 3.
	self redraw: (buttons anyMask: 1). "highlight if left button is pressed"
]

{ #category : #display }
THelloWorldApp >> redraw [
	"Redraw the app"
	self redraw: false.
]

{ #category : #display }
THelloWorldApp >> redraw: hilite [
	"Redraw the app"
	| color font sz string form canvas |

	"Figure out the attributes to use for drawing"
	string := 'Hello Embedded World'.
	hilite 
		ifTrue:[color := Color red]
		ifFalse:[color := Color black].
	font := TextStyle defaultFont.
	sz := (font widthOfString: string) @ font height.

	"Draw actual content on the display's textureForm"
	form := self displayForm.
	canvas := form getCanvas.
	canvas fillRectangle: form boundingBox color: Color white.
	canvas drawString: string at: (extent - sz) // 2 font: font color: color.

	"And make sure we're up to date"
	self invalidate: form boundingBox.
	self forceDisplayUpdate

]
