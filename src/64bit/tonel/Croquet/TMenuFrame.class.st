"
(c) 2006 Qwaq Inc. TMenuFrame is a TFrame for displaying a menu.

Instance variables:
	labelFrame	<TFrame>	The menu label (used for dragging)
	menuForm	<TForm>		The menu form (used for rendering)
	menuFormExtent	<Point>	The actual extent of the menu form (non-power-of-two)
	menuTxtr	<TTexture>	The texture displayed for the menu.
	menuItems	<Array of: TMenuItem>	The menu items.
	alignment	<Symbol>	A symbol describing how to align the the menu inside the frame.
	selectedItem	<TMenuItem | nil>	The currently selected menu item.
	subMenu	<TMenuFrame | nil>	The currently active sub menu (if any).
	parentMenu	<TMenuFrame | nil>	The parent menu if this is a submenu.
	focused 	<Boolean>	True if the pointer is over this menu.
	menuStyle	<TMenuStyle> The style attributes for the menu.
	selectedPoint <Vector3>	Dragging only.
	cameraNorm <Vector3>	Dragging only.

"
Class {
	#name : #TMenuFrame,
	#superclass : #TGroup,
	#instVars : [
		'labelFrame',
		'menuForm',
		'menuFormExtent',
		'menuTxtr',
		'menuItems',
		'alignment',
		'selectedItem',
		'subMenu',
		'parentMenu',
		'focused',
		'menuStyle',
		'selectedPoint',
		'cameraNorm'
	],
	#category : #'Croquet-Menus'
}

