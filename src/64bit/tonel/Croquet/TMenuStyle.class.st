"
(c) 2006 Qwaq Inc. Describes style attribues for menus.

Instance variables:
	backgroundColor	<Color>	The background color for the menu.
	itemFont 			<Font>	The font to use for menu items.
	normalItemColor 	<Color>	The background color for items (if any)
	selectedItemColor 	<Color>	The background color for selected items
	normalTextColor 	<Color>	The text color for normal items
	selectedTextColor 	<Color>	The text color for selected items
	disabledTextColor 	<Color>	The text color for disabled items
	separatorColor 		<Color>	The color to use for separators

"
Class {
	#name : #TMenuStyle,
	#superclass : #TObject,
	#instVars : [
		'backgroundColor',
		'itemFont',
		'normalItemColor',
		'selectedItemColor',
		'normalTextColor',
		'selectedTextColor',
		'disabledTextColor',
		'separatorColor'
	],
	#category : #'Croquet-Menus'
}

{ #category : #accessing }
TMenuStyle >> backgroundColor [
	^backgroundColor
]

{ #category : #accessing }
TMenuStyle >> backgroundColor: aColor [
	backgroundColor := aColor
]

{ #category : #accessing }
TMenuStyle >> disabledTextColor [
	^disabledTextColor
]

{ #category : #accessing }
TMenuStyle >> disabledTextColor: aColor [
	disabledTextColor := aColor.
]

{ #category : #initialize }
TMenuStyle >> initialize [
	super initialize.
	itemFont := Preferences standardMenuFont.
	normalItemColor := nil. "use background color"
	selectedItemColor := Color blue.
	normalTextColor := Color black.
	selectedTextColor := Color white.
	disabledTextColor := Color gray.
	separatorColor := Color blue.
	backgroundColor := Color veryLightGray.

]

{ #category : #accessing }
TMenuStyle >> itemFont [
	^itemFont
]

{ #category : #accessing }
TMenuStyle >> itemFont: aFont [
	itemFont := aFont.
]

{ #category : #accessing }
TMenuStyle >> normalItemColor [
	^normalItemColor
]

{ #category : #accessing }
TMenuStyle >> normalItemColor: aColor [
	normalItemColor := aColor
]

{ #category : #accessing }
TMenuStyle >> normalTextColor [
	^normalTextColor
]

{ #category : #accessing }
TMenuStyle >> normalTextColor: aColor [
	normalTextColor := aColor
]

{ #category : #accessing }
TMenuStyle >> selectedItemColor [
	^selectedItemColor
]

{ #category : #accessing }
TMenuStyle >> selectedItemColor: aColor [
	selectedItemColor := aColor.
]

{ #category : #accessing }
TMenuStyle >> selectedTextColor [
	^selectedTextColor
]

{ #category : #accessing }
TMenuStyle >> selectedTextColor: aColor [
	selectedTextColor := aColor
]

{ #category : #accessing }
TMenuStyle >> separatorColor [
	^separatorColor
]

{ #category : #accessing }
TMenuStyle >> separatorColor: aColor [
	separatorColor := aColor
]
