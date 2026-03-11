"
(c) 2006 Qwaq Inc. A Croquet in-world menu item.

Instance variables:
	label	<String>			The menu label.
	action	<MessageSend>	The action to take when the item is invoked.
	checked	<Boolean>		If true, the item should be displayed with a checkmark.
	disabled	<Boolean>		If true, the item should be displayed as disabled (grayed out)
	separator	<Boolean>	If true, the item should be followed with a separator
	icon	<Form>			The icon to display for this item.
	subMenu	<TMenu>		The subMenu associated with this item.

"
Class {
	#name : #TMenuItem,
	#superclass : #TObject,
	#instVars : [
		'label',
		'action',
		'checked',
		'disabled',
		'separator',
		'icon',
		'subMenu'
	],
	#category : #'Croquet-Menus'
}

{ #category : #accessing }
TMenuItem >> action [
	^action
]

{ #category : #accessing }
TMenuItem >> action: aMessageSend [
	action := aMessageSend
]

{ #category : #accessing }
TMenuItem >> checked [
	^checked
]

{ #category : #accessing }
TMenuItem >> checked: aBool [
	checked := aBool
]

{ #category : #accessing }
TMenuItem >> disabled [
	^disabled
]

{ #category : #accessing }
TMenuItem >> disabled: aBool [
	disabled := aBool
]

{ #category : #actions }
TMenuItem >> fire [
	"Fire this menu"
	^action value
]

{ #category : #actions }
TMenuItem >> fireWithEvent: event [
	"Fire this menu item with an optional argument"
	^action fireWithEvent: event
]

{ #category : #accessing }
TMenuItem >> icon [
	^icon
]

{ #category : #accessing }
TMenuItem >> icon: anIcon [
	icon := anIcon.
]

{ #category : #initialize }
TMenuItem >> initialize [
	super initialize.
	label := 'MenuItem'.
	action := nil.
	checked := false.
	disabled := false.
	separator := false.
	icon := nil.
	subMenu := nil.

]

{ #category : #accessing }
TMenuItem >> label [
	^label
]

{ #category : #accessing }
TMenuItem >> label: aString [
	label := aString
]

{ #category : #accessing }
TMenuItem >> separator [
	^separator
]

{ #category : #accessing }
TMenuItem >> separator: aBool [
	separator := aBool
]

{ #category : #accessing }
TMenuItem >> subMenu [
	^subMenu
]

{ #category : #accessing }
TMenuItem >> subMenu: aMenu [
	subMenu := aMenu
]