{ #category : #constructing }
TMenuFrame >> add: aString action: anAction [
	^self add: aString target: anAction action: #value
]

{ #category : #constructing }
TMenuFrame >> add: aString subMenu: aMenu [
	| item |
	item := self addItem: aString.
	item subMenu: aMenu.
	^item
]

{ #category : #constructing }
TMenuFrame >> add: aString target: anObject action: aSelector [
	^self add: aString target: anObject action: aSelector arguments: #()
]

{ #category : #constructing }
TMenuFrame >> add: aString target: anObject action: aSelector argument: arg [
	^self add: aString target: anObject action: aSelector arguments: {arg}
]

{ #category : #constructing }
TMenuFrame >> add: aString target: anObject action: aSelector arguments: args [
	| item |
	item := self addItem: aString.
	item action: (TMenuAction receiver: anObject selector: aSelector arguments: args).
	(anObject respondsTo: aSelector) ifFalse:[item enabled: false].
	^item
]

{ #category : #constructing }
TMenuFrame >> add: aString target: anObject action: aSelector checked: aBool [
	| item |
	item := self add: aString target: anObject action: aSelector.
	item checked: aBool.
	^item
]

{ #category : #constructing }
TMenuFrame >> add: aString target: anObject action: aSelector disabled: aBool [
	| item |
	item := self add: aString target: anObject action: aSelector.
	item disabled: aBool.
	^item
]

{ #category : #constructing }
TMenuFrame >> addItem: aString [
	| item |
	item := TMenuItem new.
	item label: aString.
	self addMenuItem: item.
	^item
]

{ #category : #constructing }
TMenuFrame >> addItemSpec: itemSpec target: aTarget [
	"Add an item.  The first parameter, itemSpec, is 
		*  either... the symbol $-, to request a separator
		*  or...an array of two or three items:
				(1)  item label
				(2)  either:
						item selector (what will be sent to the target)
					  or
						an array (defining a submenu)
				(3)  optional - balloon-help string"

	| itemName itemValue item |
	itemSpec == #- ifTrue:[^self addSeparator].
	itemName := itemSpec first.
	itemValue := itemSpec second.
	item := self addItem: itemName.
	(itemValue isMemberOf: Array) ifTrue:[
		item subMenu: (TMenuFrame new addList: itemValue target: aTarget).
	] ifFalse:[
		item action: (TMenuAction receiver: aTarget selector: itemValue).
	].
	itemSpec size > 2
		ifTrue: [item helpText: itemSpec third].

	^item
]

{ #category : #constructing }
TMenuFrame >> addList: itemSpecList target: aTarget [
	itemSpecList do:[:itemSpec|
		self addItemSpec: itemSpec target: aTarget.
	].
]

{ #category : #constructing }
TMenuFrame >> addMenuItem: aMenuItemSpec [
	menuItems := menuItems copyWith: aMenuItemSpec.
	self changed.
]

{ #category : #constructing }
TMenuFrame >> addSeparator [
	menuItems size > 0 ifTrue:[menuItems last separator: true].
]

{ #category : #accessing }
TMenuFrame >> alignment [
	"Answer the alignment of this menu:
		#topLeft, #topCenter, #topRight
		#leftCenter, #center, #rightCenter
		#bottomLeft, #bottomCenter, #bottomRight
	"
	^alignment
]

{ #category : #accessing }
TMenuFrame >> alignment: aSymbol [
	"Set the alignment of this menu:
		#topLeft, #topCenter, #topRight
		#leftCenter, #center, #rightCenter
		#bottomLeft, #bottomCenter, #bottomRight
	"
	alignment := aSymbol.
	self changed.
]

{ #category : #properties }
TMenuFrame >> backgroundColor [
	^menuStyle backgroundColor
]

{ #category : #updating }
TMenuFrame >> changed [
	menuForm ifNotNil:[
		menuForm := nil.
		self future updateMenuStructure.
	].
]

{ #category : #initialize }
TMenuFrame >> close [
	self selectItemIndex: 0.
	parentMenu ifNotNil:[parentMenu subMenuClosed: self].
	self delete.
"	frameParent ifNotNil:[frameParent removeChild: self]."
]

{ #category : #events }
TMenuFrame >> closeMenuUnlessFocused: aMenu [
	"Close aMenu unless it is focused"
	aMenu isFocused ifFalse:[aMenu close].

]

{ #category : #properties }
TMenuFrame >> disabledTextColor [
	^menuStyle disabledTextColor
]

{ #category : #events }
TMenuFrame >> eventMask [
	^EventPointerDown + EventPointerOver.
]

{ #category : #events }
TMenuFrame >> fireSelectedItem: event [
	"Fire the selected menu item"
	selectedItem ifNil:[^nil].
	selectedItem fireWithEvent: event. "any action associated with it"
	selectedItem subMenu ifNil:[^self topMenu close]. "after firing"

]

{ #category : #accessing }
TMenuFrame >> hideLabelFrame [
	"Remove the 'labelFrame' (the white draggable top bar) from the menu."
	self removeChild:labelFrame
]

{ #category : #initialize }
TMenuFrame >> initialize [
	| mat |
	super initialize.
	menuStyle := TMenuStyle new.
	selectedItem := nil.
	menuItems := #().
	alignment := #topCenter.
	focused := false.
	labelFrame := TCube new.
	labelFrame extentX: 1 y: 0.1 z: 0.1.
	mat := TMaterial new.
	mat ambientColor:Color white asVectorColor.
	mat diffuseColor:Color white asVectorColor.
	mat fullBright: true.
	labelFrame material: mat.
	self addChild: labelFrame.

	menuForm := TForm new.
	menuForm initialize: nil form: (Form extent: 128@128 depth: 32) fillWhite
		mipmap: true shrinkFit: true extension: nil.
	menuTxtr := TTexture new.
	menuTxtr initializeWithTForm: menuForm.
	menuTxtr material: mat.
	menuTxtr translationX: 0.0 y: 0.1 z: 0.0.

	self addChild: menuTxtr.
	self eventMask: EventPointerDown + EventPointerOver.

]

{ #category : #testing }
TMenuFrame >> isFocused [
	"Answer whether this menu is in the active menu chain"
	^focused or:[subMenu notNil and:[subMenu isFocused]]
]

{ #category : #properties }
TMenuFrame >> menuItemFont [
	^menuStyle itemFont
]

{ #category : #accessing }
TMenuFrame >> menuStyle [
	^menuStyle
]

{ #category : #accessing }
TMenuFrame >> menuStyle: aTMenuStyle [
	menuStyle := aTMenuStyle.
	self changed.
]

{ #category : #properties }
TMenuFrame >> normalItemColor [
	^menuStyle normalItemColor
]

{ #category : #properties }
TMenuFrame >> normalTextColor [
	^menuStyle normalTextColor
]

{ #category : #accessing }
TMenuFrame >> parentMenu [
	^parentMenu
]

{ #category : #accessing }
TMenuFrame >> parentMenu: aMenu [
	parentMenu := aMenu
]

{ #category : #events }
TMenuFrame >> pointerDown: event [
	event selection frame == labelFrame ifTrue:[
		selectedPoint := event selection point.
		cameraNorm := self inverseGlobalOrientation localPointToGlobal: 
			event selection cameraTransform lookAt negated.
	].
]

{ #category : #events }
TMenuFrame >> pointerEnter: evt [
	focused := true.
	self pointerOver: evt.
]

{ #category : #events }
TMenuFrame >> pointerLeave: evt [
	focused := false.
	subMenu ifNil:[^self selectItemIndex: 0].
	"If an active submenu exists the pointer might enter the submenu. 
	We post a future message here so that if the pointer goes into the 
	subMenu we catch it accordingly"
	(self future: 50) closeMenuUnlessFocused: subMenu.
]

{ #category : #events }
TMenuFrame >> pointerMove: event [
	| pointer delta |
	event selection frame == labelFrame ifTrue:[
		pointer := event makePointer.
		(pointer frame: self pickPlane: selectedPoint normal: cameraNorm) ifTrue:[
			delta := selectedPoint - pointer selectedPoint.
			self translation: (self translation - (self orientation localPointToGlobal: delta)).
		].
	].
	event selection frame == #menuTxtr ifTrue:[self pointerOver: event].
]

{ #category : #events }
TMenuFrame >> pointerOver: event [
	| pt appExtent idx evtFrame |
	evtFrame := event selection frame.
	(evtFrame = menuTxtr) ifTrue: [
		pt := event selection point x @ event selection point y.
		pt := pt / (menuTxtr extent) + 0.5.
		appExtent := menuTxtr extent * 100.
		pt := pt * appExtent.
		pt := pt x @ (appExtent y - pt y).
		idx := (pt y - 3) / (self menuItemFont height + 3) + 1.
		self selectItemIndex: (idx truncated min: menuItems size max: 0).
	].
]

{ #category : #events }
TMenuFrame >> pointerUp: event [
	event selection frame == menuTxtr ifTrue:[
		self fireSelectedItem: event.
	].

]

{ #category : #updating }
TMenuFrame >> redraw [
	"Redraw the menu"
	| canvas x y font textColor itemWidth itemHeight itemBox checkMarkIcon subMenuIcon item icon baseColor pos |
	menuForm ifNil:[^nil].
	checkMarkIcon := CIconLibrary default at: #CheckMark.
	subMenuIcon := CIconLibrary default at: #SubMenu.
	canvas := CTransformCanvas on: menuForm textureForm.
	canvas fillRectangle: menuForm boundingBox color: self backgroundColor.
	font := self menuItemFont.
	itemWidth := menuFormExtent x.
	itemHeight := font height + 3.
	1 to: menuItems size do:[:i|
		item := menuItems at: i.
		itemBox := 0@(itemHeight * (i-1) + 3) extent: itemWidth@itemHeight.

		"determine text and base color"
		item == selectedItem ifTrue:[
			textColor := self selectedTextColor.
			baseColor := self selectedItemColor.
		] ifFalse:[
			textColor := self normalTextColor.
			baseColor := self normalItemColor.
		].
		item disabled ifTrue:[textColor := self disabledTextColor].

		"figure out text position"
		pos := itemBox leftCenter.
		pos := (pos x + 20) @ (pos y - (font height // 2)).

		"draw background and text"
		baseColor ifNotNil:[canvas fillRectangle: itemBox color: baseColor].
		canvas drawString: item label at: pos font: font color: textColor.

		"draw the icon"
		icon := item icon.
		item checked ifTrue:[icon := checkMarkIcon].
		icon ifNotNil:[
			x := (itemBox left + 10)  - (icon width // 2).
			y := (itemBox top + (itemBox height // 2)) - (icon height // 2).
			canvas paintImage: icon at: x@y.
		].

		item subMenu ifNotNil:[
			icon := subMenuIcon.
			icon ifNotNil:[canvas paintImage: icon 
				at: itemBox rightCenter - ((icon width + 2)@(icon height // 2))].
		].

		item separator ifTrue:[
			canvas fillRectangle: ((itemBox bottomLeft extent: itemBox width @ 1) insetBy: 4@0)
				color: self separatorColor.
		].
	].
	menuForm invalidate: menuForm boundingBox.
]

{ #category : #events }
TMenuFrame >> selectItemIndex: index [
	"Select the item with the given index"
	| selected |
	index = 0 
		ifTrue:[selected := nil]
		ifFalse:[selected := menuItems at: index].
	selected == selectedItem ifTrue:[^nil].
	subMenu ifNotNil:[
		subMenu parentMenu: nil.
		subMenu  close.
	].
	selectedItem := selected.
	selectedItem ifNotNil:[
		selectedItem subMenu ifNotNil:[self showSubMenuOf: selectedItem].
	].
	self redraw.
]

{ #category : #properties }
TMenuFrame >> selectedItemColor [
	^menuStyle selectedItemColor
]

{ #category : #properties }
TMenuFrame >> selectedTextColor [
	^menuStyle selectedTextColor
]

{ #category : #properties }
TMenuFrame >> separatorColor [
	^menuStyle separatorColor
]

{ #category : #accessing }
TMenuFrame >> showLabelFrame [
	"Restore the 'labelFrame' (the white draggable top bar) to the menu."
	self addChild:labelFrame
]

{ #category : #events }
TMenuFrame >> showSubMenuOf: item [
	"Show the submenu of the given menu item"
	| index |
	frameParent ifNil:[^nil].
	subMenu := item subMenu ifNil:[^nil].
	index := menuItems indexOf: item ifAbsent:[^nil].
	subMenu parentMenu: self.
	self addChild: subMenu.
	subMenu translationX: menuTxtr extent x * 0.5 y: (index-1) * (self menuItemFont height + 3) * -0.01 z: 0.3.
]

{ #category : #accessing }
TMenuFrame >> subMenu [
	^subMenu
]

{ #category : #accessing }
TMenuFrame >> subMenu: aMenu [
	subMenu := aMenu
]

{ #category : #events }
TMenuFrame >> subMenuClosed: aMenu [
	"Notify a parent menu that the given subMenu has just closed"
	subMenu parentMenu: nil.
	subMenu == aMenu ifFalse:[^nil].
	"Deselect current selection, implicitly closing the subMenu too"
	self selectItemIndex: 0.
]

{ #category : #accessing }
TMenuFrame >> topMenu [
	"Answer the top menu in this menu chain"
	^(parentMenu ifNil:[^self]) topMenu
]

{ #category : #updating }
TMenuFrame >> updateMenuStructure [
	"Menu structure has changed; update it"
	| itemFont menuWidth itemWidth menuHeight  delta |
	menuForm ifNotNil:[^nil]. "already up to date"
	itemFont := self menuItemFont.
	menuHeight := (itemFont height + 3) * menuItems size + 3.
	menuWidth := "menuLabel labelWidth max:" 40.
	menuItems do:[:each|
		itemWidth := (itemFont widthOfString: each label) + 40.
		menuWidth := menuWidth max: itemWidth.
	].
	menuFormExtent := (menuWidth@menuHeight) truncated.
	menuForm := TForm new.
	menuForm initialize: nil form: (Form extent: menuFormExtent asLargerPowerOfTwo depth: 32)
		mipmap: true shrinkFit: true extension: nil.
	menuTxtr initializeWithTForm: menuForm.
	menuTxtr aspect: menuFormExtent y / menuFormExtent x asFloat.
	menuTxtr extent: menuFormExtent * 0.01.
	menuTxtr uvScale: (menuFormExtent / menuFormExtent asLargerPowerOfTwo) asFloatPoint.
	"@@@@ ARGH!!! This is evil: Rectangle>>center truncates to whole pixels and therefore:
		(0@0 extent: 1@1) center => 0@0
	which would completely blow the following computation so scale it by 1000."
	delta := ((0@0 extent: menuTxtr extent * 1000.0) perform: alignment) / 1000.0.
	delta := delta -  (menuTxtr extent * 0.5).
	delta := (0.0 - delta x) @ (delta y).
	menuTxtr translationX: delta x y: delta y z: 0.0.
	labelFrame translationX: delta x y: delta y + (menuTxtr extent y * 0.5) z: 0.0.
	labelFrame extentX: menuTxtr extent x+0.1.
	self redraw.
]
